#!/usr/bin/env bash
# =============================================================================
# 37 - Pulumi
#
# Installs the Pulumi CLI from the official GitHub release (pulumi/pulumi),
# verified against the release's checksums file. Files go to /opt/pulumi and the
# pulumi executables are linked into /usr/local/bin (language hosts must sit
# next to "pulumi" on the PATH). Pulumi Cloud login (token) is yours to do.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=37
TOOL_NAME="Pulumi"
TOOL_HELP="  PULUMI_VERSION=3.140.0   version to install (default: latest)
"

tool_version() {
  command -v pulumi >/dev/null 2>&1 || return 1
  printf 'Pulumi %s' "$(pulumi version 2>/dev/null | first_line)"
}

tool_install() {
  local tag ver arch asset base f
  tag="$(resolve_release_tag "${PULUMI_VERSION:-}" pulumi/pulumi v)" || die "Could not determine the latest Pulumi version. Set PULUMI_VERSION=x.y.z."
  ver="${tag#v}"
  [[ "$ARCH_GO" == "amd64" ]] && arch="x64" || arch="arm64"
  asset="pulumi-${tag}-linux-${arch}.tar.gz"
  base="https://github.com/pulumi/pulumi/releases/download/${tag}"
  log_info "Installing Pulumi ${ver}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/pulumi-${ver}-checksums.txt" required "$asset"
  tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR"
  [[ -x "$TMP_DIR/pulumi/pulumi" ]] || die "The archive did not contain pulumi/pulumi."
  as_root rm -rf /opt/pulumi
  as_root mv "$TMP_DIR/pulumi" /opt/pulumi
  for f in /opt/pulumi/pulumi*; do
    as_root ln -sfn "$f" "/usr/local/bin/$(basename "$f")"
  done
}

tool_notes() {
  log_info "Log in to your chosen backend yourself:  pulumi login   (Pulumi Cloud) or  pulumi login --local   (state on this machine)"
}

tool_main "$@"
