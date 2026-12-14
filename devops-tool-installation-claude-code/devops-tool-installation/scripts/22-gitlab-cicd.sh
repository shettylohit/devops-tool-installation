#!/usr/bin/env bash
# =============================================================================
# 22 - GitLab CI/CD
#
# GitLab CI/CD itself is part of GitLab (hosted or self-managed). What you
# install on a build machine is GitLab Runner. This script adds GitLab's
# official package repository using GitLab's own repository-setup script
# (packages.gitlab.com, downloaded to a temporary file first - not piped into a
# shell) and installs the "gitlab-runner" package.
#
# The runner is NOT registered: that needs a runner authentication token from
# your GitLab project/group (Settings > CI/CD > Runners). No token is stored.
#
# System changes (explained): adds GitLab's apt/yum repository + key, installs
# the package (which creates a "gitlab-runner" user and service definition).
# Repository support for your exact OS version is decided by GitLab.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=22
TOOL_NAME="GitLab CI/CD"
TOOL_HELP="  GITLAB_RUNNER_VERSION=17.5.0   install this runner version (prefix match)
"

tool_version() {
  command -v gitlab-runner >/dev/null 2>&1 || return 1
  gitlab-runner --version 2>/dev/null | first_line | sed 's/^Version: *//; s/^/GitLab Runner /'
}

tool_install() {
  local base="https://packages.gitlab.com/install/repositories/runner/gitlab-runner" script os dist
  if is_debian_family; then
    script="script.deb.sh"; os="$OS_ID"; dist="$OS_CODENAME"
  else
    script="script.rpm.sh"
    if is_amzn; then os="amazon"; dist="$OS_MAJOR"; else os="el"; dist="$OS_MAJOR"; fi
  fi
  log_info "Downloading GitLab's repository setup script ($base/$script) and running it as root."
  log_info "It adds GitLab's package repository for os=$os dist=$dist (modifies /etc/apt or /etc/yum.repos.d)."
  fetch "$base/$script" "$TMP_DIR/$script" || die "Could not download $base/$script"
  run as_root env os="$os" dist="$dist" bash "$TMP_DIR/$script"
  pkg_install_pinned gitlab-runner "${GITLAB_RUNNER_VERSION:-}"
}

tool_notes() {
  log_info "Register the runner with your own token (not stored by this installer):"
  log_info "  sudo gitlab-runner register --url https://gitlab.com --token <RUNNER_AUTHENTICATION_TOKEN>"
  log_warn "Runners execute CI job code; prefer the Docker executor and only attach them to projects you trust."
}

tool_main "$@"
