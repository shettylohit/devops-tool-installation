#!/usr/bin/env bash
# =============================================================================
# 34 - Checkov
#
# Installs Checkov (infrastructure-as-code security scanner) from PyPI into its
# own virtual environment /opt/checkov and links /usr/local/bin/checkov.
# Requires Python 3.9+; a newer python3.x package is installed from your
# distribution where needed and available (otherwise the script stops with a
# clear message).
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=34
TOOL_NAME="Checkov"
TOOL_HELP="  CHECKOV_VERSION=3.2.300   version to install (default: latest)
"

tool_version() {
  command -v checkov >/dev/null 2>&1 || return 1
  # Checkov writes a ".logs" folder into the current directory, so run it elsewhere.
  ( cd "${TMPDIR:-/tmp}" && checkov --version 2>/dev/null | first_line )
}

tool_install() {
  local spec="checkov"
  [[ -n "${CHECKOV_VERSION:-}" ]] && spec="checkov==${CHECKOV_VERSION}"
  install_python_cli /opt/checkov "$spec" 9 checkov
}

tool_notes() { log_info "Try:  checkov -d .   (scan a directory of Terraform / CloudFormation / Kubernetes / Dockerfiles)"; }

tool_main "$@"
