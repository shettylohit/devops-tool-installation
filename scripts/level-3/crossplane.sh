#!/usr/bin/env bash
# ============================================================
# Tool: Crossplane
# Level: level-3
# Purpose: Install Helm; Crossplane is deployed to Kubernetes with its chart.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "crossplane"
