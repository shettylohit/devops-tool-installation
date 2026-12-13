#!/usr/bin/env bash
# ============================================================
# Tool: Argo CD
# Level: level-2
# Purpose: Install Argo CD CLI. Deploy Argo CD server into a Kubernetes cluster separately.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "argocd"
