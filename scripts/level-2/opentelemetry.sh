#!/usr/bin/env bash
# ============================================================
# Tool: OpenTelemetry
# Level: level-2
# Purpose: Deploy OpenTelemetry Collector using a starter config and Docker Compose.
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "opentelemetry"
