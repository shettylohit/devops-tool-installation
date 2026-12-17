#!/usr/bin/env bash
# =============================================================================
# install.sh - DevOps Tool Installation Manager
#
# Shows a numbered menu (1-50). You type one or more numbers separated by
# commas, confirm, and only those tools are installed - one script each from
# the scripts/ directory.
#
#   ./install.sh                 interactive menu (default)
#   ./install.sh --list          print the menu and exit
#   ./install.sh --check         show which tools are installed (all 50)
#   ./install.sh --check 7,8     ... only for the given numbers
#   ./install.sh --select 7,8    non-interactive selection (still asks to confirm)
#   ./install.sh --help
# =============================================================================
set -o pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO_ROOT
# shellcheck source=lib/logging.sh
. "$REPO_ROOT/lib/logging.sh"
# shellcheck source=lib/tools.sh
. "$REPO_ROOT/lib/tools.sh"

ASSUME_YES=0; FORCE=0; DRY_RUN=0; MODE="menu"; SELECT_ARG=""; CHECK_ARG=""
SELECTED=(); INVALID=(); DUPES=()

LINE_EQ="=================================================="
LINE_DASH="--------------------------------------------------"

usage() {
  cat <<EOF
DevOps Tool Installation Manager

Usage: ./install.sh [options]

With no options an interactive numbered menu is shown. Enter one or more tool
numbers separated by commas (for example: 7,8,15,10,16), review the list, and
confirm. Only the selected tools are installed.

Options:
  -h, --help          show this help
  -l, --list          print the numbered tool list and exit
  -c, --check [N,N]   show install status/version (all tools, or the given numbers)
  -s, --select N,N    choose tools without the menu (still asks to confirm)
  -y, --yes           do not ask for confirmation
  -f, --force         reinstall tools even if they are already installed
  -n, --dry-run       show what would run, but do not install anything

Environment variables (optional):
  <TOOL>_VERSION      pick a version, e.g. TERRAFORM_VERSION=1.9.0 ./install.sh
  FORCE_REINSTALL=1   same as --force
  ALLOW_UNSUPPORTED_OS=1   try on a distribution that is not officially supported
  STRICT_VERIFY=1     fail if a vendor publishes no checksum for a download
See README.md for the full list.

Logs are written to: $REPO_ROOT/logs/
EOF
}

print_list() {
  local i
  printf '%s\n' "$LINE_EQ"
  printf '       DevOps Tool Installation Manager\n'
  printf '%s\n\n' "$LINE_EQ"
  for (( i = 1; i <= TOOL_COUNT; i++ )); do
    printf '%2d. %s\n' "$i" "${TOOL_NAME_OF[$i]}"
  done
}

print_menu() {
  print_list
  printf '\n%s\n' "$LINE_DASH"
  printf 'Enter tool number(s), separated by commas.\n'
  printf 'Examples:\n7\n7,8\n7,8,15,10,16\n'
  printf '%s\n\n' "$LINE_DASH"
}

