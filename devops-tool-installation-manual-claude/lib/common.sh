#!/usr/bin/env bash
# =============================================================================
# lib/common.sh - Functions shared by every script in scripts/.
#
# SOURCED, not executed. Every script in scripts/ does this:
#
#     set -Eeuo pipefail
#     source "<repo>/lib/common.sh"
#     TOOL_NUM=7; TOOL_NAME="Docker"
#     tool_version() { ... }     # print the installed version, fail if absent
#     tool_install() { ... }     # do the actual installation
#     tool_main "$@"             # shared flow: skip / install / verify / report
#
# Sections in this file:
#   1. paths and PATH            6. repositories (apt / yum)
#   2. privileges (sudo)         7. services (systemd)
#   3. running commands + log    8. downloads and checksums
#   4. packages                  9. Python / Java helpers
#   5. config-file safety       10. dependencies between tools + tool_main
# =============================================================================

[[ -n "${_COMMON_LOADED:-}" ]] && return 0
_COMMON_LOADED=1

# ---- 1. paths and PATH ------------------------------------------------------
_COMMON_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$_COMMON_DIR/.." && pwd)"
SCRIPTS_DIR="$REPO_ROOT/scripts"
export REPO_ROOT

# sudo on some distributions (RHEL family) uses a PATH without /usr/local/bin,
# and normal users may lack /usr/sbin. Make sure tools we install are found.
for _p in /usr/local/bin /usr/local/sbin /usr/sbin /sbin; do
  case ":$PATH:" in *":$_p:"*) ;; *) PATH="$PATH:$_p" ;; esac
done
export PATH
unset _p

# shellcheck source=lib/logging.sh
. "$_COMMON_DIR/logging.sh"
# shellcheck source=lib/os-detection.sh
. "$_COMMON_DIR/os-detection.sh"
# shellcheck source=lib/verification.sh
. "$_COMMON_DIR/verification.sh"

TMP_DIR=""
MARKER_DIR="/usr/local/share/devops-tool-installation"
BACKUP_DIR="/var/backups/devops-tool-installation"

_cleanup() { if [[ -n "$TMP_DIR" && -d "$TMP_DIR" ]]; then rm -rf "$TMP_DIR"; fi; }

# ---- 2. privileges ----------------------------------------------------------

# as_root CMD... - run a command as root (directly if we already are root,
# otherwise through sudo). Only used where administrator rights are needed:
# installing packages, writing to /usr/local, /opt, /etc, managing services.
as_root() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    log_error "Administrator rights are required but 'sudo' is not installed and you are not root."
    return 1
  fi
}

# ensure_admin - explain why we need sudo and authenticate once up front.
ensure_admin() {
  [[ $EUID -eq 0 ]] && return 0
  command -v sudo >/dev/null 2>&1 || die "Administrator rights are required. Install sudo or run this script as root."
  log_info "Administrator (sudo) rights are needed to install packages and write to /usr/local, /opt and /etc."
  sudo -v || die "sudo authentication failed."
}

