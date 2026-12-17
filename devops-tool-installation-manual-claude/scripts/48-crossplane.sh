#!/usr/bin/env bash
# =============================================================================
# 48 - Crossplane
#
# Installs the "crossplane" CLI using Crossplane's official installer script
# (raw.githubusercontent.com/crossplane/crossplane/main/install.sh). The script
# is downloaded to a temporary directory first (not piped into a shell), run
# there as your normal user, and the resulting binary is installed into
# /usr/local/bin. Crossplane publishes no checksum for this download path, so
# the HTTPS connection is the only integrity protection. Crossplane itself is
# NOT deployed to a cluster.
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=48
TOOL_NAME="Crossplane"
TOOL_HELP="  CROSSPLANE_VERSION=1.18.0   CLI version (default: latest stable)
"

# Different CLI generations report their version differently; try the known
# forms and accept only an answer that really contains a version number.
tool_version() {
  local out c v=""
  command -v crossplane >/dev/null 2>&1 || return 1
  for c in "--version" "version --client"; do
    # shellcheck disable=SC2086
    out="$(timeout 15 crossplane $c 2>&1 || true)"
    v="$(printf '%s\n' "$out" | grep -Eo 'v?[0-9]+\.[0-9]+\.[0-9]+[A-Za-z0-9.+-]*' | first_line || true)"
    [[ -n "$v" ]] && break
  done
  printf 'crossplane CLI %s' "${v:-(installed; the binary did not report a version)}"
}

tool_install() {
  local work="$TMP_DIR/crossplane-install"
  mkdir -p "$work"
  download_verify "https://raw.githubusercontent.com/crossplane/crossplane/main/install.sh" "$work/install.sh" - optional
  (
    cd "$work"
    export XP_CHANNEL="stable"
    [[ -n "${CROSSPLANE_VERSION:-}" ]] && export XP_VERSION="v${CROSSPLANE_VERSION#v}"
    run sh ./install.sh
  )
  [[ -f "$work/crossplane" ]] || die "Crossplane's installer did not produce a 'crossplane' binary."
  install_binary "$work/crossplane" crossplane
}

tool_notes() {
  log_info "Only the CLI was installed. Crossplane itself is installed into a cluster with Helm (see docs.crossplane.io)."
}

tool_main "$@"
