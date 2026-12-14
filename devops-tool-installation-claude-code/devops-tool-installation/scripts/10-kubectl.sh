#!/usr/bin/env bash
# =============================================================================
# 10 - kubectl
#
# Downloads the kubectl binary from the official Kubernetes release server
# (dl.k8s.io) for your CPU architecture, verifies its published SHA-256 and
# installs it to /usr/local/bin. Works the same on every supported distribution.
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=10
TOOL_NAME="kubectl"
TOOL_HELP="  KUBECTL_VERSION=1.31.2   version to install (default: latest stable)
"

tool_version() {
  command -v kubectl >/dev/null 2>&1 || return 1
  kubectl version --client 2>/dev/null | first_line
}

tool_install() {
  local ver base
  if [[ -n "${KUBECTL_VERSION:-}" ]]; then ver="v${KUBECTL_VERSION#v}"
  else ver="$(fetch_text https://dl.k8s.io/release/stable.txt)" || die "Could not read the latest kubectl version from dl.k8s.io."; fi
  base="https://dl.k8s.io/release/${ver}/bin/linux/${ARCH_GO}"
  log_info "Installing kubectl ${ver} (${ARCH_GO})"
  download_verify "$base/kubectl" "$TMP_DIR/kubectl" "$base/kubectl.sha256" required kubectl
  install_binary "$TMP_DIR/kubectl" kubectl
}

tool_notes() { log_info "kubectl needs a kubeconfig to talk to a cluster, e.g. for EKS:  aws eks update-kubeconfig --name <cluster> --region <region>"; }

tool_main "$@"