# parse_selection "7, 8 ,15" - fills SELECTED (unique, in the order typed),
# INVALID (rejected entries) and DUPES (repeated numbers that were ignored).
parse_selection() {
  local raw="${1//,/ }" tok n
  local -a toks
  SELECTED=(); INVALID=(); DUPES=()
  read -ra toks <<< "$raw"
  for tok in ${toks[@]+"${toks[@]}"}; do
    if [[ "$tok" =~ ^[0-9]{1,4}$ ]]; then
      n=$(( 10#$tok ))
      if (( n >= 1 && n <= TOOL_COUNT )); then
        if [[ " ${SELECTED[*]-} " == *" $n "* ]]; then DUPES+=("$n"); else SELECTED+=("$n"); fi
      else
        INVALID+=("$tok")
      fi
    else
      INVALID+=("$tok")
    fi
  done
}

# report_selection_problems - print what was wrong; return 1 if unusable.
report_selection_problems() {
  if (( ${#INVALID[@]} > 0 )); then
    log_error "Invalid selection: ${INVALID[*]}. Use whole numbers from 1 to $TOOL_COUNT, separated by commas."
    return 1
  fi
  if (( ${#DUPES[@]} > 0 )); then
    log_warn "Duplicate number(s) ignored: ${DUPES[*]}"
  fi
  if (( ${#SELECTED[@]} == 0 )); then
    log_error "Nothing selected. Enter at least one number."
    return 1
  fi
  return 0
}

ask_selection() {
  local input
  while true; do
    printf 'Your selection: '
    if ! IFS= read -r input; then
      printf '\n'; log_info "No input received. Exiting."; exit 0
    fi
    case "${input,,}" in q|quit|exit) log_info "Nothing installed."; exit 0 ;; esac
    parse_selection "$input"
    if report_selection_problems; then return 0; fi
    printf "(type q to quit)\n"
  done
}

# tool_status N - one-line installed/not installed text using the tool's own script.
tool_status() {
  local script ver
  script="$(tool_script_path "$1")"
  [[ -f "$script" ]] || { printf 'script missing'; return; }
  if ver="$(bash "$script" --version-only 2>/dev/null)" && [[ -n "$ver" ]]; then
    printf 'installed: %s' "$ver"
  else
    printf 'not installed'
  fi
}

show_confirmation() {
  local n
  printf '\n%s\n' "$LINE_EQ"
  printf ' You selected %d tool(s):\n' "${#SELECTED[@]}"
  printf '%s\n' "$LINE_EQ"
  for n in "${SELECTED[@]}"; do
    printf '%3d. %s\n' "$n" "${TOOL_NAME_OF[$n]}"
    printf '       %s\n' "${TOOL_INFO[$n]}"
    printf '       status now: %s\n' "$(tool_status "$n")"
  done
  printf '%s\n' "$LINE_DASH"
  printf ' Already-installed tools are skipped%s.\n' "$([[ $FORCE == 1 ]] && echo ' (NOT with --force: they will be reinstalled)')"
  printf ' Most installs need administrator (sudo) rights and change system\n'
  printf ' packages/repositories. Details: README.md and each tool description above.\n'
  printf '%s\n' "$LINE_DASH"
}

confirm() {
  local ans
  (( ASSUME_YES == 1 )) && return 0
  printf 'Proceed with the installation? [y/N]: '
  IFS= read -r ans || ans="n"
  [[ "${ans,,}" == "y" || "${ans,,}" == "yes" ]]
}

run_selected() {
  local n script rc idx=0 total=${#SELECTED[@]} ver
  declare -A RESULT VERSION REASON
  ERROR_SUMMARY_FILE="$(mktemp)"; export ERROR_SUMMARY_FILE
  local c_inst=0 c_skip=0 c_unsup=0 c_pre=0 c_fail=0

  log_init "install"
  log_info "Log file: $LOG_FILE"
  log_info "Selected: ${SELECTED[*]}"
  export FORCE_REINSTALL="$FORCE"

  if (( DRY_RUN == 1 )); then
    for n in "${SELECTED[@]}"; do
      printf '[dry-run] would run: bash scripts/%02d-%s.sh\n' "$n" "${TOOL_SLUG[$n]}"
    done
    return 0
  fi

  # Authenticate sudo once so the user is not asked again for every tool.
  if [[ $EUID -ne 0 ]]; then
    if command -v sudo >/dev/null 2>&1; then
      log_info "Administrator (sudo) rights are needed to install software. You may be asked for your password."
      if ! sudo -v; then
        log_error "sudo authentication failed. Nothing was installed."
        log_error "Run this as a user that may use sudo (on EC2 Ubuntu the 'ubuntu' user can). If you redirect the output to a file, run 'sudo -v' first so you can type the password."
        exit 1
      fi
    else
      log_warn "sudo is not installed and you are not root: tools that need administrator rights will fail."
    fi
  fi

  for n in "${SELECTED[@]}"; do
    idx=$(( idx + 1 ))
    script="$(tool_script_path "$n")"
    log_step "[$idx/$total] #$n ${TOOL_NAME_OF[$n]}"
    if [[ ! -f "$script" ]]; then
      log_error "Script not found: $script"
      RESULT[$n]="FAILED"; c_fail=$(( c_fail + 1 )); continue
    fi
    : > "$ERROR_SUMMARY_FILE"
    bash "$script"; rc=$?
    # Last meaningful problem text of this tool (generic follow-up lines skipped).
    REASON[$n]="$(grep -vE '^(Installation of .* stopped|Details are in|Step failed|See the log)' "$ERROR_SUMMARY_FILE" | tail -n 1 | cut -c1-180)"
    ver="$(bash "$script" --version-only 2>/dev/null)" || ver=""
    VERSION[$n]="$ver"
    case "$rc" in
      0)  RESULT[$n]="INSTALLED";                 c_inst=$(( c_inst + 1 )) ;;
      10) RESULT[$n]="SKIPPED (already installed)"; c_skip=$(( c_skip + 1 )) ;;
      3)  RESULT[$n]="NOT SUPPORTED on this OS";  c_unsup=$(( c_unsup + 1 )) ;;
      4)  RESULT[$n]="SKIPPED (prerequisite missing)"; c_pre=$(( c_pre + 1 )) ;;
      *)  RESULT[$n]="FAILED";                    c_fail=$(( c_fail + 1 )) ;;
    esac
    # A failure does NOT stop the remaining tools.
  done

  printf '\n%s\n Installation summary\n%s\n' "$LINE_EQ" "$LINE_EQ"
  for n in "${SELECTED[@]}"; do
    printf '%3d. %-16s %-32s %s\n' "$n" "${TOOL_NAME_OF[$n]}" "${RESULT[$n]}" "${VERSION[$n]:-}"
  done
  printf '%s\n' "$LINE_DASH"
  if (( c_fail + c_unsup + c_pre > 0 )); then
    printf ' Problems (details in the log file):\n'
    for n in "${SELECTED[@]}"; do
      case "${RESULT[$n]}" in
        FAILED|NOT*|"SKIPPED (prerequisite"*) printf '  #%d %s: %s\n' "$n" "${TOOL_NAME_OF[$n]}" "${REASON[$n]:-see the log file}" ;;
      esac
    done
    printf '%s\n' "$LINE_DASH"
  fi
  printf ' Installed: %d   Skipped: %d   Not supported: %d   Needs input: %d   Failed: %d\n' \
    "$c_inst" "$c_skip" "$c_unsup" "$c_pre" "$c_fail"
  printf ' Log file: %s\n' "$LOG_FILE"
  printf '%s\n' "$LINE_DASH"
  rm -f "$ERROR_SUMMARY_FILE"
  (( c_fail == 0 ))
}

do_check() {
  local n list=()
  if [[ -n "$CHECK_ARG" ]]; then
    parse_selection "$CHECK_ARG"
    report_selection_problems || exit 2
    list=("${SELECTED[@]}")
  else
    for (( n = 1; n <= TOOL_COUNT; n++ )); do list+=("$n"); done
  fi
  printf '%s\n Installed tools\n%s\n' "$LINE_EQ" "$LINE_EQ"
  for n in "${list[@]}"; do
    printf '%3d. %-16s %s\n' "$n" "${TOOL_NAME_OF[$n]}" "$(tool_status "$n")"
  done
}

# ---- argument parsing --------------------------------------------------------
while (( $# )); do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    -l|--list) MODE="list" ;;
    -c|--check)
      MODE="check"
      if [[ -n "${2:-}" && "$2" =~ ^[0-9,\ ]+$ ]]; then CHECK_ARG="$2"; shift; fi ;;
    -s|--select)
      if [[ -z "${2:-}" ]]; then log_error "--select needs a value, e.g. --select 7,8"; exit 2; fi
      SELECT_ARG="$2"; shift ;;
    -y|--yes) ASSUME_YES=1 ;;
    -f|--force) FORCE=1 ;;
    -n|--dry-run) DRY_RUN=1 ;;
    *) log_error "Unknown option: $1 (try --help)"; exit 2 ;;
  esac
  shift
done
[[ "${FORCE_REINSTALL:-0}" == "1" ]] && FORCE=1

if [[ "$(uname -s)" != "Linux" ]]; then
  log_error "This project supports Linux only (detected: $(uname -s))."; exit 1
fi

case "$MODE" in
  list)  print_list; exit 0 ;;
  check) do_check; exit 0 ;;
esac

if [[ -n "$SELECT_ARG" ]]; then
  parse_selection "$SELECT_ARG"
  report_selection_problems || exit 2
else
  print_menu
  ask_selection
fi

show_confirmation
if ! confirm; then
  log_info "Cancelled. Nothing was installed."
  exit 0
fi
run_selected
