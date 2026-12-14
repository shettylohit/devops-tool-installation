#!/usr/bin/env bash
# =============================================================================
# 27 - OpenTelemetry
#
# Installs the OpenTelemetry Collector "contrib" distribution (otelcol-contrib)
# from the project's official GitHub release as a .deb / .rpm package. The
# package comes with a systemd service and a default configuration in
# /etc/otelcol-contrib/config.yaml. The SHA-256 from the release's checksums
# file is verified before installing.
#
# These packages are not GPG-signed by the project; on RHEL-family systems the
# script therefore retries the local-file install without an rpm signature check
# (after the checksum has been verified). Application SDKs/instrumentation are
# installed per language in your own projects and are not covered here.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=27
TOOL_NAME="OpenTelemetry"
TOOL_HELP="  OTELCOL_VERSION=0.115.0   collector version (default: latest)
"

tool_version() {
  command -v otelcol-contrib >/dev/null 2>&1 || return 1
  otelcol-contrib --version 2>/dev/null | first_line
}

tool_install() {
  local tag ver ext asset base
  tag="$(resolve_release_tag "${OTELCOL_VERSION:-}" open-telemetry/opentelemetry-collector-releases v)" || die "Could not determine the latest collector version. Set OTELCOL_VERSION=x.y.z."
  ver="${tag#v}"
  if is_debian_family; then ext="deb"; else ext="rpm"; fi
  asset="otelcol-contrib_${ver}_linux_${ARCH_GO}.${ext}"
  base="https://github.com/open-telemetry/opentelemetry-collector-releases/releases/download/${tag}"
  log_info "Installing OpenTelemetry Collector (contrib) ${ver}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" \
    "$base/opentelemetry-collector-releases_otelcol-contrib_checksums.txt" required "$asset"
  install_local_pkg "$TMP_DIR/$asset" 1
  svc_enable_start otelcol-contrib
}

tool_notes() {
  log_info "Edit /etc/otelcol-contrib/config.yaml for your receivers/exporters, then:  sudo systemctl restart otelcol-contrib"
  log_info "Review the default receiver endpoints before exposing the collector to a network."
}

tool_main "$@"
