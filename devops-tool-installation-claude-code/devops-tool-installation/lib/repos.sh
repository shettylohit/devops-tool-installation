#!/usr/bin/env bash
# =============================================================================
# lib/repos.sh - Vendor repositories used by more than one tool.
#
# SOURCED by lib/common.sh. Each function modifies the system's package
# repositories (apt sources / yum repo files) - the calling script says so.
# =============================================================================

[[ -n "${_REPOS_LOADED:-}" ]] && return 0
_REPOS_LOADED=1

# setup_hashicorp_repo - official HashiCorp repo (Terraform, Vault, ...).
setup_hashicorp_repo() {
  if is_debian_family; then
    apt_add_repo hashicorp "https://apt.releases.hashicorp.com/gpg" \
      "https://apt.releases.hashicorp.com ${OS_CODENAME} main"
  else
    local flavor="RHEL"
    is_amzn && flavor="AmazonLinux"
    yum_add_repo_url hashicorp "https://rpm.releases.hashicorp.com/${flavor}/hashicorp.repo"
  fi
}

# setup_grafana_repo - official Grafana repo (Grafana, Loki, ...).
setup_grafana_repo() {
  if is_debian_family; then
    apt_add_repo grafana "https://apt.grafana.com/gpg.key" "https://apt.grafana.com stable main"
  else
    yum_add_repo_stdin grafana <<'EOF'
[grafana]
name=grafana
baseurl=https://rpm.grafana.com
repo_gpgcheck=1
enabled=1
gpgcheck=1
gpgkey=https://rpm.grafana.com/gpg.key
sslverify=1
sslcacert=/etc/pki/tls/certs/ca-bundle.crt
EOF
  fi
}
