#!/usr/bin/env bash
# =============================================================================
# 16 - eksctl
#
# Downloads eksctl from the official GitHub releases (eksctl-io/eksctl),
# verifies the SHA-256 listed in the release's eksctl_checksums.txt and installs
# it to /usr/local/bin. Needs sudo: yes. Requires AWS credentials only when you
# actually create/manage clusters.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=16
TOOL_NAME="eksctl"
TOOL_HELP="  EKSCTL_VERSION=0.200.0   version to install (default: latest)
"

tool_version() {
  command -v eksctl >/dev/null 2>&1 || return 1
  eksctl version 2>/dev/null | first_line
}

tool_install() {
  local tag asset base
  tag="$(resolve_release_tag "${EKSCTL_VERSION:-}" eksctl-io/eksctl v)" || die "Could not determine the latest eksctl version. Set EKSCTL_VERSION=x.y.z."
  asset="eksctl_Linux_${ARCH_GO}.tar.gz"
  base="https://github.com/eksctl-io/eksctl/releases/download/${tag}"
  log_info "Installing eksctl ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/eksctl_checksums.txt" required "$asset"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR" eksctl
  install_binary "$TMP_DIR/eksctl" eksctl
}

tool_notes() { log_info "Needs AWS credentials to manage clusters, e.g.:  eksctl create cluster --name demo --region us-east-1"; }

tool_main "$@"
