#!/usr/bin/env bash
# =============================================================================
# 42 - Kyverno
#
# Installs the "kyverno" CLI (test/apply policies offline) from the official
# GitHub release (kyverno/kyverno), verified against the release's checksums.txt.
# The Kyverno admission controller is NOT installed into a cluster.
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=42
TOOL_NAME="Kyverno"
TOOL_HELP="  KYVERNO_VERSION=1.13.2   CLI version (default: latest)
"

tool_version() {
  command -v kyverno >/dev/null 2>&1 || return 1
  printf 'kyverno CLI %s' "$(kyverno version 2>/dev/null | awk '/Version:/ {print $2; exit}')"
}

tool_install() {
  local tag arch asset base
  tag="$(resolve_release_tag "${KYVERNO_VERSION:-}" kyverno/kyverno v)" || die "Could not determine the latest Kyverno version. Set KYVERNO_VERSION=x.y.z."
  [[ "$ARCH_GO" == "amd64" ]] && arch="x86_64" || arch="arm64"
  asset="kyverno-cli_${tag}_linux_${arch}.tar.gz"
  base="https://github.com/kyverno/kyverno/releases/download/${tag}"
  log_info "Installing Kyverno CLI ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/checksums.txt" required "$asset"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR" kyverno
  install_binary "$TMP_DIR/kyverno" kyverno
}

tool_notes() { log_info "Try:  kyverno apply policy.yaml --resource resource.yaml   |   kyverno test ."; }

tool_main "$@"
