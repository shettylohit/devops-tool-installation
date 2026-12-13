#!/usr/bin/env bash
# ============================================================
# Tool: AWS ECR
# Level: level-2
# Purpose: ECR is an AWS managed registry. Installs AWS CLI and documents login/use commands.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "aws-ecr"
