#!/usr/bin/env bash
# =============================================================================
# 45 - RabbitMQ
#
#   Ubuntu / Debian : the "rabbitmq-server" package of your distribution (which
#                     pulls in Erlang). Newer versions are available from the
#                     RabbitMQ team's own repositories - see rabbitmq.com.
#   RHEL / Rocky / Alma / Amazon Linux : the RabbitMQ team's official yum
#                     repositories (Erlang + RabbitMQ; GPG-signed). Amazon Linux
#                     has no official RabbitMQ repository: the el/9 packages are
#                     used on AL2023 as BEST EFFORT (untested); AL2 is not supported.
# Enables and starts the "rabbitmq-server" service (listens on port 5672; the
# built-in "guest" user can only connect from localhost).
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=45
TOOL_NAME="RabbitMQ"
TOOL_HELP="  RABBITMQ_VERSION=4.0.5   install this version (RHEL-family repos only; prefix match)
"

tool_version() {
  pkg_installed rabbitmq-server || return 1
  printf 'RabbitMQ %s' "$(pkg_version rabbitmq-server)"
}

tool_prereq() {
  is_al2 && unsupported "RabbitMQ publishes no packages for Amazon Linux 2. Use Amazon Linux 2023 (best effort), a RHEL-family distribution, or run it with Docker (option 7)."
  return 0
}

tool_install() {
  local el
  if is_debian_family; then
    warn_version_ignored RABBITMQ_VERSION "the Debian/Ubuntu package version is set by your distribution"
    pkg_install rabbitmq-server
  else
    if is_amzn; then
      log_warn "Amazon Linux 2023: using the RabbitMQ el/9 repositories (best effort, untested by this project)."
      el="9"
    else
      el="$OS_MAJOR"
      [[ "$el" == "8" || "$el" == "9" ]] || unsupported "RabbitMQ's repositories cover RHEL-family 8 and 9 (detected: $OS_VERSION_ID)."
    fi
    log_info "Adding the RabbitMQ team's Erlang and RabbitMQ yum repositories (modifies /etc/yum.repos.d)."
    rpm_import_key "https://github.com/rabbitmq/signing-keys/releases/download/3.0/cloudsmith.rabbitmq-erlang.E495BB49CC4BBE5B.key"
    rpm_import_key "https://github.com/rabbitmq/signing-keys/releases/download/3.0/cloudsmith.rabbitmq-server.9F4587F226208342.key"
    rpm_import_key "https://github.com/rabbitmq/signing-keys/releases/download/3.0/rabbitmq-release-signing-key.asc"
    yum_add_repo_stdin rabbitmq <<EOF
[modern-erlang]
name=modern-erlang-el${el}
baseurl=https://yum1.rabbitmq.com/erlang/el/${el}/\$basearch
        https://yum2.rabbitmq.com/erlang/el/${el}/\$basearch
repo_gpgcheck=1
enabled=1
gpgkey=https://github.com/rabbitmq/signing-keys/releases/download/3.0/cloudsmith.rabbitmq-erlang.E495BB49CC4BBE5B.key
gpgcheck=1
sslverify=1
sslcacert=/etc/pki/tls/certs/ca-bundle.crt
metadata_expire=300
pkg_gpgcheck=1
autorefresh=1
type=rpm-md

[modern-erlang-noarch]
name=modern-erlang-noarch-el${el}
baseurl=https://yum1.rabbitmq.com/erlang/el/${el}/noarch
        https://yum2.rabbitmq.com/erlang/el/${el}/noarch
repo_gpgcheck=1
enabled=1
gpgkey=https://github.com/rabbitmq/signing-keys/releases/download/3.0/cloudsmith.rabbitmq-erlang.E495BB49CC4BBE5B.key
       https://github.com/rabbitmq/signing-keys/releases/download/3.0/rabbitmq-release-signing-key.asc
gpgcheck=1
sslverify=1
sslcacert=/etc/pki/tls/certs/ca-bundle.crt
metadata_expire=300
pkg_gpgcheck=1
autorefresh=1
type=rpm-md

[rabbitmq-server]
name=rabbitmq-el${el}
baseurl=https://yum2.rabbitmq.com/rabbitmq/el/${el}/\$basearch
        https://yum1.rabbitmq.com/rabbitmq/el/${el}/\$basearch
repo_gpgcheck=1
enabled=1
gpgkey=https://github.com/rabbitmq/signing-keys/releases/download/3.0/cloudsmith.rabbitmq-server.9F4587F226208342.key
       https://github.com/rabbitmq/signing-keys/releases/download/3.0/rabbitmq-release-signing-key.asc
gpgcheck=1
sslverify=1
sslcacert=/etc/pki/tls/certs/ca-bundle.crt
metadata_expire=300
pkg_gpgcheck=1
autorefresh=1
type=rpm-md

[rabbitmq-server-noarch]
name=rabbitmq-el${el}-noarch
baseurl=https://yum2.rabbitmq.com/rabbitmq/el/${el}/noarch
        https://yum1.rabbitmq.com/rabbitmq/el/${el}/noarch
repo_gpgcheck=1
enabled=1
gpgkey=https://github.com/rabbitmq/signing-keys/releases/download/3.0/cloudsmith.rabbitmq-server.9F4587F226208342.key
       https://github.com/rabbitmq/signing-keys/releases/download/3.0/rabbitmq-release-signing-key.asc
gpgcheck=1
sslverify=1
sslcacert=/etc/pki/tls/certs/ca-bundle.crt
metadata_expire=300
pkg_gpgcheck=1
autorefresh=1
type=rpm-md
EOF
    pkg_install erlang
    pkg_install_pinned rabbitmq-server "${RABBITMQ_VERSION:-}"
  fi
  svc_enable_start rabbitmq-server
}

tool_notes() {
  log_info "Status: sudo rabbitmqctl status   |   Optional web UI: sudo rabbitmq-plugins enable rabbitmq_management (port 15672)"
  log_info "The default 'guest' user works from localhost only; create your own user for remote access:  sudo rabbitmqctl add_user <name> <password>"
}

tool_main "$@"
