#!/usr/bin/env bash
# =============================================================================
# 38 - OpenTofu
#
# Installs "tofu" from the official GitHub release (opentofu/opentofu) as the
# standalone zip, verified against the release's SHA256SUMS file, into
# /usr/local/bin. (OpenTofu also publishes its own apt/rpm repositories; the
# standalone binary is used here because it behaves identically on every
# supported distribution.)
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=38
TOOL_NAME="OpenTofu"
TOOL_HELP="  OPENTOFU_VERSION=1.8.5   version to install (default: latest)
"

tool_version() {
  command -v tofu >/dev/null 2>&1 || return 1
  tofu version 2>/dev/null | first_line
}

tool_install() {
  local tag ver asset base
  tag="$(resolve_release_tag "${OPENTOFU_VERSION:-}" opentofu/opentofu v)" || die "Could not determine the latest OpenTofu version. Set OPENTOFU_VERSION=x.y.z."
  ver="${tag#v}"
  asset="tofu_${ver}_linux_${ARCH_GO}.zip"
  base="https://github.com/opentofu/opentofu/releases/download/${tag}"
  log_info "Installing OpenTofu ${ver}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/tofu_${ver}_SHA256SUMS" required "$asset"
  unzip -q -o "$TMP_DIR/$asset" tofu -d "$TMP_DIR"
  install_binary "$TMP_DIR/tofu" tofu
}

tool_notes() { log_info "Try:  tofu init && tofu plan   (drop-in replacement for the 'terraform' workflow)"; }

tool_main "$@"