# target_user / target_home / run_as_target - when the installer is started
# with "sudo ./install.sh", per-user things (like the Actions runner) belong to
# the person who typed sudo, not to root.
target_user() {
  if [[ $EUID -eq 0 && -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then printf '%s' "$SUDO_USER"; else id -un; fi
}
target_home() { getent passwd "$(target_user)" | cut -d: -f6; }
run_as_target() {
  if [[ $EUID -eq 0 && -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
    sudo -u "$SUDO_USER" -H "$@"
  else
    "$@"
  fi
}

# ---- 3. running commands ----------------------------------------------------

# run CMD... - run a command, show its output AND store it (secrets masked) in
# the log file. Returns the command's own exit status.
run() {
  log_cmd "$*"
  local rc=0
  if [[ -n "${LOG_FILE:-}" ]]; then
    "$@" 2>&1 | tee >(_redact >> "$LOG_FILE") || rc="${PIPESTATUS[0]}"
  else
    "$@" || rc=$?
  fi
  if (( rc != 0 )); then
    log_error "Command failed (exit $rc): $*"
    return "$rc"
  fi
}

# ---- 4. packages ------------------------------------------------------------

# _apt_update - run "apt-get update" and return its status.
_apt_update() { run as_root apt-get update; }

# pkg_update [force] - refresh the apt package index. A normal call is
# tolerant: if apt reports errors (typically ANOTHER, broken third-party
# repository on the machine) we warn and carry on with the lists that did
# download. "force" is used right after adding a repository and returns the
# real status so the caller can react.
pkg_update() {
  [[ "$PKG_MGR" == "apt" ]] || return 0
  # Skip if the package index was refreshed within the last hour (unless forced).
  if [[ "${1:-}" != "force" ]] && [[ -n "$(find /var/lib/apt/lists -maxdepth 1 -type f -name '*Packages*' -mmin -60 2>/dev/null | sed -n '1p')" ]]; then
    return 0
  fi
  if _apt_update; then return 0; fi
  if [[ "${1:-}" == "force" ]]; then return 1; fi
  log_warn "'apt-get update' reported errors (often a broken third-party repository in /etc/apt/sources.list.d). Continuing with the package lists that were downloaded."
}

# pkg_install PKG... - install packages non-interactively. Existing config
# files are kept (apt: --force-confold).
pkg_install() {
  (( $# > 0 )) || return 0
  case "$PKG_MGR" in
    apt)
      pkg_update
      run as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y -o Dpkg::Options::=--force-confold "$@" ;;
    dnf|yum)
      run as_root "$PKG_MGR" install -y "$@" ;;
    *) die "No supported package manager found." ;;
  esac
}

# pkg_upgrade PKG - upgrade an installed package.
pkg_upgrade() {
  case "$PKG_MGR" in
    apt) pkg_update; run as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade "$1" ;;
    dnf|yum) run as_root "$PKG_MGR" upgrade -y "$1" ;;
  esac
}

# pkg_installed PKG - is the package installed?
pkg_installed() {
  case "$PKG_MGR" in
    apt) [[ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null || true)" == "install ok installed" ]] ;;
    dnf|yum) rpm -q "$1" >/dev/null 2>&1 ;;
    *) return 1 ;;
  esac
}

# pkg_version PKG - version of an installed package.
pkg_version() {
  case "$PKG_MGR" in
    apt) dpkg-query -W -f='${Version}' "$1" 2>/dev/null ;;
    dnf|yum) rpm -q --qf '%{VERSION}-%{RELEASE}' "$1" 2>/dev/null ;;
    *) return 1 ;;
  esac
}

# pkg_available PKG - can the package be installed from the enabled repos?
pkg_available() {
  local out
  case "$PKG_MGR" in
    apt)
      pkg_update
      out="$(apt-cache policy "$1" 2>/dev/null || true)"
      [[ "$out" == *"Candidate: "* && "$out" != *"Candidate: (none)"* ]] ;;
    dnf|yum)
      "$PKG_MGR" -q list --available "$1" >/dev/null 2>&1 || "$PKG_MGR" -q list installed "$1" >/dev/null 2>&1 ;;
    *) return 1 ;;
  esac
}

# pkg_install_pinned NAME VERSION - install a specific version (prefix match).
# An empty VERSION installs the newest one the repository offers.
pkg_install_pinned() {
  local name="$1" ver="${2:-}"
  if [[ -z "$ver" ]]; then pkg_install "$name"; return; fi
  log_info "Pinning $name to version $ver"
  if [[ "$PKG_MGR" == "apt" ]]; then pkg_install "${name}=${ver}*"; else pkg_install "${name}-${ver}"; fi
}

# install_local_pkg FILE [allow_unsigned] - install a downloaded .deb/.rpm.
# Some vendors ship unsigned packages. With allow_unsigned=1 we retry without
# the signature check, but only for this one file whose checksum or source we
# verified separately.
install_local_pkg() {
  local file="$1" allow_unsigned="${2:-0}"
  case "$PKG_MGR" in
    apt) run as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "$file" ;;
    dnf|yum)
      if ! run as_root "$PKG_MGR" install -y "$file"; then
        if [[ "$allow_unsigned" == "1" ]]; then
          log_warn "Signature check failed for $(basename "$file"); this vendor ships unsigned packages. Retrying without GPG check for this single local file."
          run as_root "$PKG_MGR" install -y --nogpgcheck "$file"
        else
          return 1
        fi
      fi ;;
  esac
}

