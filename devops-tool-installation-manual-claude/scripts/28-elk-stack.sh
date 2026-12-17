#!/usr/bin/env bash
# =============================================================================
# 28 - ELK Stack (Elasticsearch + Logstash + Kibana)
#
# Installs the three packages from Elastic's OFFICIAL repository
# (artifacts.elastic.co; packages are GPG-signed). Major version defaults to 9;
# choose another with ELK_MAJOR=8.
#
# The services are installed but NOT started: Elasticsearch needs enough RAM
# (4 GB or more recommended) and a deliberate security setup. When
# Elasticsearch is installed it prints a generated password for the "elastic"
# user ON SCREEN. Save it: this installer masks it in the log file, so it cannot
# be recovered from there (reset later with elasticsearch-reset-password).
#
# System changes (explained): adds Elastic's apt/yum repository + key, installs
# the packages and their systemd units (not enabled, not started).
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=28
TOOL_NAME="ELK Stack"
TOOL_HELP="  ELK_MAJOR=9         major version line of the repository (8 or 9)
  ELK_VERSION=9.1.2   install this exact version of all three packages
"

tool_version() {
  pkg_installed elasticsearch && pkg_installed logstash && pkg_installed kibana || return 1
  printf 'Elasticsearch %s, Logstash %s, Kibana %s' "$(pkg_version elasticsearch)" "$(pkg_version logstash)" "$(pkg_version kibana)"
}

tool_prereq() {
  local kb
  kb="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo 2>/dev/null || echo 0)"
  if (( kb < 3500000 )); then
    log_warn "This machine has only $(( kb / 1024 )) MB RAM. Elasticsearch typically needs 4 GB+; it will probably fail to start on small instances (e.g. t2/t3.micro)."
  fi
}

tool_install() {
  local major="${ELK_MAJOR:-9}" v="${ELK_VERSION:-}"
  log_info "Adding Elastic's ${major}.x repository (modifies /etc/apt or /etc/yum.repos.d)."
  if is_debian_family; then
    apt_add_repo "elastic-${major}.x" "https://artifacts.elastic.co/GPG-KEY-elasticsearch" \
      "https://artifacts.elastic.co/packages/${major}.x/apt stable main"
  else
    rpm_import_key "https://artifacts.elastic.co/GPG-KEY-elasticsearch"
    yum_add_repo_stdin "elastic-${major}.x" <<EOF
[elastic-${major}.x]
name=Elastic repository for ${major}.x packages
baseurl=https://artifacts.elastic.co/packages/${major}.x/yum
gpgcheck=1
gpgkey=https://artifacts.elastic.co/GPG-KEY-elasticsearch
enabled=1
autorefresh=1
type=rpm-md
EOF
  fi
  log_warn "Watch for the generated 'elastic' user password printed during the Elasticsearch installation and save it."
  if [[ -z "$v" ]]; then
    pkg_install elasticsearch logstash kibana
  elif [[ "$PKG_MGR" == "apt" ]]; then
    pkg_install "elasticsearch=${v}" "logstash=1:${v}-1" "kibana=${v}"
  else
    pkg_install "elasticsearch-${v}" "logstash-${v}" "kibana-${v}"
  fi
}

tool_notes() {
  log_info "Installed but NOT started. To start them:"
  log_info "  sudo systemctl daemon-reload && sudo systemctl enable --now elasticsearch"
  log_info "  sudo /usr/share/elasticsearch/bin/elasticsearch-create-enrollment-token -s kibana   (then configure Kibana with it)"
  log_info "  sudo systemctl enable --now kibana   |   sudo systemctl enable --now logstash (after adding a pipeline in /etc/logstash/conf.d/)"
}

tool_main "$@"
