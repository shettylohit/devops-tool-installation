#!/usr/bin/env bash
# =============================================================================
# 12 - Terraform
#
# Installs Terraform from the OFFICIAL HashiCorp package repository
# (apt.releases.hashicorp.com / rpm.releases.hashicorp.com). Packages are
# GPG-signed and verified by apt/dnf.
#
# System changes (explained): adds the HashiCorp apt/yum repository and key.
# (Rocky/Alma use HashiCorp's RHEL repository.)
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=12
TOOL_NAME="Terraform"
TOOL_HELP="  TERRAFORM_VERSION=1.9.8   install this version (prefix match, e.g. 1.9)
"

tool_version() {
  command -v terraform >/dev/null 2>&1 || return 1
  terraform version 2>/dev/null | first_line
}

tool_install() {
  log_info "Adding the official HashiCorp repository (modifies /etc/apt or /etc/yum.repos.d)."
  setup_hashicorp_repo
  pkg_install_pinned terraform "${TERRAFORM_VERSION:-}"
}

tool_notes() { log_info "Try:  terraform -help   |   Enable tab completion:  terraform -install-autocomplete"; }

tool_main "$@"