# ensure_cmd COMMAND [APT_PKG] [RPM_PKG] - install a package only if COMMAND is missing.
ensure_cmd() {
  local cmd="$1" apt_pkg="${2:-$1}" rpm_pkg="${3:-${2:-$1}}"
  command -v "$cmd" >/dev/null 2>&1 && return 0
  log_info "Installing missing dependency: $cmd"
  if [[ "$PKG_MGR" == "apt" ]]; then pkg_install "$apt_pkg"; else pkg_install "$rpm_pkg"; fi
}

# ensure_base_deps - tools almost every installer needs.
ensure_base_deps() {
  ensure_cmd curl
  ensure_cmd tar
  ensure_cmd gzip
  ensure_cmd unzip
  if [[ ! -e /etc/ssl/certs/ca-certificates.crt && ! -e /etc/pki/tls/certs/ca-bundle.crt ]]; then
    pkg_install ca-certificates
  fi
}

# warn_version_ignored VAR REASON - tell the user a version override has no effect.
warn_version_ignored() {
  local var="$1" reason="$2"
  if [[ -n "${!var:-}" ]]; then
    log_warn "$var is set but ignored: $reason."
  fi
}

# ---- 5. config-file safety --------------------------------------------------

# install_config SRC DEST [MODE] - copy a config file into place. If DEST
# already exists with different content, a timestamped backup is kept in
# /var/backups/devops-tool-installation and a warning is printed.
install_config() {
  local src="$1" dest="$2" mode="${3:-0644}"
  if [[ -e "$dest" ]]; then
    if cmp -s "$src" "$dest"; then
      log_info "Unchanged (already up to date): $dest"
      return 0
    fi
    local bk
    bk="$BACKUP_DIR/$(printf '%s' "$dest" | tr '/' '_').$(date +%Y%m%d%H%M%S)"
    log_warn "$dest already exists and differs - backing it up to $bk before replacing it."
    as_root install -d -m 0755 "$BACKUP_DIR"
    as_root cp -p "$dest" "$bk"
  fi
  as_root install -m "$mode" "$src" "$dest"
  log_info "Wrote $dest"
}

# install_config_if_absent SRC DEST [MODE] [OWNER:GROUP] - never overwrites.
install_config_if_absent() {
  local src="$1" dest="$2" mode="${3:-0644}" owner="${4:-}"
  if [[ -e "$dest" ]]; then
    log_info "Keeping your existing $dest (not modified)."
    return 0
  fi
  as_root install -m "$mode" "$src" "$dest"
  [[ -n "$owner" ]] && as_root chown "$owner" "$dest"
  log_info "Created $dest"
}

# write_marker NAME VERSION / read_marker NAME - remember a version for tools
# whose binary cannot report it reliably.
write_marker() {
  as_root install -d -m 0755 "$MARKER_DIR"
  printf '%s\n' "$2" | as_root tee "$MARKER_DIR/$1.version" >/dev/null
}
read_marker() { [[ -r "$MARKER_DIR/$1.version" ]] && cat "$MARKER_DIR/$1.version"; }

# ---- 6. repositories --------------------------------------------------------

