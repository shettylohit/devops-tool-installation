#!/usr/bin/env bash
# =============================================================================
# 08 - Docker Compose
#
# Installs Docker Compose v2 as a Docker CLI plugin from the official GitHub
# release (github.com/docker/compose), verifying its published SHA-256.
# The plugin goes to /usr/local/libexec/docker/cli-plugins so that
# "docker compose" works; a "docker-compose" command is linked as well.
# (If you installed Docker with option 7 on Ubuntu/Debian/RHEL-family, the
# compose plugin is already present and this script simply skips.)
#
# Needs sudo: yes (writes to /usr/local).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=8
TOOL_NAME="Docker Compose"
TOOL_HELP="  COMPOSE_VERSION=2.29.7   version to install (default: latest)
"
PLUGIN_DIR="/usr/local/libexec/docker/cli-plugins"

tool_version() {
  local v
  if command -v docker >/dev/null 2>&1 && v="$(docker compose version --short 2>/dev/null)" && [[ -n "$v" ]]; then
    printf 'Docker Compose %s' "$v"; return 0
  fi
  if command -v docker-compose >/dev/null 2>&1 && v="$(docker-compose version --short 2>/dev/null)" && [[ -n "$v" ]]; then
    printf 'Docker Compose %s' "$v"; return 0
  fi
  return 1
}

tool_install() {
  local tag asset base
  tag="$(resolve_release_tag "${COMPOSE_VERSION:-}" docker/compose v)" || die "Could not determine the latest Compose version. Set COMPOSE_VERSION=x.y.z."
  asset="docker-compose-linux-${ARCH}"
  base="https://github.com/docker/compose/releases/download/${tag}"
  log_info "Installing Docker Compose ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/${asset}.sha256" required "$asset"

  as_root install -d -m 0755 "$PLUGIN_DIR"
  as_root install -m 0755 "$TMP_DIR/$asset" "$PLUGIN_DIR/docker-compose"
  if command -v docker-compose >/dev/null 2>&1; then
    log_info "A 'docker-compose' command already exists; leaving it in place."
  else
    as_root ln -sfn "$PLUGIN_DIR/docker-compose" /usr/local/bin/docker-compose
  fi
  command -v docker >/dev/null 2>&1 || log_warn "Docker is not installed yet. Compose needs Docker - install option 7."
}

tool_notes() { log_info "Use it with:  docker compose up -d   (or the legacy command: docker-compose up -d)"; }

tool_main "$@"
