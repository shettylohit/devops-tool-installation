#!/usr/bin/env bash
# =============================================================================
# 05 - Jenkins
#
# Installs the Jenkins LTS package from the OFFICIAL Jenkins repository
# (pkg.jenkins.io) and Java 17 (required by Jenkins), then enables and starts
# the "jenkins" service on port 8080.
#
# System changes (explained): adds a Jenkins apt/yum repository + signing key,
# installs packages (Java, fontconfig, jenkins), enables a systemd service.
# Needs sudo: yes.  Supported: Ubuntu 20.04+, Debian 12+ (Java 17 needed),
# Amazon Linux 2023/2 (best effort), RHEL/Rocky/Alma 8+.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=5
TOOL_NAME="Jenkins"
TOOL_HELP="  JENKINS_VERSION=2.479.2   install this exact package version (prefix match)
"

tool_version() {
  pkg_installed jenkins || return 1
  pkg_version jenkins
}

tool_prereq() {
  have_systemd || log_warn "systemd is not running here; Jenkins will be installed but the service cannot be started."
}

tool_install() {
  # 1. Java 17+ (Jenkins no longer runs on Java 11)
  ensure_java 17
  pkg_install fontconfig

  # 2. Official repository
  if is_debian_family; then
    log_info "Adding the official Jenkins apt repository (modifies /etc/apt)."
    apt_add_repo jenkins "https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key" \
      "https://pkg.jenkins.io/debian-stable binary/"
  else
    log_info "Adding the official Jenkins yum repository (modifies /etc/yum.repos.d)."
    yum_add_repo_url jenkins "https://pkg.jenkins.io/redhat-stable/jenkins.repo"
    rpm_import_key "https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key"
  fi

  # 3. Jenkins itself + service
  pkg_install_pinned jenkins "${JENKINS_VERSION:-}"
  svc_enable_start jenkins
}

tool_notes() {
  log_info "Jenkins listens on port 8080 (open it in your EC2 security group / firewall only for trusted IPs)."
  log_info "Unlock it with the one-time password:  sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
  log_info "Then browse to http://<server-ip>:8080 and follow the setup wizard."
}

tool_main "$@"