# apt_add_repo NAME KEY_URL "URI SUITE COMPONENTS" [ARCH]
# Adds a signed third-party apt repository: the vendor key is stored in
# /etc/apt/keyrings/NAME.asc and referenced with signed-by (keys are NOT added
# to the global keyring). Writes /etc/apt/sources.list.d/NAME.list.
apt_add_repo() {
  local name="$1" key_url="$2" spec="$3" arch="${4:-}"
  local keyfile="/etc/apt/keyrings/${name}.asc" listfile="/etc/apt/sources.list.d/${name}.list" opts prev=""
  ensure_cmd curl
  fetch "$key_url" "$TMP_DIR/${name}.key" || die "Could not download the repository signing key: $key_url"
  as_root install -d -m 0755 /etc/apt/keyrings
  install_config "$TMP_DIR/${name}.key" "$keyfile" 0644
  opts="signed-by=$keyfile"
  [[ -n "$arch" ]] && opts="arch=$arch $opts"
  printf 'deb [%s] %s\n' "$opts" "$spec" > "$TMP_DIR/${name}.list"
  if [[ -e "$listfile" ]]; then prev="$TMP_DIR/${name}.list.prev"; as_root cp -p "$listfile" "$prev"; fi
  install_config "$TMP_DIR/${name}.list" "$listfile" 0644

  if pkg_update force; then return 0; fi

  # The index refresh failed. A repository that apt cannot verify must NOT be
  # left behind: it would make every later "apt-get update" fail, for every tool.
  log_error "apt could not use the new '$name' repository (see the apt error above)."
  if [[ -n "$prev" ]]; then as_root cp -p "$prev" "$listfile"; else as_root rm -f "$listfile"; fi
  if _apt_update; then
    die "The '$name' repository was removed again so it cannot break other installations. Typical causes: the vendor has not published packages for '${OS_CODENAME:-this release}' yet, or its signing key changed (key file: $key_url)."
  fi
  log_warn "apt still reports errors WITHOUT the '$name' repository, so another repository on this machine is broken. Restoring '$name' and continuing."
  as_root install -m 0644 "$TMP_DIR/${name}.list" "$listfile"
}

# yum_add_repo_url NAME URL - install a vendor-provided .repo file.
yum_add_repo_url() {
  fetch "$2" "$TMP_DIR/$1.repo" || die "Could not download the repository definition: $2"
  install_config "$TMP_DIR/$1.repo" "/etc/yum.repos.d/$1.repo" 0644
}

# yum_add_repo_stdin NAME - install a .repo file whose content is on stdin.
yum_add_repo_stdin() {
  cat > "$TMP_DIR/$1.repo"
  install_config "$TMP_DIR/$1.repo" "/etc/yum.repos.d/$1.repo" 0644
}

# rpm_import_key URL - import a vendor GPG key into the rpm database.
rpm_import_key() {
  fetch "$1" "$TMP_DIR/rpm-import.key" || die "Could not download GPG key: $1"
  run as_root rpm --import "$TMP_DIR/rpm-import.key"
}

# ---- 7. services ------------------------------------------------------------

have_systemd() { [[ -d /run/systemd/system ]] && command -v systemctl >/dev/null 2>&1; }

# svc_enable_start NAME - enable at boot and start now. A failure to start is a
# visible warning (the software itself IS installed) rather than a hard error.
svc_enable_start() {
  local svc="$1"
  if ! have_systemd; then
    log_warn "systemd is not running here (container?). '$svc' was NOT enabled or started."
    return 0
  fi
  as_root systemctl daemon-reload
  if run as_root systemctl enable --now "$svc"; then
    log_ok "Service '$svc' is enabled (starts at boot) and started."
  else
    log_warn "Service '$svc' could not be started. Check: sudo systemctl status $svc   and   sudo journalctl -u $svc -e"
  fi
}

# svc_enable_only NAME - enable at boot but do not start.
svc_enable_only() {
  have_systemd || return 0
  as_root systemctl daemon-reload
  run as_root systemctl enable "$1" || log_warn "Could not enable service '$1'."
}

# ---- 8. downloads and checksums ---------------------------------------------

# fetch URL DEST [extra curl args] - HTTPS-only download with retries.
fetch() {
  local url="$1" dest="$2"; shift 2
  log_debug "Fetching $url"
  curl -fsSL --proto '=https' --proto-redir '=https' --tlsv1.2 \
       --retry 3 --retry-delay 2 --connect-timeout 20 "$@" -o "$dest" "$url"
}

# fetch_text URL - print a small remote text file on stdout.
fetch_text() {
  curl -fsSL --proto '=https' --proto-redir '=https' --tlsv1.2 \
       --retry 3 --retry-delay 2 --connect-timeout 20 "$1"
}

