#!/usr/bin/env bash
# =============================================================================
# 31 - Postman
#
# The Postman desktop application is a GUI and is not useful on a headless EC2
# instance. This installs the Postman CLI ("postman"), the command-line runner
# for collections, using Postman's official installer script from
# dl-cli.pstmn.io. The script is downloaded to a temporary file first (not piped
# into a shell) and run as root, as the vendor documents. Postman publishes no
# checksum for it, so the HTTPS connection is the only integrity protection.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=31
TOOL_NAME="Postman"

tool_version() {
  command -v postman >/dev/null 2>&1 || return 1
  printf 'Postman CLI %s' "$(postman --version 2>/dev/null | first_line)"
}

tool_install() {
  local script="linux64.sh"
  [[ "$ARCH_GO" == "arm64" ]] && script="linux_arm64.sh"
  download_verify "https://dl-cli.pstmn.io/install/${script}" "$TMP_DIR/postman-cli-install.sh" - optional
  run as_root sh "$TMP_DIR/postman-cli-install.sh"
  hash -r
}

tool_notes() {
  log_info "Sign in with your own API key (not stored by this installer):  postman login --with-api-key <KEY>"
  log_info "Run a collection:  postman collection run <collection-id>     (Newman users: npm install -g newman)"
}

tool_main "$@"
