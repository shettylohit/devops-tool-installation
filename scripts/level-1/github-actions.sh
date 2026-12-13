#!/usr/bin/env bash
# ============================================================
# Tool: GitHub Actions
# Level: level-1
# Purpose: GitHub Actions is hosted by GitHub. Optionally install the self-hosted runner separately from GitHub's repository settings.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "github-actions"
