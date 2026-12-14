#!/usr/bin/env bash
# 26 - CloudFormation
# Individual entry point; shared implementation lives in lib/common.sh.
set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
install_tool 26
