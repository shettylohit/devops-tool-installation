#!/usr/bin/env bash
# =============================================================================
# 20 - Trivy
#
# Downloads the Trivy release tarball from the official GitHub project
# (aquasecurity/trivy), verifies it against the release's checksums file and
# installs "trivy" to /usr/local/bin. This works identically on all supported
# distributions. The vulnerability database is downloaded on the first scan.
# Needs sudo: yes (writes to /usr/local/bin).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=20
TOOL_NAME="Trivy"
TOOL_HELP="  TRIVY_VERSION=0.58.0   version to install (default: latest)
"

tool_version() {
  command -v trivy >/dev/null 2>&1 || return 1
  trivy --version 2>/dev/null | first_line
}

tool_install() {
  local tag ver arch asset base
  tag="$(resolve_release_tag "${TRIVY_VERSION:-}" aquasecurity/trivy v)" || die "Could not determine the latest Trivy version. Set TRIVY_VERSION=x.y.z."
  ver="${tag#v}"
  [[ "$ARCH_GO" == "amd64" ]] && arch="64bit" || arch="ARM64"
  asset="trivy_${ver}_Linux-${arch}.tar.gz"
  base="https://github.com/aquasecurity/trivy/releases/download/${tag}"
  log_info "Installing Trivy ${ver}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/trivy_${ver}_checksums.txt" required "$asset"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR" trivy
  install_binary "$TMP_DIR/trivy" trivy
}

tool_notes() { log_info "Try:  trivy image alpine:latest   |   trivy fs .   |   trivy config ."; }

tool_main "$@"
