#!/usr/bin/env bash
# ============================================================
# Tool: Kubernetes
# Level: level-1
# Purpose: Kubernetes is a cluster platform. Install a local cluster with kind or Minikube, or use a managed service.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "kubernetes"
