#!/usr/bin/env bash
# =============================================================================
# 35 - Velero
#
# Installs the "velero" CLI from the official GitHub release
# (vmware-tanzu/velero), verified against the release's CHECKSUM file.
# Velero's server components run inside a cluster and are NOT deployed here
# (they also need an object-storage bucket and credentials).
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=35
TOOL_NAME="Velero"
TOOL_HELP="  VELERO_VERSION=1.15.0   CLI version (default: latest)
"

tool_version() {
  command -v velero >/dev/null 2>&1 || return 1
  velero version --client-only 2>/dev/null | awk '/Version:/ {print "velero " $2; exit}'
}

tool_install() {
  local tag asset base f
  tag="$(resolve_release_tag "${VELERO_VERSION:-}" vmware-tanzu/velero v)" || die "Could not determine the latest Velero version. Set VELERO_VERSION=x.y.z."
  asset="velero-${tag}-linux-${ARCH_GO}.tar.gz"
  base="https://github.com/vmware-tanzu/velero/releases/download/${tag}"
  log_info "Installing Velero CLI ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/CHECKSUM" required "$asset"
  mkdir -p "$TMP_DIR/velero-x"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR/velero-x"
  f="$(find "$TMP_DIR/velero-x" -type f -name velero | sed -n '1p')"
  [[ -n "$f" ]] || die "The 'velero' binary was not found inside the downloaded archive."
  install_binary "$f" velero
}

tool_notes() {
  log_info "Only the CLI was installed. Installing the server into a cluster needs a storage provider plugin and credentials:  velero install --help"
}

tool_main "$@"
