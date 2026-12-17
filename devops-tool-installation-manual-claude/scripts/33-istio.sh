#!/usr/bin/env bash
# =============================================================================
# 33 - Istio
#
# Installs "istioctl", the Istio command-line tool, from the official GitHub
# release (istio/istio), verified against the published .sha256 file.
# Istio itself is NOT installed into a cluster by this script.
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=33
TOOL_NAME="Istio"
TOOL_HELP="  ISTIO_VERSION=1.24.1   istioctl version (default: latest)
"

tool_version() {
  command -v istioctl >/dev/null 2>&1 || return 1
  printf 'istioctl %s' "$(istioctl version --remote=false 2>/dev/null | first_line)"
}

tool_install() {
  local ver asset base
  ver="$(resolve_release_tag "${ISTIO_VERSION:-}" istio/istio "")" || die "Could not determine the latest Istio version. Set ISTIO_VERSION=x.y.z."
  asset="istioctl-${ver}-linux-${ARCH_GO}.tar.gz"
  base="https://github.com/istio/istio/releases/download/${ver}"
  log_info "Installing istioctl ${ver}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/${asset}.sha256" required "$asset"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR" istioctl
  install_binary "$TMP_DIR/istioctl" istioctl
}

tool_notes() {
  log_info "Only the CLI was installed. With a cluster and kubectl configured you could run:  istioctl install --set profile=demo"
  log_info "Check a cluster before installing:  istioctl x precheck"
}

tool_main "$@"
