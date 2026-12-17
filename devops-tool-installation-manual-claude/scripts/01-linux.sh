#!/usr/bin/env bash
# =============================================================================
# 01 - Linux
#
# "Linux" is the operating system itself, so there is nothing to download.
# This script installs the core command-line utilities every DevOps engineer
# uses daily (curl, wget, vim, jq, unzip, zip, tmux, rsync, tree, lsof,
# net-tools, DNS tools) and prints the kernel/distribution details.
#
# Needs sudo: yes (installs packages from your distribution's repositories).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=1
TOOL_NAME="Linux"

REQUIRED_CMDS=(curl wget vim jq unzip zip tmux rsync tree lsof)
APT_PKGS=(wget vim jq unzip zip tmux rsync tree lsof net-tools dnsutils iproute2 procps htop)
RPM_PKGS=(wget vim-enhanced jq unzip zip tmux rsync tree lsof net-tools bind-utils iproute procps-ng)

# "Installed" = every core utility is present. Prints a short system summary.
tool_version() {
  local c
  for c in "${REQUIRED_CMDS[@]}"; do command -v "$c" >/dev/null 2>&1 || return 1; done
  printf '%s, kernel %s, core utilities present' "${OS_NAME:-Linux}" "$(uname -r)"
}

tool_install() {
  local pkgs p
  if is_debian_family; then pkgs=("${APT_PKGS[@]}"); else pkgs=("${RPM_PKGS[@]}"); fi
  # curl is handled by ensure_base_deps (Amazon Linux 2023 ships curl-minimal,
  # which must not be replaced).
  # Install one package at a time so that a package missing on one
  # distribution is reported but does not block the others.
  for p in "${pkgs[@]}"; do
    pkg_install "$p" || log_warn "Package '$p' could not be installed on this system (skipped)."
  done
}

tool_notes() {
  log_info "Distribution: $OS_NAME | Kernel: $(uname -r) | CPU: $ARCH"
}

tool_main "$@"
