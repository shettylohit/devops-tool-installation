#!/usr/bin/env bash
# =============================================================================
# 17 - Nginx
#
# Installs Nginx from your distribution's repositories (Amazon Linux 2 uses
# "amazon-linux-extras install nginx1"), tests the configuration and enables +
# starts the service. This is the distribution's build, not nginx.org's.
# Existing configuration under /etc/nginx is never modified.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=17
TOOL_NAME="Nginx"

tool_version() {
  command -v nginx >/dev/null 2>&1 || return 1
  nginx -v 2>&1 | first_line
}

tool_install() {
  warn_version_ignored NGINX_VERSION "Nginx is installed from your distribution's repository"
  if is_al2; then
    run as_root amazon-linux-extras install -y nginx1
  else
    pkg_install nginx
  fi
  if run as_root nginx -t; then
    svc_enable_start nginx
  else
    log_warn "Nginx is installed, but its configuration test failed (see above), so the service was NOT started. Fix the configuration, then: sudo systemctl enable --now nginx"
  fi
}

tool_notes() {
  log_info "Nginx serves on port 80. Allow it in your EC2 security group / firewall (RHEL family: sudo firewall-cmd --add-service=http --permanent && sudo firewall-cmd --reload)."
  log_info "Config: /etc/nginx/   Test after edits: sudo nginx -t   Reload: sudo systemctl reload nginx"
}

tool_main "$@"
