#!/usr/bin/env bash
# ============================================================
# Tool: CloudFormation
# Level: level-2
# Purpose: CloudFormation is an AWS managed service; installs AWS CLI and provides usage guidance.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "cloudformation"
