#!/usr/bin/env bash
# =============================================================================
# 46 - Datadog
#
# Installs the Datadog Agent 7 with Datadog's official installation script
# (install.datadoghq.com), downloaded to a temporary file first and run as
# root (the vendor-documented method). The script adds Datadog's package
# repository and signing keys, installs "datadog-agent" and starts it.
#
# CREDENTIALS: the agent needs YOUR Datadog API key. Provide it as the
# environment variable DD_API_KEY (and DD_SITE, default datadoghq.com), or type
# it when prompted (input hidden). It is never written to a file by this
# installer, never put on a command line, and masked in logs.
# Without a key the script stops with "prerequisite missing".
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=46
TOOL_NAME="Datadog"
TOOL_HELP="  DD_API_KEY=...                 your Datadog API key (or you will be prompted)
  DD_SITE=datadoghq.eu           your Datadog site (default: datadoghq.com)
  DD_AGENT_MINOR_VERSION=58.0    pin the agent 7.x version (passed to Datadog's installer)
"

tool_version() {
  command -v datadog-agent >/dev/null 2>&1 || return 1
  datadog-agent version 2>/dev/null | first_line
}

tool_prereq() {
  local key="${DD_API_KEY:-}"
  if [[ -z "$key" && -t 0 ]]; then
    printf 'Enter your Datadog API key (input hidden; just press Enter to cancel): ' >&2
    IFS= read -r -s key || key=""
    printf '\n' >&2
  fi
  [[ -n "$key" ]] || missing_prereq "A Datadog API key is required. Run again with the environment variable DD_API_KEY set to your key (and DD_SITE if you are not on datadoghq.com)."
  export DD_API_KEY="$key"
  export DD_SITE="${DD_SITE:-datadoghq.com}"
}

tool_install() {
  local script="$TMP_DIR/install_script_agent7.sh" vars="DD_API_KEY,DD_SITE"
  download_verify "https://install.datadoghq.com/scripts/install_script_agent7.sh" "$script" - optional
  if [[ -n "${DD_AGENT_MINOR_VERSION:-}" ]]; then export DD_AGENT_MINOR_VERSION; vars="${vars},DD_AGENT_MINOR_VERSION"; fi
  log_info "Running Datadog's installer for site ${DD_SITE} (adds Datadog's apt/yum repository and keys)."
  # The key travels in the environment, not on the command line.
  if [[ $EUID -eq 0 ]]; then
    run bash "$script"
  else
    run sudo --preserve-env="$vars" bash "$script"
  fi
  unset DD_API_KEY
}

tool_notes() {
  log_info "Agent status:  sudo datadog-agent status   |   Config: /etc/datadog-agent/datadog.yaml (contains your key - keep it private)"
}

tool_main "$@"
