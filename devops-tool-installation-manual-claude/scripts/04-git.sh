#!/usr/bin/env bash
# =============================================================================
# 04 - Git
#
# Installs Git from your distribution's repositories. The version is whatever
# the distribution provides (a version override is therefore not supported).
# Needs sudo: yes (package installation).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=4
TOOL_NAME="Git"

tool_version() {
  command -v git >/dev/null 2>&1 || return 1
  git --version | first_line
}

tool_install() {
  warn_version_ignored GIT_VERSION "Git is installed from your distribution's repository"
  pkg_install git
}

tool_notes() {
  log_info "Configure your identity:  git config --global user.name \"Your Name\"  &&  git config --global user.email you@example.com"
}

tool_main "$@"
