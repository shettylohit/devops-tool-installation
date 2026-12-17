#!/usr/bin/env bash
# =============================================================================
# 06 - GitHub Actions
#
# GitHub Actions itself is a hosted service. What you install on your own
# machine is the SELF-HOSTED RUNNER. This script downloads the official runner
# from github.com/actions/runner, verifies its SHA-256 checksum (published in
# the release notes) and unpacks it into ~/actions-runner (override with
# RUNNER_DIR). It also installs the runner's OS dependencies.
#
# It does NOT register the runner: that needs a short-lived token from your
# repository/organisation (Settings > Actions > Runners > New self-hosted runner).
# No token is ever stored by this script.
#
# Needs sudo: yes, only for the runner's OS dependencies.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=6
TOOL_NAME="GitHub Actions"
TOOL_HELP="  RUNNER_VERSION=2.321.0   runner version (default: latest)
  RUNNER_DIR=/path         install directory (default: ~/actions-runner)
  GITHUB_TOKEN=...         optional; only used to avoid GitHub API rate limits
"

runner_dir() { printf '%s' "${RUNNER_DIR:-$(target_home)/actions-runner}"; }

tool_version() {
  local d; d="$(runner_dir)"
  [[ -x "$d/config.sh" && -r "$d/.installed-version" ]] || return 1
  printf 'actions-runner %s (in %s)' "$(cat "$d/.installed-version")" "$d"
}

tool_install() {
  local dir tag ver asset url json hash
  local -a auth=()
  dir="$(runner_dir)"
  tag="$(resolve_release_tag "${RUNNER_VERSION:-}" actions/runner v)" || die "Could not determine the latest runner version (network problem or GitHub rate limit). Set RUNNER_VERSION=x.y.z."
  ver="${tag#v}"
  asset="actions-runner-linux-${ARCH_X64}-${ver}.tar.gz"
  log_info "Runner version: $ver  ->  $dir"

  # The runner's SHA-256 is published by GitHub itself. Source 1: the release
  # notes (API; may be rate limited on shared IPs). Source 2: the digest GitHub
  # shows next to each release asset (plain web page, no rate limit).
  [[ -n "${GITHUB_TOKEN:-}" ]] && auth=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
  hash=""
  if json="$(curl -fsSL --retry 2 ${auth[@]+"${auth[@]}"} "https://api.github.com/repos/actions/runner/releases/tags/${tag}" 2>/dev/null)"; then
    hash="$(printf '%s' "$json" | grep -oE "BEGIN SHA linux-${ARCH_X64} -->[0-9a-f]{64}" | grep -oE '[0-9a-f]{64}' | first_line || true)"
  fi
  if [[ -z "$hash" ]]; then
    log_info "Release-notes checksum not available via the API; using the asset digest shown by GitHub."
    json="$(fetch_text "https://github.com/actions/runner/releases/expanded_assets/${tag}" 2>/dev/null || true)"
    hash="$(printf '%s' "$json" | grep -oE "digest for ${asset}\"[^>]*value=\"sha256:[0-9a-f]{64}" | grep -oE '[0-9a-f]{64}$' | first_line || true)"
  fi
  [[ -n "$hash" ]] || die "Could not obtain the published SHA-256 for ${asset} (GitHub API rate limit?). Refusing to install an unverified download. Set GITHUB_TOKEN to raise the limit and try again."

  url="https://github.com/actions/runner/releases/download/${tag}/${asset}"
  log_info "Downloading $url"
  fetch "$url" "$TMP_DIR/$asset" || die "Download failed: $url"
  verify_sha256 "$TMP_DIR/$asset" "$hash"

  # Extract as root and hand the files to the target user. (The temporary
  # download directory is private to whoever started the installer, so a
  # different user - e.g. "ubuntu" when started with sudo - could not read it.)
  local user group
  user="$(target_user)"; group="$(id -gn "$user")"
  as_root install -d -o "$user" -g "$group" -m 0755 "$dir"
  as_root tar -xzf "$TMP_DIR/$asset" -C "$dir" --no-same-owner
  printf '%s\n' "$ver" | as_root tee "$dir/.installed-version" >/dev/null
  as_root chown -R "$user:$group" "$dir"

  log_info "Installing the runner's operating-system dependencies (needs sudo)."
  if ! run as_root "$dir/bin/installdependencies.sh"; then
    log_warn "installdependencies.sh failed. The runner is unpacked but may not start until its dependencies are installed."
  fi
}

tool_notes() {
  local d; d="$(runner_dir)"
  log_info "Next steps (you need a registration token from GitHub):"
  log_info "  cd $d && ./config.sh --url https://github.com/<OWNER>/<REPO> --token <TOKEN>"
  log_info "  ./run.sh            (run interactively)   or   sudo ./svc.sh install && sudo ./svc.sh start"
  log_warn "Self-hosted runners execute workflow code. Only use them with repositories you trust."
}

tool_main "$@"
