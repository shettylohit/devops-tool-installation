#!/usr/bin/env bash
# =============================================================================
# 50 - Kubecost
#
# Kubecost runs INSIDE a Kubernetes cluster (installed with Helm). This option
# installs the client-side tools:
#   * kubectl (option 10) and Helm (option 11), installed first if missing
#   * kubectl-cost, the official Kubecost kubectl plugin, from the GitHub
#     release (kubecost/kubectl-cost); a checksum is verified when published
# It does NOT deploy Kubecost to a cluster.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=50
TOOL_NAME="Kubecost"
TOOL_HELP="  KUBECTL_COST_VERSION=0.4.1   kubectl-cost plugin version (default: latest)
"

tool_version() {
  local v
  command -v kubectl >/dev/null 2>&1 && command -v helm >/dev/null 2>&1 && command -v kubectl-cost >/dev/null 2>&1 || return 1
  v="$(read_marker kubectl-cost || true)"
  printf 'kubectl-cost %s (with kubectl and helm); Kubecost itself runs in your cluster' "${v:-installed}"
}

tool_install() {
  local tag asset base
  require_tool 10
  require_tool 11
  tag="$(resolve_release_tag "${KUBECTL_COST_VERSION:-}" kubecost/kubectl-cost v)" || die "Could not determine the latest kubectl-cost version. Set KUBECTL_COST_VERSION=x.y.z."
  asset="kubectl-cost-linux-${ARCH_GO}.tar.gz"
  base="https://github.com/kubecost/kubectl-cost/releases/download/${tag}"
  log_info "Installing kubectl-cost ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/checksums.txt" optional "$asset"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR" kubectl-cost
  install_binary "$TMP_DIR/kubectl-cost" kubectl-cost
  write_marker kubectl-cost "${tag#v}"
}

tool_notes() {
  log_info "Kubecost is NOT deployed. To install it into your current cluster (review the chart values first):"
  log_info "  helm upgrade --install kubecost oci://ghcr.io/kubecost/charts/cost-analyzer --namespace kubecost --create-namespace"
  log_info "Then query costs with:  kubectl cost namespace --window 7d"
}

tool_main "$@"
