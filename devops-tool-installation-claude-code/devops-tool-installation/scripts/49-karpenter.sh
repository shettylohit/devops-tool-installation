#!/usr/bin/env bash
# =============================================================================
# 49 - Karpenter
#
# Karpenter is an autoscaler that runs INSIDE an Amazon EKS cluster and is
# deployed with Helm; there is no Karpenter program to install on a host. This
# option installs the command-line tools the Karpenter guide needs:
#   AWS CLI v2 (option 15), kubectl (10), eksctl (16) and Helm (11).
# It then checks that the official Karpenter Helm chart is reachable and prints
# the latest release. It does NOT create a cluster or deploy Karpenter.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=49
TOOL_NAME="Karpenter"
TOOL_HELP="  KARPENTER_VERSION=1.0.8   chart version used for the reachability check (default: latest release)
"

tool_version() {
  local c
  for c in aws kubectl eksctl helm; do command -v "$c" >/dev/null 2>&1 || return 1; done
  [[ "$(aws --version 2>&1 | first_line)" == aws-cli/2* ]] || return 1
  printf 'prerequisites ready: %s; kubectl; eksctl %s; helm (Karpenter itself is deployed into EKS)' \
    "$(aws --version 2>&1 | first_line | awk '{print $1}')" "$(eksctl version 2>/dev/null | first_line)"
}

tool_install() {
  local n tag ver
  for n in 15 10 16 11; do require_tool "$n"; done

  if tag="$(resolve_release_tag "${KARPENTER_VERSION:-}" aws/karpenter-provider-aws v)"; then
    ver="${tag#v}"
    log_info "Karpenter release: ${ver}. Checking that the official Helm chart is reachable..."
    if run helm show chart "oci://public.ecr.aws/karpenter/karpenter" --version "$ver"; then
      log_ok "Karpenter chart ${ver} is available from public.ecr.aws."
    else
      log_warn "Could not read the Karpenter chart ${ver} from public.ecr.aws (network or version issue). The CLI tools are installed regardless."
    fi
  else
    log_warn "Could not determine the latest Karpenter release (network or GitHub rate limit)."
  fi
}

tool_notes() {
  log_info "Karpenter is NOT installed - it runs inside an EKS cluster. Follow the official guide:"
  log_info "  https://karpenter.sh/docs/getting-started/  (needs an EKS cluster, IAM roles and your AWS credentials)"
  log_info "Deploy step (inside your cluster):  helm upgrade --install karpenter oci://public.ecr.aws/karpenter/karpenter --version <VERSION> --namespace kube-system ..."
}

tool_main "$@"
