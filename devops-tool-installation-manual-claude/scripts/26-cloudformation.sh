#!/usr/bin/env bash
# =============================================================================
# 26 - CloudFormation
#
# CloudFormation is an AWS service driven through the AWS CLI. This option
# installs:
#   * AWS CLI v2  (option 15's script) - "aws cloudformation deploy/validate-template"
#   * cfn-lint    - the official AWS linter for templates, from PyPI in its own
#                   virtual environment (/opt/cfn-lint), needs Python 3.9+
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=26
TOOL_NAME="CloudFormation"
TOOL_HELP="  CFN_LINT_VERSION=1.20.0   cfn-lint version (default: latest)
"

tool_version() {
  command -v aws >/dev/null 2>&1 && command -v cfn-lint >/dev/null 2>&1 || return 1
  [[ "$(aws --version 2>&1 | first_line)" == aws-cli/2* ]] || return 1
  printf '%s; %s' "$(aws --version 2>&1 | first_line | awk '{print $1}')" "$(cfn-lint --version 2>/dev/null | first_line)"
}

tool_install() {
  local spec="cfn-lint"
  require_tool 15
  [[ -n "${CFN_LINT_VERSION:-}" ]] && spec="cfn-lint==${CFN_LINT_VERSION}"
  install_python_cli /opt/cfn-lint "$spec" 9 cfn-lint
}

tool_notes() {
  log_info "Validate a template:  cfn-lint template.yaml    |    aws cloudformation validate-template --template-body file://template.yaml"
}

tool_main "$@"