# github_latest_tag OWNER/REPO - newest non-prerelease tag. Uses the public
# redirect of /releases/latest, so it does not count against the GitHub API
# rate limit.
github_latest_tag() {
  local url
  url="$(curl -fsSL --proto '=https' --retry 3 --connect-timeout 20 -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest")" || return 1
  [[ "$url" == */releases/tag/* ]] || return 1
  printf '%s' "${url##*/}"
}

# resolve_release_tag WANTED_VERSION OWNER/REPO [PREFIX]
# Prints the git tag to download: PREFIX + WANTED (default prefix "v"), or the
# latest release tag when WANTED is empty.
resolve_release_tag() {
  local want="$1" repo="$2" prefix="${3-v}"
  if [[ -n "$want" ]]; then
    printf '%s%s' "$prefix" "${want#v}"
  else
    github_latest_tag "$repo"
  fi
}

# download_verify URL DEST CHECKSUM_URL|- [required|optional] [NAME_IN_CHECKSUM_FILE]
#   required (default): the vendor publishes a checksum; failing to obtain or
#                       match it aborts the installation.
#   optional:           use when a vendor does not reliably publish checksums;
#                       a missing checksum only produces a warning (HTTPS still
#                       protects the download). A MISMATCH always aborts.
# Set STRICT_VERIFY=1 to make every missing checksum fatal, or
# ALLOW_UNVERIFIED=1 to downgrade "required" to "optional" (not recommended).
download_verify() {
  local url="$1" dest="$2" sums_url="${3:--}" mode="${4:-required}" name="${5:-$(basename "$2")}"
  local sums expected
  [[ "${ALLOW_UNVERIFIED:-0}" == "1" && "$mode" == "required" ]] && mode="optional"
  [[ "${STRICT_VERIFY:-0}" == "1" ]] && mode="required"

  log_info "Downloading $url"
  fetch "$url" "$dest" || { log_error "Download failed: $url"; return 1; }

  if [[ "$sums_url" == "-" ]]; then
    if [[ "$mode" == "required" ]]; then log_error "No checksum source defined for $name."; return 1; fi
    log_warn "The vendor publishes no checksum for $name; relying on the HTTPS connection only."
    return 0
  fi

  sums="$(mktemp -p "$TMP_DIR" sums.XXXXXX)"
  if ! fetch "$sums_url" "$sums" 2>/dev/null; then
    if [[ "$mode" == "required" ]]; then
      log_error "Could not download the checksum file: $sums_url"
      log_error "Refusing to install an unverified binary. (ALLOW_UNVERIFIED=1 overrides this - not recommended.)"
      return 1
    fi
    log_warn "No checksum file available at $sums_url; relying on the HTTPS connection only."
    return 0
  fi
  if ! expected="$(extract_hash "$sums" "$name")"; then
    if [[ "$mode" == "required" ]]; then
      log_error "Checksum file $sums_url has no entry for $name."
      return 1
    fi
    log_warn "Checksum file has no entry for $name; relying on the HTTPS connection only."
    return 0
  fi
  verify_sha256 "$dest" "$expected"
}

# install_binary SRC [NAME] - install an executable into /usr/local/bin.
install_binary() {
  local src="$1" name="${2:-$(basename "$1")}"
  as_root install -d -m 0755 /usr/local/bin
  as_root install -m 0755 "$src" "/usr/local/bin/$name"
  log_ok "Installed /usr/local/bin/$name"
}

# ---- 9. Python / Java helpers -----------------------------------------------

PYTHON_BIN=""

# find_python MIN_MINOR - sets PYTHON_BIN to a python3.x with x >= MIN_MINOR.
find_python() {
  local min="$1" c
  for c in python3.13 python3.12 python3.11 python3.10 python3.9 python3; do
    command -v "$c" >/dev/null 2>&1 || continue
    if "$c" -c "import sys; sys.exit(0 if sys.version_info >= (3, $min) else 1)" 2>/dev/null; then
      PYTHON_BIN="$(command -v "$c")"
      return 0
    fi
  done
  return 1
}

