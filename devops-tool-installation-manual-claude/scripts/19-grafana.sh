#!/usr/bin/env bash
# =============================================================================
# 19 - Grafana
#
# Installs Grafana OSS from the OFFICIAL Grafana repository (apt.grafana.com /
# rpm.grafana.com; packages are GPG-signed), then enables and starts the
# "grafana-server" service on port 3000.
#
# System changes (explained): adds the Grafana apt/yum repository and key,
# installs the "grafana" package, enables a systemd service.
# The default first login is admin/admin and Grafana forces you to change it.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=19
TOOL_NAME="Grafana"
TOOL_HELP="  GRAFANA_VERSION=11.3.0   install this version (prefix match)
"

tool_version() {
  pkg_installed grafana || return 1
  printf 'Grafana %s' "$(pkg_version grafana)"
}

tool_install() {
  log_info "Adding the official Grafana repository (modifies /etc/apt or /etc/yum.repos.d)."
  setup_grafana_repo
  pkg_install_pinned grafana "${GRAFANA_VERSION:-}"
  svc_enable_start grafana-server
}

tool_notes() {
  log_info "Grafana listens on port 3000: http://<server-ip>:3000  (first login admin / admin - you must change the password)."
  log_info "Open port 3000 only to trusted addresses, or put it behind a reverse proxy with HTTPS."
}

tool_main "$@"
