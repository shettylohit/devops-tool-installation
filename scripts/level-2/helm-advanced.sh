#!/usr/bin/env bash
# ============================================================
# Tool: Helm advanced
# Level: level-2
# Purpose: Install Helm CLI and useful plugins are intentionally not auto-installed; cluster-specific chart workflows are documented.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "helm-advanced"
