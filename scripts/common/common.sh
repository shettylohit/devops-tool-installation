#!/usr/bin/env bash
# Shared functions for devops-tool-installation.
# Supports Ubuntu/Debian (apt) and RHEL-family/Amazon Linux (dnf or yum).
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/../.." && pwd)"
LOG_PREFIX="[devops-installer]"

log()  { printf '%s %s\n' "$LOG_PREFIX" "$*"; }
warn() { printf '%s WARNING: %s\n' "$LOG_PREFIX" "$*" >&2; }
die()  { printf '%s ERROR: %s\n' "$LOG_PREFIX" "$*" >&2; exit 1; }

on_error() {
  local rc=$?
  printf '%s ERROR: command failed (exit %s) at line %s: %s\n' "$LOG_PREFIX" "$rc" "${BASH_LINENO[0]:-unknown}" "${BASH_COMMAND:-unknown}" >&2
  exit "$rc"
}
trap on_error ERR

require_root_or_sudo() {
  if [[ "${EUID}" -ne 0 ]] && ! command -v sudo >/dev/null 2>&1; then
    die "Run as root or install sudo first."
  fi
}
as_root() {
  if [[ "${EUID}" -eq 0 ]]; then "$@"; else sudo "$@"; fi
}

detect_os() {
  [[ -r /etc/os-release ]] || die "/etc/os-release not found; unsupported OS."
  # shellcheck disable=SC1091
  . /etc/os-release
  OS_ID="${ID:-unknown}"
  OS_ID_LIKE="${ID_LIKE:-}"
  OS_VERSION="${VERSION_ID:-unknown}"
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64|amd64) ARCH="amd64"; GOARCH="amd64"; AWS_ARCH="x86_64" ;;
    aarch64|arm64) ARCH="arm64"; GOARCH="arm64"; AWS_ARCH="aarch64" ;;
    *) die "Unsupported CPU architecture: $ARCH" ;;
  esac
  if command -v apt-get >/dev/null 2>&1; then PKG_MANAGER="apt"
  elif command -v dnf >/dev/null 2>&1; then PKG_MANAGER="dnf"
  elif command -v yum >/dev/null 2>&1; then PKG_MANAGER="yum"
  else
    die "No supported package manager found (apt, dnf, yum)."
  fi
  log "Detected OS=${PRETTY_NAME:-$OS_ID} architecture=${ARCH} package-manager=${PKG_MANAGER}"
}
pkg_install() {
  require_root_or_sudo
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    as_root apt-get update
    as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@"
  else
    as_root "$PKG_MANAGER" install -y "$@"
  fi
}
install_curl_ca() {
  if [[ "$PKG_MANAGER" == "apt" ]]; then pkg_install curl ca-certificates gnupg tar gzip unzip python3
  else pkg_install curl ca-certificates gnupg2 tar gzip unzip python3
  fi
}
download_to() {
  local url="$1" output="$2"
  curl --fail --location --silent --show-error --retry 3 --retry-delay 2 "$url" -o "$output"
}
need_cmd() { command -v "$1" >/dev/null 2>&1 || die "Required command '$1' is not installed."; }
confirm() {
  local prompt="${1:-Continue?}"
  if [[ "${ASSUME_YES:-0}" == "1" ]]; then return 0; fi
  [[ -t 0 ]] || die "Non-interactive execution requires ASSUME_YES=1."
  read -r -p "$prompt [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]] || die "Cancelled by user."
}
write_compose_stack() {
  local dir="$1" compose="$2"
  as_root mkdir -p "$dir"
  printf '%s\n' "$compose" | as_root tee "$dir/compose.yaml" >/dev/null
  as_root chmod 0644 "$dir/compose.yaml"
  log "Compose project written to $dir/compose.yaml"
  log "Start it with: cd '$dir' && sudo docker compose up -d"
}
verify_cmd() {
  local cmd="$1" args="${2:---version}"
  if command -v "$cmd" >/dev/null 2>&1; then
    log "Verification: $cmd $args"
    # intentional word splitting for command arguments
    "$cmd" $args || warn "$cmd is installed but its verification command returned non-zero."
  else warn "$cmd was not found on PATH; check installation output."; fi
}
