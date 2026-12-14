#!/usr/bin/env bash
# =============================================================================
# lib/os-detection.sh - Detect the Linux distribution, package manager and CPU.
#
# SOURCED by lib/common.sh. After calling detect_os these variables are set:
#
#   OS_ID          ubuntu | debian | amzn | rhel | rocky | almalinux | other
#   OS_VERSION_ID  e.g. 22.04, 12, 2023, 9.4
#   OS_MAJOR       major version number (22, 12, 2023, 9)
#   OS_CODENAME    e.g. jammy, bookworm (Debian/Ubuntu only)
#   OS_NAME        human readable name (PRETTY_NAME)
#   OS_FAMILY      debian | rhel | unknown
#   PKG_MGR        apt | dnf | yum
#   ARCH           x86_64 | aarch64
#   ARCH_GO        amd64  | arm64     (name used by most Go-based vendors)
#   ARCH_X64       x64    | arm64     (name used by e.g. the GitHub runner)
#   OS_SUPPORTED   1 if this OS/version is on the supported list, else 0
# =============================================================================

[[ -n "${_OSDET_LOADED:-}" ]] && return 0
_OSDET_LOADED=1

SUPPORTED_OS_TEXT="Ubuntu 20.04+, Debian 11+, Amazon Linux 2023, Amazon Linux 2, RHEL 8+, Rocky Linux 8+, AlmaLinux 8+ (x86_64 or aarch64)"

# _osrel VAR - read one variable from /etc/os-release without polluting our
# own namespace (the file is sourced inside a subshell).
_osrel() { ( . /etc/os-release 2>/dev/null; printf '%s' "${!1:-}" ); }

detect_os() {
  [[ -n "${OS_DETECTED:-}" ]] && return 0

  OS_KERNEL="$(uname -s)"
  OS_ID="unknown"; OS_VERSION_ID=""; OS_NAME="unknown"; OS_CODENAME=""; OS_ID_LIKE=""
  if [[ -r /etc/os-release ]]; then
    OS_ID="$(_osrel ID)";                 OS_VERSION_ID="$(_osrel VERSION_ID)"
    OS_NAME="$(_osrel PRETTY_NAME)";      OS_CODENAME="$(_osrel VERSION_CODENAME)"
    OS_ID_LIKE="$(_osrel ID_LIKE)"
  fi
  OS_ID="${OS_ID,,}"
  OS_MAJOR="${OS_VERSION_ID%%.*}"

  # CPU architecture -> the different spellings vendors use
  case "$(uname -m)" in
    x86_64|amd64)  ARCH="x86_64";  ARCH_GO="amd64"; ARCH_X64="x64"   ;;
    aarch64|arm64) ARCH="aarch64"; ARCH_GO="arm64"; ARCH_X64="arm64" ;;
    *)             ARCH="$(uname -m)"; ARCH_GO=""; ARCH_X64=""        ;;
  esac

  OS_FAMILY="unknown"; PKG_MGR=""; OS_SUPPORTED=0; OS_UNSUPPORTED_REASON=""
  local major_num=0
  [[ "$OS_MAJOR" =~ ^[0-9]+$ ]] && major_num="$OS_MAJOR"

  case "$OS_ID" in
    ubuntu)
      OS_FAMILY="debian"; PKG_MGR="apt"
      if (( major_num >= 20 )); then OS_SUPPORTED=1; else OS_UNSUPPORTED_REASON="Ubuntu $OS_VERSION_ID is older than 20.04"; fi ;;
    debian)
      OS_FAMILY="debian"; PKG_MGR="apt"
      if (( major_num >= 11 )); then OS_SUPPORTED=1; else OS_UNSUPPORTED_REASON="Debian $OS_VERSION_ID is older than 11"; fi ;;
    amzn)
      OS_FAMILY="rhel"
      if [[ "$OS_MAJOR" == "2" || "$OS_MAJOR" == "2023" ]]; then OS_SUPPORTED=1; else OS_UNSUPPORTED_REASON="Amazon Linux $OS_VERSION_ID is not supported (use AL2 or AL2023)"; fi ;;
    rhel|rocky|almalinux)
      OS_FAMILY="rhel"
      if (( major_num >= 8 )); then OS_SUPPORTED=1; else OS_UNSUPPORTED_REASON="$OS_NAME is older than version 8"; fi ;;
    *)
      OS_UNSUPPORTED_REASON="Distribution '$OS_ID' is not on the supported list" ;;
  esac

  if [[ "$OS_FAMILY" == "rhel" ]]; then
    if command -v dnf >/dev/null 2>&1; then PKG_MGR="dnf"; elif command -v yum >/dev/null 2>&1; then PKG_MGR="yum"; fi
  fi
  # Last resort, only for an unsupported distribution that the user forces with
  # ALLOW_UNSUPPORTED_OS=1: guess the package manager from what is installed.
  if [[ -z "$PKG_MGR" && "$OS_SUPPORTED" != "1" ]]; then
    if   command -v apt-get >/dev/null 2>&1; then PKG_MGR="apt"; OS_FAMILY="debian"
    elif command -v dnf     >/dev/null 2>&1; then PKG_MGR="dnf"; OS_FAMILY="rhel"
    elif command -v yum     >/dev/null 2>&1; then PKG_MGR="yum"; OS_FAMILY="rhel"
    fi
  fi
  OS_DETECTED=1
}

is_debian_family() { [[ "$OS_FAMILY" == "debian" ]]; }
is_rhel_family()   { [[ "$OS_FAMILY" == "rhel" ]]; }
is_amzn()          { [[ "$OS_ID" == "amzn" ]]; }
is_al2()           { [[ "$OS_ID" == "amzn" && "$OS_MAJOR" == "2" ]]; }
is_al2023()        { [[ "$OS_ID" == "amzn" && "$OS_MAJOR" == "2023" ]]; }

# require_supported_os - stop with a clear message if the OS or CPU is not
# supported. Set ALLOW_UNSUPPORTED_OS=1 to try anyway (at your own risk).
require_supported_os() {
  detect_os
  if [[ "$OS_KERNEL" != "Linux" ]]; then
    unsupported "This project only supports Linux (detected: $OS_KERNEL)."
  fi
  if (( OS_SUPPORTED != 1 )); then
    if [[ "${ALLOW_UNSUPPORTED_OS:-0}" == "1" ]]; then
      log_warn "$OS_UNSUPPORTED_REASON - continuing because ALLOW_UNSUPPORTED_OS=1 (untested, at your own risk)."
    else
      unsupported "$OS_UNSUPPORTED_REASON. Supported: $SUPPORTED_OS_TEXT. (Set ALLOW_UNSUPPORTED_OS=1 to try anyway.)"
    fi
  fi
  if [[ -z "$ARCH_GO" ]]; then
    unsupported "CPU architecture '$ARCH' is not supported (only x86_64 and aarch64/arm64)."
  fi
  if [[ -z "$PKG_MGR" ]]; then
    unsupported "No supported package manager (apt, dnf or yum) was found."
  fi
}
