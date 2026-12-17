#!/usr/bin/env bash
# =============================================================================
# 21 - Argo CD
#
# Installs the "argocd" command-line client from the official GitHub release
# (argoproj/argo-cd), verified against the release's cli_checksums.txt.
# The Argo CD SERVER runs inside a Kubernetes cluster and is NOT deployed here.
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=21
TOOL_NAME="Argo CD"
TOOL_HELP="  ARGOCD_VERSION=2.13.0   CLI version (default: latest)
"

tool_version() {
  command -v argocd >/dev/null 2>&1 || return 1
  argocd version --client --short 2>/dev/null | first_line
}

tool_install() {
  local tag asset base
  tag="$(resolve_release_tag "${ARGOCD_VERSION:-}" argoproj/argo-cd v)" || die "Could not determine the latest Argo CD version. Set ARGOCD_VERSION=x.y.z."
  asset="argocd-linux-${ARCH_GO}"
  base="https://github.com/argoproj/argo-cd/releases/download/${tag}"
  log_info "Installing argocd CLI ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/cli_checksums.txt" required "$asset"
  install_binary "$TMP_DIR/$asset" argocd
}

tool_notes() {
  log_info "Only the CLI was installed. To use it you need an Argo CD server in a cluster, then:  argocd login <server>"
}

tool_main "$@"
