#!/usr/bin/env bash
# =============================================================================
# 30 - Vault
#
# Installs HashiCorp Vault from the OFFICIAL HashiCorp repository (signed
# packages). The package creates a "vault" user, a sample configuration in
# /etc/vault.d/ and a systemd unit. The service is NOT enabled or started: a
# Vault server must be configured (storage, TLS) and initialised/unsealed
# deliberately. Unseal keys and tokens are never handled by this installer.
#
# System changes (explained): adds the HashiCorp apt/yum repository and key,
# installs the "vault" package. Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=30
TOOL_NAME="Vault"
TOOL_HELP="  VAULT_VERSION=1.18.1   install this version (prefix match)
"

tool_version() {
  command -v vault >/dev/null 2>&1 || return 1
  vault version 2>/dev/null | first_line
}

tool_install() {
  log_info "Adding the official HashiCorp repository (modifies /etc/apt or /etc/yum.repos.d)."
  setup_hashicorp_repo
  pkg_install_pinned vault "${VAULT_VERSION:-}"
}

tool_notes() {
  log_info "Vault is installed but NOT running. For a throw-away local test only:  vault server -dev   (in-memory, insecure)"
  log_info "For real use, edit /etc/vault.d/vault.hcl (storage + TLS), then: sudo systemctl enable --now vault"
}

tool_main "$@"
