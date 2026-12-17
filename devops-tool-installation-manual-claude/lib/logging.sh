#!/usr/bin/env bash
# =============================================================================
# lib/logging.sh - Console output and log-file helpers.
#
# This file is SOURCED by other scripts; it is not meant to be executed.
#
# What it provides:
#   * log_info / log_ok / log_warn / log_error / log_step / log_cmd / log_debug
#   * log_init       - creates a timestamped log file in ./logs
#   * die, unsupported, missing_prereq - stop the script with a meaningful code
#   * redaction of obvious secrets (passwords, tokens, API keys) in the log file
#
# Exit codes used by every installation script (install.sh understands them):
#   0  installed successfully
#   1  failed
#   3  not supported on this operating system / CPU
#   4  a prerequisite (for example a credential) is missing
#   10 already installed - nothing to do
# =============================================================================

[[ -n "${_LOGGING_LOADED:-}" ]] && return 0
_LOGGING_LOADED=1

EX_OK=0
EX_FAIL=1
EX_UNSUPPORTED=3
EX_PREREQ=4
EX_SKIPPED=10

# Colours are used only when writing to a terminal and NO_COLOR is not set.
if [[ -t 2 && -z "${NO_COLOR:-}" ]]; then
  C_RESET=$'\033[0m'; C_RED=$'\033[31m'; C_GREEN=$'\033[32m'
  C_YELLOW=$'\033[33m'; C_BLUE=$'\033[34m'; C_BOLD=$'\033[1m'; C_DIM=$'\033[2m'
else
  C_RESET=""; C_RED=""; C_GREEN=""; C_YELLOW=""; C_BLUE=""; C_BOLD=""; C_DIM=""
fi

LOG_FILE="${LOG_FILE:-}"

# _redact: filter that masks common secret patterns. Used for everything that
# is written to the log file so credentials never end up on disk in clear text.
_redact() {
  sed -u -E \
    -e 's/((password|passwd|secret|token|api[_-]?key|access[_-]?key|private[_-]?key)[A-Za-z_]*[=:] *)[^ ",]+/\1****/Ig' \
    -e 's/(superuser is *: *)[^ ]+/\1****/Ig'
}

# _log_file LEVEL MESSAGE - append one line to the log file (if there is one).
_log_file() {
  [[ -n "${LOG_FILE:-}" ]] || return 0
  local line
  line="$(date '+%Y-%m-%d %H:%M:%S') [$1] $2"
  if [[ "${line,,}" =~ (password|passwd|token|secret|key) ]]; then
    printf '%s\n' "$line" | _redact >> "$LOG_FILE"
  else
    printf '%s\n' "$line" >> "$LOG_FILE"
  fi
}

# _note_problem TEXT - install.sh sets ERROR_SUMMARY_FILE so that the final
# summary can show WHY a tool failed (the last meaningful error message).
_note_problem() {
  [[ -n "${ERROR_SUMMARY_FILE:-}" ]] || return 0
  printf '%s\n' "$1" | _redact >> "$ERROR_SUMMARY_FILE" 2>/dev/null || true
}

# All messages go to stderr so that functions which print a value on stdout
# (and are used inside $(...)) never get log lines mixed into their result.
log_info()  { printf '%s[INFO]%s  %s\n' "$C_BLUE"   "$C_RESET" "$*" >&2; _log_file INFO  "$*"; }
log_ok()    { printf '%s[ OK ]%s  %s\n' "$C_GREEN"  "$C_RESET" "$*" >&2; _log_file OK    "$*"; }
log_warn()  { printf '%s[WARN]%s  %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; _log_file WARN  "$*"; }
log_error() { printf '%s[FAIL]%s  %s\n' "$C_RED"    "$C_RESET" "$*" >&2; _log_file ERROR "$*"; _note_problem "$*"; }
log_step()  { printf '\n%s==> %s%s\n' "$C_BOLD" "$*" "$C_RESET" >&2;     _log_file STEP  "$*"; }
log_cmd()   { printf '%s  $ %s%s\n' "$C_DIM" "$*" "$C_RESET" >&2;        _log_file CMD   "$*"; }
log_debug() { _log_file DEBUG "$*"; }

# log_init NAME - choose (or reuse) the log file for this run.
# If LOG_FILE is already set (install.sh sets it) every script appends to it.
log_init() {
  local name="${1:-install}" dir
  if [[ -z "${LOG_FILE:-}" ]]; then
    dir="${LOG_DIR:-${REPO_ROOT:-.}/logs}"
    if ! mkdir -p "$dir" 2>/dev/null || [[ ! -w "$dir" ]]; then
      dir="${TMPDIR:-/tmp}/devops-tool-installation-logs-$(id -u)"
      mkdir -p "$dir"
    fi
    LOG_FILE="$dir/${name}-$(date +%Y%m%d-%H%M%S).log"
  fi
  : >> "$LOG_FILE" || { LOG_FILE=""; return 1; }
  chmod 600 "$LOG_FILE" 2>/dev/null || true
  export LOG_FILE
}

# die MESSAGE [EXIT_CODE] - print an error and stop.
die() { log_error "$1"; exit "${2:-1}"; }

# unsupported MESSAGE - the tool cannot be installed on this OS/CPU (exit 3).
unsupported() { log_warn "NOT SUPPORTED: $1"; _note_problem "$1"; exit 3; }

# missing_prereq MESSAGE - something the user must provide first (exit 4).
missing_prereq() { log_warn "PREREQUISITE MISSING: $1"; _note_problem "$1"; exit 4; }
