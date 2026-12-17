#!/usr/bin/env bash
# =============================================================================
# 23 - SonarQube
#
# The SonarQube SERVER needs a database, Java and kernel tuning, and is
# normally run in Docker/Kubernetes - it is NOT installed by this script.
# What you need on build machines is the client: SonarScanner CLI. It is
# downloaded from SonarSource's official download site, extracted to
# /opt/sonar-scanner and exposed as /usr/local/bin/sonar-scanner. The release
# bundles its own Java runtime. A published .sha256 is verified when available.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=23
TOOL_NAME="SonarQube"
TOOL_HELP="  SONAR_SCANNER_VERSION=6.2.1.4610   SonarScanner version (default: latest)
"

tool_version() {
  local v=""
  command -v sonar-scanner >/dev/null 2>&1 || return 1
  v="$(read_marker sonar-scanner || true)"
  if [[ -z "$v" ]]; then
    v="$(sonar-scanner --version 2>&1 | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+(\.[0-9]+)?' | first_line || true)"
  fi
  printf 'SonarScanner %s (scanner CLI)' "${v:-installed}"
}

tool_install() {
  local ver arch asset url target
  ver="$(resolve_release_tag "${SONAR_SCANNER_VERSION:-}" SonarSource/sonar-scanner-cli "")" || die "Could not determine the latest SonarScanner version. Set SONAR_SCANNER_VERSION=x.y.z.n."
  [[ "$ARCH_GO" == "amd64" ]] && arch="x64" || arch="aarch64"
  asset="sonar-scanner-cli-${ver}-linux-${arch}.zip"
  url="https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/${asset}"
  log_info "Installing SonarScanner ${ver}"
  download_verify "$url" "$TMP_DIR/$asset" "${url}.sha256" optional "$asset"
  unzip -q "$TMP_DIR/$asset" -d "$TMP_DIR"
  target="/opt/sonar-scanner-${ver}-linux-${arch}"
  as_root rm -rf "$target"
  as_root mv "$TMP_DIR/sonar-scanner-${ver}-linux-${arch}" "$target"
  as_root ln -sfn "$target" /opt/sonar-scanner
  # A small wrapper (not a symlink) because the scanner script locates its
  # installation relative to its own path.
  printf '#!/bin/sh\nexec /opt/sonar-scanner/bin/sonar-scanner "$@"\n' > "$TMP_DIR/sonar-scanner"
  install_binary "$TMP_DIR/sonar-scanner" sonar-scanner
  write_marker sonar-scanner "$ver"
}

tool_notes() {
  log_info "Only the scanner (client) was installed. Point it at your SonarQube/SonarCloud server with a token you create there:"
  log_info "  sonar-scanner -Dsonar.host.url=<URL> -Dsonar.token=<TOKEN> -Dsonar.projectKey=<KEY>"
  log_info "To run the SonarQube server itself, a common approach is:  docker run -d -p 9000:9000 sonarqube:community  (needs option 7)."
}

tool_main "$@"
