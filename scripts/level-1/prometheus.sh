#!/usr/bin/env bash
# ============================================================
# Tool: Prometheus
# Level: level-1
# Purpose: Deploy Prometheus using Docker Compose in /opt/devops-stack/prometheus.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "prometheus"
