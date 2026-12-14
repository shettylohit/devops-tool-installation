#!/usr/bin/env bash
# =============================================================================
# 03 - Python
#
# Installs Python 3, pip and venv from your distribution's repositories.
# Optional: PYTHON_VERSION=3.11 installs that specific minor version, but only
# if your distribution packages it (python3.11 etc.). Distributions differ:
#   Ubuntu 22.04 -> 3.10, Ubuntu 24.04 -> 3.12, Debian 12 -> 3.11,
#   Amazon Linux 2023 -> 3.9 (3.11/3.12 available), Amazon Linux 2 -> 3.7,
#   RHEL/Rocky/Alma 8 -> 3.6 (3.9/3.11 available), 9 -> 3.9 (3.11/3.12 available).
#
# Needs sudo: yes (package installation).
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=3
TOOL_NAME="Python"
TOOL_HELP="  PYTHON_VERSION=3.11   install this minor version if your distribution packages it
"

py_cmd() { if [[ -n "${PYTHON_VERSION:-}" ]]; then printf 'python%s' "${PYTHON_VERSION#python}"; else printf 'python3'; fi; }

tool_version() {
  local py; py="$(py_cmd)"
  command -v "$py" >/dev/null 2>&1 || return 1
  if [[ -z "${PYTHON_VERSION:-}" ]]; then
    "$py" -m pip --version >/dev/null 2>&1 || return 1
  fi
  "$py" --version 2>&1 | first_line
}

tool_install() {
  local v="${PYTHON_VERSION:-}"
  if [[ -z "$v" ]]; then
    if is_debian_family; then pkg_install python3 python3-pip python3-venv
    else pkg_install python3 python3-pip; fi
  else
    v="${v#python}"
    pkg_available "python${v}" || unsupported "python${v} is not available in the repositories of $OS_NAME. Choose the version your distribution provides, or leave PYTHON_VERSION unset."
    if is_debian_family; then pkg_install "python${v}" "python${v}-venv"
    else
      pkg_install "python${v}"
      pkg_install "python${v}-pip" || log_warn "python${v}-pip is not available; use '$(py_cmd) -m ensurepip' if you need pip."
    fi
  fi
}

tool_notes() {
  local py; py="$(py_cmd)"
  log_info "Create an isolated environment with:  $py -m venv .venv && source .venv/bin/activate"
  if is_al2 || { is_rhel_family && ! is_amzn && [[ "$OS_MAJOR" == "8" ]]; }; then
    log_warn "The default Python on this OS is old. Re-run with PYTHON_VERSION=3.11 (if packaged) for a newer one."
  fi
}

tool_main "$@"
