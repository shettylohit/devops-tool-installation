#!/usr/bin/env bash
# ============================================================
# Tool: Postman
# Level: level-2
# Purpose: Postman Desktop is distributed via vendor packages; this script installs the CLI alternative where available and provides desktop guidance.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "postman"
