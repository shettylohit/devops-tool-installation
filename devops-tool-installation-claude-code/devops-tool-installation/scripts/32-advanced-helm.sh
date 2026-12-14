#!/usr/bin/env bash
# =============================================================================
# 32 - Advanced Helm
#
# Builds on Helm (option 11, installed first if missing) with the tools used for
# real-world chart workflows:
#   * Helmfile     - declarative multi-release Helm deployments (checksum verified)
#   * kubeconform  - validate rendered manifests against Kubernetes schemas
#   * helm-diff    - plugin that previews what "helm upgrade" will change
#                    (installed for your user with "helm plugin install")
# Needs sudo: yes (for /usr/local/bin). The plugin is installed as your user.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=32
TOOL_NAME="Advanced Helm"
TOOL_HELP="  HELMFILE_VERSION=1.0.0      Helmfile version (default: latest)
  KUBECONFORM_VERSION=0.6.7   kubeconform version (default: latest)
  HELM_DIFF_VERSION=3.9.11    helm-diff plugin version (default: latest)
"

tool_version() {
  local d
  command -v helm >/dev/null 2>&1 && command -v helmfile >/dev/null 2>&1 && command -v kubeconform >/dev/null 2>&1 || return 1
  d="$(helm plugin list 2>/dev/null | awk '$1=="diff"{print $2}' | first_line)"
  printf 'helm %s; helmfile %s; kubeconform %s; helm-diff %s' \
    "$(helm version --short 2>/dev/null | first_line)" \
    "$(helmfile --version 2>/dev/null | first_line | awk '{print $NF}')" \
    "$(kubeconform -v 2>/dev/null | first_line)" "${d:-not installed}"
}

tool_install() {
  local tag ver base asset

  require_tool 11   # Helm

  if ! command -v helmfile >/dev/null 2>&1; then
    tag="$(resolve_release_tag "${HELMFILE_VERSION:-}" helmfile/helmfile v)" || die "Could not determine the latest Helmfile version."
    ver="${tag#v}"; asset="helmfile_${ver}_linux_${ARCH_GO}.tar.gz"
    base="https://github.com/helmfile/helmfile/releases/download/${tag}"
    download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/helmfile_${ver}_checksums.txt" required "$asset"
    mkdir -p "$TMP_DIR/helmfile" && tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR/helmfile" helmfile
    install_binary "$TMP_DIR/helmfile/helmfile" helmfile
  fi

  if ! command -v kubeconform >/dev/null 2>&1; then
    tag="$(resolve_release_tag "${KUBECONFORM_VERSION:-}" yannh/kubeconform v)" || die "Could not determine the latest kubeconform version."
    asset="kubeconform-linux-${ARCH_GO}.tar.gz"
    base="https://github.com/yannh/kubeconform/releases/download/${tag}"
    download_verify "$base/$asset" "$TMP_DIR/$asset" "$base/CHECKSUMS" required "$asset"
    mkdir -p "$TMP_DIR/kubeconform" && tar -xzf "$TMP_DIR/$asset" -C "$TMP_DIR/kubeconform" kubeconform
    install_binary "$TMP_DIR/kubeconform/kubeconform" kubeconform
  fi

  if [[ -z "$(run_as_target helm plugin list 2>/dev/null | awk '$1=="diff"{print $1}')" ]]; then
    local -a args=(https://github.com/databus23/helm-diff)
    [[ -n "${HELM_DIFF_VERSION:-}" ]] && args+=(--version "v${HELM_DIFF_VERSION#v}")
    log_info "Installing the helm-diff plugin for user $(target_user)."
    if ! run run_as_target helm plugin install "${args[@]}"; then
      log_warn "helm-diff could not be installed automatically (Helm 4 verifies plugin signatures and this plugin may not be signed)."
      log_warn "If you trust the plugin you can install it yourself:  helm plugin install https://github.com/databus23/helm-diff --verify=false"
    fi
  fi
}

tool_notes() {
  log_info "Examples:  helm diff upgrade <release> <chart>   |   helmfile apply   |   helm template . | kubeconform -strict -summary"
}

tool_main "$@"
