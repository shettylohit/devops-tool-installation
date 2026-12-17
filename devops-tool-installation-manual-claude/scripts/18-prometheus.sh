#!/usr/bin/env bash
# =============================================================================
# 18 - Prometheus
#
# Installs Prometheus from the official GitHub release (prometheus/prometheus),
# verified against the release's sha256sums.txt:
#   * binaries   -> /usr/local/bin/prometheus and promtool
#   * user       -> system user "prometheus" (no login shell)
#   * config     -> /etc/prometheus/prometheus.yml  (never overwritten if it exists)
#   * data       -> /var/lib/prometheus
#   * service    -> /etc/systemd/system/prometheus.service (enabled and started)
#
# Security: by default the web UI listens on 127.0.0.1:9090 only (Prometheus has
# no authentication). To expose it, set PROMETHEUS_LISTEN=0.0.0.0:9090 and
# restrict access with your security group / reverse proxy.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=18
TOOL_NAME="Prometheus"
TOOL_HELP="  PROMETHEUS_VERSION=3.0.1            version (default: latest)
  PROMETHEUS_LISTEN=127.0.0.1:9090    address the web UI listens on
"

tool_version() {
  command -v prometheus >/dev/null 2>&1 || return 1
  printf 'Prometheus %s' "$(prometheus --version 2>&1 | first_line | awk '{print $3}')"
}

tool_install() {
  local tag ver asset base dir listen="${PROMETHEUS_LISTEN:-127.0.0.1:9090}"
  tag="$(resolve_release_tag "${PROMETHEUS_VERSION:-}" prometheus/prometheus v)" || die "Could not determine the latest Prometheus version. Set PROMETHEUS_VERSION=x.y.z."
  ver="${tag#v}"
  asset="prometheus-${ver}.linux-${ARCH_GO}.tar.gz"
  base="https://github.com/prometheus/prometheus/releases/download/${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/sha256sums.txt" required "$asset"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR"
  dir="$TMP_DIR/prometheus-${ver}.linux-${ARCH_GO}"

  # Dedicated unprivileged user and directories
  if ! id prometheus >/dev/null 2>&1; then
    log_info "Creating system user 'prometheus'."
    as_root useradd --system --no-create-home --shell /usr/sbin/nologin prometheus
  fi
  as_root install -d -o prometheus -g prometheus -m 0755 /etc/prometheus /var/lib/prometheus

  # Stop a running instance before replacing its binary (reinstall/upgrade).
  if have_systemd && as_root systemctl is-active --quiet prometheus 2>/dev/null; then
    as_root systemctl stop prometheus
  fi
  install_binary "$dir/prometheus" prometheus
  install_binary "$dir/promtool" promtool

  # Default config only if the user has none.
  install_config_if_absent "$dir/prometheus.yml" /etc/prometheus/prometheus.yml 0644 prometheus:prometheus

  cat > "$TMP_DIR/prometheus.service" <<EOF
[Unit]
Description=Prometheus monitoring system
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
Restart=on-failure
ExecStart=/usr/local/bin/prometheus \\
  --config.file=/etc/prometheus/prometheus.yml \\
  --storage.tsdb.path=/var/lib/prometheus \\
  --web.listen-address=${listen}

[Install]
WantedBy=multi-user.target
EOF
  install_config "$TMP_DIR/prometheus.service" /etc/systemd/system/prometheus.service 0644
  svc_enable_start prometheus
}

tool_notes() {
  log_info "Web UI: http://127.0.0.1:9090 (reach it remotely with an SSH tunnel:  ssh -L 9090:127.0.0.1:9090 user@server)"
  log_info "Config: /etc/prometheus/prometheus.yml   Validate with: promtool check config /etc/prometheus/prometheus.yml"
}

tool_main "$@"
