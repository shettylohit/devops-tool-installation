#!/usr/bin/env bash
# =============================================================================
# 29 - Loki
#
# Installs Grafana Loki from the OFFICIAL Grafana repository (GPG-signed
# packages) and enables + starts the "loki" service with the package's default
# single-node configuration (/etc/loki/config.yml, port 3100).
# Promtail is not installed (it has reached end of life; Grafana Alloy is the
# replacement and is available from the same repository).
#
# System changes (explained): adds the Grafana apt/yum repository and key,
# installs "loki", enables a systemd service.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=29
TOOL_NAME="Loki"
TOOL_HELP="  LOKI_VERSION=3.2.1   install this version (prefix match)
"

tool_version() {
  pkg_installed loki || return 1
  printf 'Loki %s' "$(pkg_version loki)"
}

tool_install() {
  log_info "Adding the official Grafana repository (modifies /etc/apt or /etc/yum.repos.d)."
  setup_grafana_repo
  pkg_install_pinned loki "${LOKI_VERSION:-}"
  svc_enable_start loki
}

tool_notes() {
  log_info "Loki API: http://127.0.0.1:3100/ready   Config: /etc/loki/config.yml"
  log_info "Loki has no authentication by default - do not expose port 3100 publicly. Add it to Grafana as a data source (option 19)."
}

tool_main "$@"
