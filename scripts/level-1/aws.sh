#!/usr/bin/env bash
# ============================================================
# Tool: AWS
# Level: level-1
# Purpose: AWS is a cloud platform, not a local package. Installs AWS CLI and prints service setup guidance.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "aws"
