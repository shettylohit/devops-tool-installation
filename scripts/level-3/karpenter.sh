#!/usr/bin/env bash
# ============================================================
# Tool: Karpenter
# Level: level-3
# Purpose: Karpenter is an EKS node autoscaler. Install Helm and AWS CLI; cluster-specific IAM/CRDs setup is required.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "karpenter"
