#!/usr/bin/env bash
# =============================================================================
# 24 - Nexus/JFrog
#
# Sonatype Nexus Repository and JFrog Artifactory are SERVERS (Java/Docker/
# Kubernetes workloads) and are NOT installed by this script. It installs the
# JFrog CLI ("jf"), the official client for Artifactory/Xray, from JFrog's
# release server (releases.jfrog.io). The version is resolved from the project's
# GitHub releases; a checksum is verified when JFrog publishes one.
# Nexus has no official standalone CLI: use curl/your package manager's
# client (mvn, npm, pip, docker) against your Nexus URL.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=24
TOOL_NAME="Nexus/JFrog"
TOOL_HELP="  JFROG_CLI_VERSION=2.71.0   JFrog CLI version (default: latest)
"

tool_version() {
  command -v jf >/dev/null 2>&1 || return 1
  jf --version 2>/dev/null | first_line
}

tool_install() {
  local tag ver url
  tag="$(resolve_release_tag "${JFROG_CLI_VERSION:-}" jfrog/jfrog-cli v)" || die "Could not determine the latest JFrog CLI version. Set JFROG_CLI_VERSION=x.y.z."
  ver="${tag#v}"
  url="https://releases.jfrog.io/artifactory/jfrog-cli/v2-jf/${ver}/jfrog-cli-linux-${ARCH_GO}/jf"
  log_info "Installing JFrog CLI ${ver}"
  download_verify "$url" "$TMP_DIR/jf" "${url}.sha256" optional jf
  install_binary "$TMP_DIR/jf" jf
  as_root ln -sfn /usr/local/bin/jf /usr/local/bin/jfrog
}

tool_notes() {
  log_info "Configure a server with your own credentials:  jf config add   (interactive; secrets are not stored by this installer)"
  log_info "The Nexus / Artifactory servers themselves are not installed by this option."
}

tool_main "$@"
