#!/usr/bin/env bash
# =============================================================================
# 25 - AWS ECR
#
# Amazon ECR is a managed AWS service. The client-side pieces are:
#   * AWS CLI v2 (installed first via option 15's script) - "aws ecr ..." and
#     "aws ecr get-login-password"
#   * Amazon ECR Docker credential helper (docker-credential-ecr-login), which
#     lets Docker authenticate to ECR automatically using your AWS credentials.
# The helper binary comes from AWS's official release bucket; a checksum is
# verified when published. Your ~/.docker/config.json is NOT modified - the
# snippet to add is printed at the end.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=25
TOOL_NAME="AWS ECR"
TOOL_HELP="  ECR_HELPER_VERSION=0.9.0   credential helper version (default: latest)
  AWSCLI_VERSION=...         see option 15
"

tool_version() {
  local v
  command -v aws >/dev/null 2>&1 && command -v docker-credential-ecr-login >/dev/null 2>&1 || return 1
  [[ "$(aws --version 2>&1 | first_line)" == aws-cli/2* ]] || return 1
  v="$(docker-credential-ecr-login version 2>&1 | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | first_line || true)"
  printf '%s; ecr-credential-helper %s' "$(aws --version 2>&1 | first_line | awk '{print $1}')" "${v:-unknown}"
}

tool_install() {
  local tag ver base
  require_tool 15
  tag="$(resolve_release_tag "${ECR_HELPER_VERSION:-}" awslabs/amazon-ecr-credential-helper v)" || die "Could not determine the latest credential-helper version. Set ECR_HELPER_VERSION=x.y.z."
  ver="${tag#v}"
  base="https://amazon-ecr-credential-helper-releases.s3.us-east-2.amazonaws.com/${ver}/linux-${ARCH_GO}"
  log_info "Installing amazon-ecr-credential-helper ${ver}"
  download_verify "$base/docker-credential-ecr-login" "$TMP_DIR/docker-credential-ecr-login" \
    "$base/docker-credential-ecr-login.sha256" optional docker-credential-ecr-login
  install_binary "$TMP_DIR/docker-credential-ecr-login" docker-credential-ecr-login
}

tool_notes() {
  log_info "Log in manually (works without the helper):"
  log_info "  aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com"
  log_info "Or let Docker use the helper - add this to ~/.docker/config.json (not changed by this installer):"
  log_info '  { "credHelpers": { "<account-id>.dkr.ecr.<region>.amazonaws.com": "ecr-login" } }'
  command -v docker >/dev/null 2>&1 || log_warn "Docker is not installed - use option 7."
}

tool_main "$@"
