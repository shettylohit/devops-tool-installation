#!/usr/bin/env bash
# =============================================================================
# 39 - Cilium
#
# Installs the "cilium" CLI from the official GitHub release
# (cilium/cilium-cli), verified against the published .sha256sum file. Cilium
# itself (the CNI) is NOT installed into a cluster by this script.
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=39
TOOL_NAME="Cilium"
TOOL_HELP="  CILIUM_CLI_VERSION=0.16.20   CLI version (default: latest)
"

tool_version() {
  command -v cilium >/dev/null 2>&1 || return 1
  cilium version --client 2>/dev/null | first_line
}

tool_install() {
  local tag asset base
  tag="$(resolve_release_tag "${CILIUM_CLI_VERSION:-}" cilium/cilium-cli v)" || die "Could not determine the latest Cilium CLI version. Set CILIUM_CLI_VERSION=x.y.z."
  asset="cilium-linux-${ARCH_GO}.tar.gz"
  base="https://github.com/cilium/cilium-cli/releases/download/${tag}"
  log_info "Installing Cilium CLI ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/${asset}.sha256sum" required "$asset"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR" cilium
  install_binary "$TMP_DIR/cilium" cilium
}

tool_notes() {
  log_info "Only the CLI was installed. In a cluster without a CNI you could run:  cilium install   then   cilium status --wait"
}

tool_main "$@"
