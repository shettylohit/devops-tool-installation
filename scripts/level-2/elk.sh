#!/usr/bin/env bash
# ============================================================
# Tool: ELK Stack
# Level: level-2
# Purpose: Deploy Elasticsearch, Logstash and Kibana using Docker Compose (resource intensive).
# Prerequisites: Bash, curl, sudo/root; internet access.
# Supported OS families: Ubuntu/Debian and RHEL/Amazon Linux.
# ============================================================
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="$(cd -- "$SCRIPT_DIR/../common" && pwd)"
exec bash "$COMMON_DIR/install-tool.sh" "elk"