_ensure_venv_support() {
  "$PYTHON_BIN" -c 'import venv, ensurepip' 2>/dev/null && return 0
  if is_debian_family; then
    pkg_install python3-venv || pkg_install "$(basename "$PYTHON_BIN")-venv"
  fi
  "$PYTHON_BIN" -c 'import venv, ensurepip' 2>/dev/null || die "Python 'venv' support is missing for $PYTHON_BIN."
}

# ensure_python_min MIN_MINOR - make sure Python 3.MIN_MINOR+ with venv exists.
ensure_python_min() {
  local min="$1" minor
  if find_python "$min"; then _ensure_venv_support; return 0; fi
  log_info "No Python 3.$min or newer found - trying to install one from the OS repositories."
  if is_rhel_family; then
    for minor in 13 12 11 10; do
      (( minor >= min )) || continue
      if pkg_available "python3.$minor"; then
        pkg_install "python3.$minor"
        pkg_install "python3.$minor-pip" || log_warn "python3.$minor-pip not installed (not needed for virtual environments)."
        find_python "$min" && break
      fi
    done
  else
    pkg_install python3 python3-venv python3-pip
    find_python "$min" || true
  fi
  find_python "$min" || unsupported "Python 3.$min or newer is required, but $OS_NAME does not offer it in its repositories."
  _ensure_venv_support
}

# install_python_cli VENV_DIR PIP_SPEC MIN_MINOR [BIN...]
# Installs a Python command-line tool into its own virtual environment (so it
# cannot break system Python) and links the given executables into /usr/local/bin.
install_python_cli() {
  local venv="$1" spec="$2" min="$3" b; shift 3
  ensure_python_min "$min"
  log_info "Using $PYTHON_BIN ($("$PYTHON_BIN" --version 2>&1))"
  if [[ ! -x "$venv/bin/python" ]]; then
    log_info "Creating virtual environment: $venv"
    as_root "$PYTHON_BIN" -m venv "$venv"
  fi
  run as_root "$venv/bin/python" -m pip install --upgrade pip
  run as_root "$venv/bin/python" -m pip install --upgrade "$spec"
  for b in "$@"; do
    as_root ln -sfn "$venv/bin/$b" "/usr/local/bin/$b"
  done
}

# java_major - print the major version of the default "java", if any.
java_major() {
  local l
  command -v java >/dev/null 2>&1 || return 1
  l="$(java -version 2>&1 | first_line)"
  [[ "$l" =~ \"([0-9]+) ]] && printf '%s' "${BASH_REMATCH[1]}"
}

# ensure_java MIN_MAJOR - install a headless JRE if the default java is too old.
ensure_java() {
  local min="${1:-17}" cur pkg
  cur="$(java_major 2>/dev/null || true)"
  if (( ${cur:-0} >= min )); then log_info "Java $cur found."; return 0; fi
  if is_debian_family; then pkg="openjdk-${min}-jre-headless"
  elif is_amzn;        then pkg="java-${min}-amazon-corretto-headless"
  else                      pkg="java-${min}-openjdk-headless"; fi
  log_info "Java $min or newer is required; installing package '$pkg'."
  pkg_available "$pkg" || unsupported "Package '$pkg' (Java $min) is not available from the repositories of $OS_NAME. Install a Java $min runtime from another source (for example Adoptium) and run this again."
  pkg_install "$pkg"
  cur="$(java_major 2>/dev/null || true)"
  (( ${cur:-0} >= min )) || die "Java $min was installed but 'java' still reports version '${cur:-none}'. Select it with 'sudo update-alternatives --config java' (Debian/Ubuntu) or 'sudo alternatives --config java' (RHEL family), then run this again."
}

# ---- 10. dependencies between tools and the shared main flow ----------------

# require_tool NUMBER - run another tool's script first (it skips itself when
# already installed). Used e.g. by AWS ECR, which needs the AWS CLI.
require_tool() {
  local n="$1" script rc=0
  script="$(compgen -G "$SCRIPTS_DIR/$(printf '%02d' "$n")-*.sh" | sed -n '1p')"
  [[ -n "$script" ]] || die "Internal error: no script found for tool #$n."
  log_info "Prerequisite: running tool #$n ($(basename "$script"))"
  bash "$script" && rc=0 || rc=$?
  case "$rc" in
    0|10) return 0 ;;
    3)    unsupported "Prerequisite tool #$n is not supported on this system." ;;
    *)    die "Prerequisite tool #$n failed (exit $rc). See ${LOG_FILE:-the log}." ;;
  esac
}

