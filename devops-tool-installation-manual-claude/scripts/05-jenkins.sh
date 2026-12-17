#!/usr/bin/env bash
# =============================================================================
# 05 - Jenkins
#
# Installs the Jenkins LTS package from the OFFICIAL Jenkins repository
# (pkg.jenkins.io) and Java 21 (what Jenkins' documentation now uses), then enables and starts
# the "jenkins" service on port 8080.
#
# System changes (explained): adds a Jenkins apt/yum repository + signing key,
# installs packages (Java, fontconfig, jenkins), enables a systemd service.
# Needs sudo: yes.  Supported: Ubuntu 22.04+ (Java 21 from the OS repos), Debian 13,
# Amazon Linux 2023/2 (best effort), RHEL/Rocky/Alma 8+.
# Repository signing: Jenkins replaced its signing key in Dec 2025; this script
# uses the current key (jenkins.io-2026.key, fingerprint 5E386EAD...ABFC68).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=5
TOOL_NAME="Jenkins"
TOOL_HELP="  JENKINS_VERSION=2.479.2   install this exact package version (prefix match)
  JENKINS_JAVA=17           Java major version to require (default 21; 17 only for older Jenkins)
"

tool_version() {
  pkg_installed jenkins || return 1
  pkg_version jenkins
}

tool_prereq() {
  have_systemd || log_warn "systemd is not running here; Jenkins will be installed but the service cannot be started."
}

tool_install() {
  # 1. Java (Jenkins no longer runs on Java 11; the current docs use Java 21)
  ensure_java "${JENKINS_JAVA:-21}"
  pkg_install fontconfig

  # 2. Official repository
  if is_debian_family; then
    log_info "Adding the official Jenkins apt repository (modifies /etc/apt)."
    apt_add_repo jenkins "https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key" \
      "https://pkg.jenkins.io/debian-stable binary/"
  else
    log_info "Adding the official Jenkins yum repository (modifies /etc/yum.repos.d)."
    yum_add_repo_url jenkins "https://pkg.jenkins.io/rpm-stable/jenkins.repo"
    rpm_import_key "https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key"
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
