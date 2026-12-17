#!/usr/bin/env bash
# =============================================================================
# 11 - Helm
#
# Downloads the Helm release tarball from the official host get.helm.sh,
# verifies its published SHA-256 (.sha256sum file) and installs "helm" to
# /usr/local/bin. Default: the latest stable release.
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=11
TOOL_NAME="Helm"
TOOL_HELP="  HELM_VERSION=3.16.3   version to install (default: latest stable)
"

tool_version() {
  command -v helm >/dev/null 2>&1 || return 1
  printf 'Helm %s' "$(helm version --short 2>/dev/null | first_line)"
}

tool_install() {
  local tag asset base
  tag="$(resolve_release_tag "${HELM_VERSION:-}" helm/helm v)" || die "Could not determine the latest Helm version. Set HELM_VERSION=x.y.z."
  asset="helm-${tag}-linux-${ARCH_GO}.tar.gz"
  base="https://get.helm.sh"
  log_info "Installing Helm ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/${asset}.sha256sum" required "$asset"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR" "linux-${ARCH_GO}/helm"
  install_binary "$TMP_DIR/linux-${ARCH_GO}/helm" helm
}

tool_notes() { log_info "Try:  helm repo add bitnami https://charts.bitnami.com/bitnami && helm search repo nginx"; }

tool_main "$@"
