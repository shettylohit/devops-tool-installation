#!/usr/bin/env bash
# =============================================================================
# 15 - AWS CLI (version 2)
#
# Uses AWS's official installer: downloads awscli-exe-linux-<arch>.zip from
# awscli.amazonaws.com, unpacks it and runs its install script (installs into
# /usr/local/aws-cli and links /usr/local/bin/aws). Existing installs are
# updated in place.
#
# Verification note: AWS signs the zip with a GPG key but publishes no checksum.
# This script relies on the HTTPS connection to awscli.amazonaws.com and does
# not perform the optional GPG signature check; see AWS's documentation if you
# need that.
# Amazon Linux 2023 already includes AWS CLI v2. Amazon Linux 2 ships v1, which
# does not count here - v2 is installed alongside it in /usr/local/bin.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=15
TOOL_NAME="AWS CLI"
TOOL_HELP="  AWSCLI_VERSION=2.17.5   version to install (default: latest)
"

# Only AWS CLI v2 counts as installed.
tool_version() {
  local v
  command -v aws >/dev/null 2>&1 || return 1
  v="$(aws --version 2>&1 | first_line)"
  [[ "$v" == aws-cli/2* ]] || return 1
  printf '%s' "$v"
}

tool_install() {
  local file="awscli-exe-linux-${ARCH}"
  [[ -n "${AWSCLI_VERSION:-}" ]] && file="${file}-${AWSCLI_VERSION}"
  ensure_cmd unzip
  download_verify "https://awscli.amazonaws.com/${file}.zip" "$TMP_DIR/awscliv2.zip" - optional
  unzip -q "$TMP_DIR/awscliv2.zip" -d "$TMP_DIR"
  run as_root "$TMP_DIR/aws/install" --update
  hash -r
}

tool_notes() {
  log_info "Configure access with:  aws configure   (or use an IAM role on EC2). Credentials are never stored by this installer."
  command -v aws >/dev/null 2>&1 && [[ "$(command -v aws)" != /usr/local/bin/aws ]] && log_warn "'aws' resolves to $(command -v aws); make sure /usr/local/bin comes first in your PATH to use v2."
  return 0
}

tool_main "$@"
