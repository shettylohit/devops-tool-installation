#!/usr/bin/env bash
# =============================================================================
# 43 - OPA (Open Policy Agent)
#
# Installs the static "opa" binary from the official GitHub release
# (open-policy-agent/opa), verified against the published .sha256 file, into
# /usr/local/bin. Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=43
TOOL_NAME="OPA"
TOOL_HELP="  OPA_VERSION=1.0.0   version to install (default: latest)
"

tool_version() {
  command -v opa >/dev/null 2>&1 || return 1
  printf 'OPA %s' "$(opa version 2>/dev/null | awk '/^Version:/ {print $2; exit}')"
}

tool_install() {
  local tag asset base
  tag="$(resolve_release_tag "${OPA_VERSION:-}" open-policy-agent/opa v)" || die "Could not determine the latest OPA version. Set OPA_VERSION=x.y.z."
  asset="opa_linux_${ARCH_GO}_static"
  base="https://github.com/open-policy-agent/opa/releases/download/${tag}"
  log_info "Installing OPA ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/${asset}.sha256" required "$asset"
  install_binary "$TMP_DIR/$asset" opa
}

tool_notes() { log_info "Try:  opa eval -d policy.rego -i input.json 'data.example.allow'   |   opa run --server"; }

tool_main "$@"
