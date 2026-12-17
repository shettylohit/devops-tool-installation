#!/usr/bin/env bash
# =============================================================================
# 44 - Kafka
#
# Installs Apache Kafka from the Apache download servers (downloads.apache.org,
# falling back to archive.apache.org for older versions), verifying the
# published SHA-512. Files go to /opt/kafka_2.13-<version> with a /opt/kafka
# symlink, and /etc/profile.d/kafka.sh adds /opt/kafka/bin to your PATH.
# Java 17 is installed if missing. No service, data directory or cluster
# configuration is created: Kafka's scripts are installed, you decide how to run it.
# Needs sudo: yes.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=44
TOOL_NAME="Kafka"
TOOL_HELP="  KAFKA_VERSION=4.0.0   version to install (default: latest on downloads.apache.org)
"

tool_version() {
  local f v=""
  for f in /opt/kafka/libs/kafka-clients-[0-9]*.jar; do
    [[ -e "$f" ]] && { v="${f##*/kafka-clients-}"; v="${v%.jar}"; break; }
  done
  [[ -n "$v" ]] || return 1
  printf 'Apache Kafka %s' "$v"
}

tool_install() {
  local ver="${KAFKA_VERSION:-}" file base="" b sums h target
  if [[ -z "$ver" ]]; then
    ver="$(fetch_text https://downloads.apache.org/kafka/ | grep -Eo 'href="[0-9]+\.[0-9]+\.[0-9]+/"' | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | sort -V | tail -n 1 || true)"
    [[ -n "$ver" ]] || die "Could not determine the latest Kafka version. Set KAFKA_VERSION=x.y.z."
  fi
  file="kafka_2.13-${ver}.tgz"
  log_info "Installing Apache Kafka ${ver}"

  ensure_java 17

  for b in "https://downloads.apache.org/kafka/${ver}" "https://archive.apache.org/dist/kafka/${ver}"; do
    if fetch "$b/${file}.sha512" "$TMP_DIR/${file}.sha512" 2>/dev/null; then base="$b"; break; fi
  done
  [[ -n "$base" ]] || die "Kafka ${ver} (${file}) was not found on downloads.apache.org or archive.apache.org."
  sums="$TMP_DIR/${file}.sha512"
  h="$(extract_hash_sha512 "$sums")" || die "Could not read the SHA-512 file published for ${file}."

  log_info "Downloading $base/$file"
  fetch "$base/$file" "$TMP_DIR/$file" || die "Download failed: $base/$file"
  verify_sha512 "$TMP_DIR/$file" "$h"

  target="/opt/kafka_2.13-${ver}"
  as_root rm -rf "$target"
  as_root tar -xzf "$TMP_DIR/$file" -C /opt
  as_root ln -sfn "$target" /opt/kafka
  printf '%s\n' 'export PATH="$PATH:/opt/kafka/bin"' > "$TMP_DIR/kafka.sh"
  install_config_if_absent "$TMP_DIR/kafka.sh" /etc/profile.d/kafka.sh 0644
}

tool_notes() {
  log_info "Kafka is in /opt/kafka (open a new shell for PATH). It is NOT running. Follow the KRaft quickstart for your version:"
  log_info "  https://kafka.apache.org/quickstart   (generate a cluster ID, format storage, start with kafka-server-start.sh)"
  log_info "Default Kafka listeners have no authentication or encryption - keep ports 9092/9093 private."
}

tool_main "$@"
