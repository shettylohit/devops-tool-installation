#!/usr/bin/env bash
# =============================================================================
# 02 - Bash
#
# Bash is preinstalled on every supported distribution. This script makes sure
# it is present, installs bash-completion (tab completion for many CLI tools),
# and - only when you pass --force - upgrades the bash package itself.
#
# Needs sudo: yes (package installation).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=2
TOOL_NAME="Bash"

tool_version() {
  command -v bash >/dev/null 2>&1 || return 1
  pkg_installed bash-completion || return 1
  bash --version | first_line
}

tool_install() {
  pkg_install bash bash-completion
  if [[ "${FORCE_REINSTALL:-0}" == "1" ]]; then
    log_info "--force given: upgrading the bash package."
    pkg_upgrade bash
  fi
  if (( BASH_VERSINFO[0] < 4 )); then
    log_warn "This system's Bash is older than 4.0; some scripts in this repository need Bash 4+."
  fi
}

tool_notes() {
  log_info "Tab completion is enabled automatically in new interactive shells (open a new terminal)."
}

tool_main "$@"