tool_usage() {
  cat <<EOF
Usage: $(basename "$0") [options]

Installs: ${TOOL_NAME}   (menu number ${TOOL_NUM})

Options:
  --check          show whether ${TOOL_NAME} is installed (and its version)
  --version-only   print only the installed version (exit 1 if not installed)
  --force          reinstall even if already installed (same as FORCE_REINSTALL=1)
  -h, --help       show this help
${TOOL_HELP:+
Environment variables:
${TOOL_HELP}}
Tip: use ./install.sh for the numbered menu.
EOF
}

_on_err() {
  local rc="$1" cmd="$2"
  (( BASH_SUBSHELL > 0 )) && return 0
  if [[ "$cmd" == return* ]]; then
    log_error "Installation of $TOOL_NAME stopped (see the error above)."
  else
    log_error "Step failed (exit $rc): $cmd"
  fi
  log_error "Details are in the log file: ${LOG_FILE:-n/a}"
  exit 1
}

# tool_main "$@" - the flow shared by all scripts:
#   check mode -> already installed? skip -> OS support -> prerequisites ->
#   sudo -> base dependencies -> tool_install -> verify -> report version.
tool_main() {
  local mode="install" force="${FORCE_REINSTALL:-0}" v=""
  while (( $# )); do
    case "$1" in
      --check) mode="check" ;;
      --version-only) mode="version" ;;
      -f|--force) force=1 ;;
      -h|--help) tool_usage; exit 0 ;;
      *) echo "Unknown option: $1" >&2; tool_usage >&2; exit 2 ;;
    esac
    shift
  done
  [[ -n "${TOOL_NAME:-}" && -n "${TOOL_NUM:-}" ]] || { echo "TOOL_NAME / TOOL_NUM not set" >&2; exit 2; }
  detect_os

  case "$mode" in
    version)
      v="$(tool_version 2>/dev/null)" || v=""
      [[ -n "$v" ]] || exit 1
      printf '%s\n' "$v"; exit 0 ;;
    check)
      v="$(tool_version 2>/dev/null)" || v=""
      if [[ -n "$v" ]]; then printf '%s: installed (%s)\n' "$TOOL_NAME" "$v"; exit 0; fi
      printf '%s: not installed\n' "$TOOL_NAME"; exit 1 ;;
  esac

  TMP_DIR="$(mktemp -d)"
  trap _cleanup EXIT
  trap '_on_err $? "$BASH_COMMAND"' ERR
  log_init "$(basename "$0" .sh)"

  log_step "[$TOOL_NUM] $TOOL_NAME"
  log_info "System: $OS_NAME, $ARCH, package manager: ${PKG_MGR:-none}"

  # Already installed? Skip unless a reinstall was requested.
  v="$(tool_version 2>/dev/null)" || v=""
  if [[ -n "$v" && "$force" != "1" ]]; then
    log_ok "$TOOL_NAME is already installed: $v"
    log_info "Skipping. Use --force (or FORCE_REINSTALL=1) to reinstall."
    exit 10
  fi

  require_supported_os
  if declare -F tool_prereq >/dev/null; then tool_prereq; fi
  if [[ "${TOOL_NEEDS_ROOT:-1}" == "1" ]]; then ensure_admin; fi
  ensure_base_deps
  tool_install

  v="$(tool_version 2>/dev/null)" || v=""
  [[ -n "$v" ]] || die "Installation finished, but verification failed: $TOOL_NAME could not be detected afterwards. See ${LOG_FILE:-the log}."
  log_ok "$TOOL_NAME installed successfully. Version: $v"
  if declare -F tool_notes >/dev/null; then tool_notes; fi
  exit 0
}

# shellcheck source=lib/repos.sh
. "$_COMMON_DIR/repos.sh"
