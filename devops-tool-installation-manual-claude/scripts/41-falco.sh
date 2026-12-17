#!/usr/bin/env bash
# =============================================================================
# 41 - Falco
#
# Installs Falco (runtime security) on the HOST from the OFFICIAL Falco
# repository (download.falco.org / falco.org; signed packages) using the
# "modern eBPF" driver, which needs no kernel headers. Requirements checked
# first: Linux kernel 5.8+ with BTF (/sys/kernel/btf/vmlinux). Older kernels
# (e.g. Ubuntu 20.04, Amazon Linux 2) are reported as unsupported.
# The service is NOT started automatically.
#
# System changes (explained): adds the Falco apt/yum repository + key, installs
# the "falco" package. On RHEL-family systems the package may depend on "dkms",
# which lives in EPEL; if installation fails for that reason, enable EPEL first.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=41
TOOL_NAME="Falco"
TOOL_HELP="  FALCO_VERSION=0.39.2   install this version (prefix match)
"

tool_version() {
  command -v falco >/dev/null 2>&1 || return 1
  falco --version 2>/dev/null | first_line
}

tool_prereq() {
  local k major minor
  k="$(uname -r)"
  major="${k%%.*}"; minor="${k#*.}"; minor="${minor%%.*}"
  if (( major < 5 || (major == 5 && minor < 8) )) || [[ ! -e /sys/kernel/btf/vmlinux ]]; then
    unsupported "Falco's modern eBPF driver needs kernel 5.8+ with BTF (/sys/kernel/btf/vmlinux). This system has kernel $k."
  fi
}

tool_install() {
  log_info "Adding the official Falco repository (modifies /etc/apt or /etc/yum.repos.d)."
  if is_debian_family; then
    apt_add_repo falcosecurity "https://falco.org/repo/falcosecurity-packages.asc" "https://download.falco.org/packages/deb stable main"
    if [[ -n "${FALCO_VERSION:-}" ]]; then pkg_update; fi
    run as_root env DEBIAN_FRONTEND=noninteractive FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf \
      apt-get install -y "falco${FALCO_VERSION:+=${FALCO_VERSION}*}"
  else
    rpm_import_key "https://falco.org/repo/falcosecurity-packages.asc"
    yum_add_repo_url falcosecurity "https://falco.org/repo/falcosecurity-rpm.repo"
    run as_root env FALCO_DRIVER_CHOICE=modern_ebpf "$PKG_MGR" install -y "falco${FALCO_VERSION:+-${FALCO_VERSION}}" \
      || { log_warn "If the error above mentions 'dkms', enable the EPEL repository and run this again."; return 1; }
  fi
}

tool_notes() {
  log_info "Falco is installed but NOT started. Start it with the modern eBPF unit:  sudo systemctl enable --now falco-modern-bpf"
  log_info "Rules: /etc/falco/   Events: sudo journalctl -u falco-modern-bpf -f"
}

tool_main "$@"
