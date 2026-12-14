#!/usr/bin/env bash
# =============================================================================
# 07 - Docker
#
# Installs Docker Engine.
#   Ubuntu / Debian / RHEL / Rocky / Alma : official Docker repository
#                                           (download.docker.com): docker-ce,
#                                           docker-ce-cli, containerd.io,
#                                           buildx and compose plugins.
#                                           (Rocky/Alma use Docker's "centos"
#                                           repository - not an official
#                                           Docker support statement.)
#   Amazon Linux 2023 / 2                 : Amazon's own "docker" package
#                                           (Docker's repo does not target AL).
#
# System changes (explained): adds a Docker apt/yum repository + key (not on
# Amazon Linux), enables+starts the docker service, and adds YOUR user to the
# "docker" group. Membership of that group is equivalent to root access on this
# machine; set DOCKER_ADD_USER=0 to skip it.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=7
TOOL_NAME="Docker"
TOOL_HELP="  DOCKER_VERSION=27.3.1   pin Docker CE (not for Amazon Linux)
  DOCKER_ADD_USER=0       do not add your user to the docker group
"

tool_version() {
  command -v docker >/dev/null 2>&1 || return 1
  docker --version | first_line
}

tool_install() {
  local v="${DOCKER_VERSION:-}" repo ce cli
  if is_amzn; then
    warn_version_ignored DOCKER_VERSION "Amazon Linux installs Amazon's own 'docker' package"
    pkg_install docker
  elif is_debian_family; then
    pkg_installed docker.io && log_warn "The distribution package 'docker.io' is installed and may conflict with docker-ce. If the next step fails, remove it: sudo apt-get remove docker.io"
    log_info "Adding the official Docker apt repository (modifies /etc/apt)."
    apt_add_repo docker "https://download.docker.com/linux/${OS_ID}/gpg" \
      "https://download.docker.com/linux/${OS_ID} ${OS_CODENAME} stable"
    ce="docker-ce"; cli="docker-ce-cli"
    [[ -n "$v" ]] && { ce="docker-ce=5:${v}*"; cli="docker-ce-cli=5:${v}*"; }
    pkg_install "$ce" "$cli" containerd.io docker-buildx-plugin docker-compose-plugin
  else
    pkg_installed podman-docker && die "'podman-docker' conflicts with Docker CE. Remove it first:  sudo $PKG_MGR remove podman-docker"
    repo="centos"; [[ "$OS_ID" == "rhel" ]] && repo="rhel"
    log_info "Adding the official Docker yum repository (modifies /etc/yum.repos.d)."
    yum_add_repo_url docker-ce "https://download.docker.com/linux/${repo}/docker-ce.repo"
    ce="docker-ce"; cli="docker-ce-cli"
    [[ -n "$v" ]] && { ce="docker-ce-${v}"; cli="docker-ce-cli-${v}"; }
    pkg_install "$ce" "$cli" containerd.io docker-buildx-plugin docker-compose-plugin
  fi

  svc_enable_start docker

  # Optional convenience: run docker without sudo.
  local u; u="$(target_user)"
  if [[ "${DOCKER_ADD_USER:-1}" == "1" && "$u" != "root" ]]; then
    getent group docker >/dev/null || as_root groupadd docker
    log_warn "Adding user '$u' to the 'docker' group. Members of this group can control Docker, which is equivalent to root access. (DOCKER_ADD_USER=0 skips this.)"
    as_root usermod -aG docker "$u"
    DOCKER_RELOGIN=1
  fi

  if have_systemd; then
    if as_root docker info >/dev/null 2>&1; then
      log_ok "Docker daemon is responding."
    else
      log_warn "Docker is installed but the daemon is not responding yet (check: sudo systemctl status docker)."
    fi
  fi
}

tool_notes() {
  [[ "${DOCKER_RELOGIN:-0}" == "1" ]] && log_info "Log out and back in (or run: newgrp docker) so the docker group applies, then test with: docker run --rm hello-world"
  is_amzn && log_info "Amazon's package has no Compose plugin - install option 8 (Docker Compose) if you need 'docker compose'."
  return 0
}

tool_main "$@"
