#!/usr/bin/env bash
# =============================================================================
# 09 - Kubernetes
#
# Installs the Kubernetes node tooling kubeadm, kubelet and kubectl from the
# official community repository pkgs.k8s.io (the minor version is part of the
# repository URL). It does NOT create a cluster, install a container runtime,
# disable swap or change SELinux/firewall settings - see the notes printed at
# the end and the kubeadm documentation.
#
# System changes (explained): adds a Kubernetes apt/yum repository + key,
# installs the three packages, marks them "held"/excluded so routine updates
# do not move your cluster to a new minor version, and enables (not starts)
# the kubelet service.
# Needs sudo: yes.  Amazon Linux 2 is best effort only.
# =============================================================================
set -Eeuo pipefail
# shellcheck source=../lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

TOOL_NUM=9
TOOL_NAME="Kubernetes"
TOOL_HELP="  KUBERNETES_VERSION=1.31     minor version (repo) - or 1.31.2 to pin the exact patch
"

tool_version() {
  command -v kubeadm >/dev/null 2>&1 && command -v kubelet >/dev/null 2>&1 && command -v kubectl >/dev/null 2>&1 || return 1
  printf 'kubeadm %s, kubelet and kubectl installed' "$(kubeadm version -o short 2>/dev/null | first_line)"
}

tool_install() {
  local want="${KUBERNETES_VERSION:-}" full a b minor
  if [[ -z "$want" ]]; then
    want="$(fetch_text https://dl.k8s.io/release/stable.txt)" || die "Could not read the latest Kubernetes version from dl.k8s.io."
  fi
  full="${want#v}"
  IFS=. read -r a b _ <<< "$full"
  minor="${a}.${b}"
  log_info "Kubernetes minor version: v${minor}"

  if is_debian_family; then
    log_info "Adding the Kubernetes apt repository for v${minor} (modifies /etc/apt)."
    apt_add_repo kubernetes "https://pkgs.k8s.io/core:/stable:/v${minor}/deb/Release.key" \
      "https://pkgs.k8s.io/core:/stable:/v${minor}/deb/ /"
    if [[ "$full" == *.*.* ]]; then
      pkg_install "kubelet=${full}-*" "kubeadm=${full}-*" "kubectl=${full}-*"
    else
      pkg_install kubelet kubeadm kubectl
    fi
    run as_root apt-mark hold kubelet kubeadm kubectl
  else
    log_info "Adding the Kubernetes yum repository for v${minor} (modifies /etc/yum.repos.d)."
    yum_add_repo_stdin kubernetes <<EOF
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/v${minor}/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/v${minor}/rpm/repodata/repomd.xml.key
exclude=kubelet kubeadm kubectl cri-tools kubernetes-cni
EOF
    if [[ "$full" == *.*.* ]]; then
      pkg_install --disableexcludes=kubernetes "kubelet-${full}" "kubeadm-${full}" "kubectl-${full}"
    else
      pkg_install --disableexcludes=kubernetes kubelet kubeadm kubectl
    fi
  fi
  svc_enable_only kubelet
}

tool_notes() {
  log_info "Installed only the tools - NO cluster exists yet. Before 'kubeadm init' you still need to:"
  log_info "  - install a container runtime (e.g. containerd), - disable swap, - load br_netfilter/overlay and set the sysctls,"
  log_info "  - on RHEL-family: review SELinux and firewalld. Guide: https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/"
  log_info "The kubelet will restart in a loop until 'kubeadm init' or 'kubeadm join' has run - that is expected."
}

tool_main "$@"
