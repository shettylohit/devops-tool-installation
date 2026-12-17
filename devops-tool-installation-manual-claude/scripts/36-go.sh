#!/usr/bin/env bash
# =============================================================================
# 36 - Go
#
# Installs the Go toolchain from the official download server (go.dev /
# dl.google.com), verifying the published SHA-256, into /usr/local/go (the
# location recommended by the Go project; an older /usr/local/go is replaced).
# "go" and "gofmt" are linked into /usr/local/bin and a PATH snippet is placed
# in /etc/profile.d/go.sh (only if you do not already have one).
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=36
TOOL_NAME="Go"
TOOL_HELP="  GO_VERSION=1.23.4   version to install (default: latest stable)
"
export PATH="$PATH:/usr/local/go/bin"

tool_version() {
  command -v go >/dev/null 2>&1 || return 1
  go version 2>/dev/null | first_line
}

tool_install() {
  local ver file base
  if [[ -n "${GO_VERSION:-}" ]]; then
    ver="go${GO_VERSION#go}"
  else
    ver="$(fetch_text "https://go.dev/VERSION?m=text" | first_line)" || die "Could not read the latest Go version from go.dev."
  fi
  [[ "$ver" =~ ^go[0-9]+\.[0-9]+ ]] || die "Unexpected Go version string: '$ver'"
  file="${ver}.linux-${ARCH_GO}.tar.gz"
  base="https://dl.google.com/go"
  log_info "Installing ${ver}"
  download_verify "$base/$file" "$TMP_DIR/$file" "$base/${file}.sha256" required "$file"

  as_root rm -rf /usr/local/go
  as_root tar -C /usr/local -xzf "$TMP_DIR/$file"
  as_root ln -sfn /usr/local/go/bin/go /usr/local/bin/go
  as_root ln -sfn /usr/local/go/bin/gofmt /usr/local/bin/gofmt

  printf '%s\n' 'export PATH="$PATH:/usr/local/go/bin"' > "$TMP_DIR/go.sh"
  install_config_if_absent "$TMP_DIR/go.sh" /etc/profile.d/go.sh 0644
}

tool_notes() { log_info "Open a new shell (or 'source /etc/profile.d/go.sh'). Try:  go version   |   go env GOPATH"; }

tool_main "$@"
