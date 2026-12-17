#!/usr/bin/env bash
# =============================================================================
# 40 - Linkerd
#
# Installs the "linkerd" CLI from the GitHub releases of linkerd/linkerd2 (the
# upstream project publishes "edge" releases; stable builds are distributed by
# Buoyant). A published .sha256 is verified when available, otherwise a visible
# warning is printed and the HTTPS download is used. Nothing is deployed to a
# cluster.
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=40
TOOL_NAME="Linkerd"
TOOL_HELP="  LINKERD_VERSION=edge-24.11.8   release tag to install (default: latest release)
"

tool_version() {
  command -v linkerd >/dev/null 2>&1 || return 1
  printf 'linkerd %s' "$(linkerd version --client --short 2>/dev/null | first_line)"
}

tool_install() {
  local tag asset base
  if [[ -n "${LINKERD_VERSION:-}" ]]; then tag="${LINKERD_VERSION}"
  else tag="$(github_latest_tag linkerd/linkerd2)" || die "Could not determine the latest Linkerd release. Set LINKERD_VERSION=<tag>."; fi
  asset="linkerd2-cli-${tag}-linux-${ARCH_GO}"
  base="https://github.com/linkerd/linkerd2/releases/download/${tag}"
  log_info "Installing Linkerd CLI ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/${asset}.sha256" optional "$asset"
  install_binary "$TMP_DIR/$asset" linkerd
}

tool_notes() {
  log_info "Only the CLI was installed. With a cluster:  linkerd check --pre   then   linkerd install --crds | kubectl apply -f -"
}

tool_main "$@"
