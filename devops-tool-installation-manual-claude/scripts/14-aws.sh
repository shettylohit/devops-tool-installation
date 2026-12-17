#!/usr/bin/env bash
# =============================================================================
# 14 - AWS
#
# AWS is a cloud platform, not a single program. This option installs the
# standard command-line tooling for working with it from a Linux machine:
#   * AWS CLI v2              (via option 15's script)
#   * AWS Session Manager plugin  (lets "aws ssm start-session" open shells on
#                                  EC2 instances without SSH keys or open ports)
# No credentials are configured or stored. Run "aws configure" yourself, or
# better, use an IAM instance profile on EC2.
#
# Session Manager plugin: downloaded over HTTPS from AWS's official S3 bucket
# (AWS publishes no checksum for it). Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=14
TOOL_NAME="AWS"
TOOL_HELP="  AWSCLI_VERSION=2.17.5     AWS CLI v2 version (default: latest)
  SSM_PLUGIN_VERSION=1.2.650.0   Session Manager plugin version (default: latest)
"

tool_version() {
  command -v aws >/dev/null 2>&1 && command -v session-manager-plugin >/dev/null 2>&1 || return 1
  printf '%s; session-manager-plugin %s' "$(aws --version 2>&1 | first_line | awk '{print $1}')" \
    "$(session-manager-plugin --version 2>/dev/null | first_line)"
}

tool_install() {
  local base dir file
  require_tool 15   # AWS CLI v2

  if command -v session-manager-plugin >/dev/null 2>&1; then
    log_info "Session Manager plugin already present."
    return 0
  fi
  base="https://s3.amazonaws.com/session-manager-downloads/plugin/${SSM_PLUGIN_VERSION:-latest}"
  if is_debian_family; then
    [[ "$ARCH_GO" == "amd64" ]] && dir="ubuntu_64bit" || dir="ubuntu_arm64"
    file="session-manager-plugin.deb"
  else
    [[ "$ARCH_GO" == "amd64" ]] && dir="linux_64bit" || dir="linux_arm64"
    file="session-manager-plugin.rpm"
  fi
  download_verify "$base/$dir/$file" "$TMP_DIR/$file" - optional
  install_local_pkg "$TMP_DIR/$file" 1
}

tool_notes() {
  log_info "Configure access:  aws configure   (or attach an IAM role to the EC2 instance - preferred, no keys needed)"
  log_info "Verify identity:   aws sts get-caller-identity"
}

tool_main "$@"
