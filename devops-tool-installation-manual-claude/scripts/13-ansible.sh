#!/usr/bin/env bash
# =============================================================================
# 13 - Ansible
#
# Installs Ansible from PyPI (the official distribution channel) into its own
# virtual environment, /opt/ansible, so it cannot interfere with system Python.
# All ansible* commands are linked into /usr/local/bin.
#
# Needs Python 3.10+. If the default Python is older, a newer python3.x package
# is installed from your distribution where available (Amazon Linux 2023, RHEL
# family). Ubuntu 20.04, Debian 11 and Amazon Linux 2 do not offer one, so the
# script stops with a clear message there.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=13
TOOL_NAME="Ansible"
TOOL_HELP="  ANSIBLE_VERSION=10.5.0         version of the PyPI package (default: latest compatible)
  ANSIBLE_PACKAGE=ansible-core   install the smaller core package instead of the full 'ansible'
"
VENV="/opt/ansible"

tool_version() {
  command -v ansible >/dev/null 2>&1 || return 1
  ansible --version 2>/dev/null | first_line
}

tool_install() {
  local pkg="${ANSIBLE_PACKAGE:-ansible}" spec f
  spec="$pkg"
  [[ -n "${ANSIBLE_VERSION:-}" ]] && spec="${pkg}==${ANSIBLE_VERSION}"
  install_python_cli "$VENV" "$spec" 10
  for f in "$VENV"/bin/ansible*; do
    as_root ln -sfn "$f" "/usr/local/bin/$(basename "$f")"
  done
}

tool_notes() {
  log_info "Ansible lives in $VENV. Test it with:  ansible localhost -m ping"
  log_info "Install extra Python libraries for modules with:  sudo $VENV/bin/pip install boto3"
}

tool_main "$@"
