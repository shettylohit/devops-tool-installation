#!/usr/bin/env bash
# =============================================================================
# 47 - Dynatrace
#
# Always installs the Monaco CLI (Dynatrace configuration-as-code) from the
# official GitHub release; its published SHA-256 is verified.
#
# OneAgent (the host monitoring agent) needs credentials for YOUR Dynatrace
# environment, so it is installed ONLY if both are provided as environment
# variables:
#     DT_ENV_URL     e.g. https://abc12345.live.dynatrace.com
#     DT_PAAS_TOKEN  a token with "PaaS integration - Installer download" scope
# In that case the installer is downloaded from your environment (the token is
# sent via a temporary 0600 header file, never on a command line), its
# Dynatrace signature is verified with Dynatrace's root certificate using
# openssl (official procedure), and it is run as root. Tokens are never stored.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=47
TOOL_NAME="Dynatrace"
TOOL_HELP="  MONACO_VERSION=2.17.0     Monaco version (default: latest)
  DT_ENV_URL=https://<id>.live.dynatrace.com   } both needed to also install OneAgent
  DT_PAAS_TOKEN=...                            }
"

tool_version() {
  local v="" parts=()
  if command -v monaco >/dev/null 2>&1; then
    v="$(monaco version 2>/dev/null | first_line)"
    [[ "$v" == monaco\ version* ]] || v="monaco $(read_marker monaco || echo installed)"
    parts+=("$v")
  fi
  [[ -d /opt/dynatrace/oneagent ]] && parts+=("OneAgent installed")
  (( ${#parts[@]} > 0 )) || return 1
  local IFS=';'; printf '%s' "${parts[*]}"
}

install_monaco() {
  local tag base asset
  tag="$(resolve_release_tag "${MONACO_VERSION:-}" Dynatrace/dynatrace-configuration-as-code v)" || die "Could not determine the latest Monaco version. Set MONACO_VERSION=x.y.z."
  asset="monaco-linux-${ARCH_GO}"
  base="https://github.com/Dynatrace/dynatrace-configuration-as-code/releases/download/${tag}"
  log_info "Installing Monaco ${tag}"
  download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/${asset}.sha256" required "$asset"
  install_binary "$TMP_DIR/$asset" monaco
  write_marker monaco "$tag"
}

install_oneagent() {
  local env_url="${DT_ENV_URL%/}" arch="x86" hdr="$TMP_DIR/dt.hdr" inst="$TMP_DIR/Dynatrace-OneAgent.sh" root="$TMP_DIR/dt-root.cert.pem"
  [[ "$env_url" == https://* ]] || die "DT_ENV_URL must start with https://"
  [[ "$ARCH_GO" == "arm64" ]] && arch="arm"
  ensure_cmd openssl
  ( umask 077; printf 'Authorization: Api-Token %s\n' "$DT_PAAS_TOKEN" > "$hdr" )
  log_info "Downloading the OneAgent installer from your Dynatrace environment."
  fetch "${env_url}/api/v1/deployment/installer/agent/unix/default/latest?arch=${arch}" "$inst" -H "@${hdr}" \
    || die "Could not download the OneAgent installer (check DT_ENV_URL and that the token has the installer-download scope)."
  rm -f "$hdr"
  fetch "https://ca.dynatrace.com/dt-root.cert.pem" "$root" || die "Could not download Dynatrace's root certificate."
  log_info "Verifying the installer's signature with Dynatrace's root certificate."
  ( echo 'Content-Type: multipart/signed; protocol="application/x-pkcs7-signature"; micalg="sha-256"; boundary="--SIGNED-INSTALLER"'
    echo; echo; echo '----SIGNED-INSTALLER'
    cat "$inst" ) | openssl cms -verify -CAfile "$root" > /dev/null \
    || die "The OneAgent installer's signature could NOT be verified. Not installing it."
  log_ok "OneAgent installer signature verified."
  run as_root sh "$inst"
}

tool_install() {
  if ! command -v monaco >/dev/null 2>&1; then install_monaco; fi
  if [[ -n "${DT_ENV_URL:-}" && -n "${DT_PAAS_TOKEN:-}" ]]; then
    if [[ -d /opt/dynatrace/oneagent ]]; then log_info "OneAgent already installed."; else install_oneagent; fi
  else
    log_info "OneAgent not installed: set DT_ENV_URL and DT_PAAS_TOKEN to include it."
  fi
}

tool_notes() {
  log_info "Monaco needs an API token for your environment at run time:  monaco deploy manifest.yaml  (tokens are read from your environment, not stored here)."
}

tool_main "$@"
