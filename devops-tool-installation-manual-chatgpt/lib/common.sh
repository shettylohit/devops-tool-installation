#!/usr/bin/env bash
# Shared runtime for devops-tool-installation.
set -Eeuo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="${DEVOPS_LOG_DIR:-$REPO_ROOT/logs}"
mkdir -p "$LOG_DIR"
LOG_FILE="${DEVOPS_LOG_FILE:-$LOG_DIR/install-$(date +%Y%m%d-%H%M%S).log}"

RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[0;33m'; BLUE=$'\033[0;34m'; RESET=$'\033[0m'
log_info(){ printf '%s[INFO]%s %s\n' "$BLUE" "$RESET" "$*"; }
log_ok(){ printf '%s[ OK ]%s %s\n' "$GREEN" "$RESET" "$*"; }
log_warn(){ printf '%s[WARN]%s %s\n' "$YELLOW" "$RESET" "$*"; }
log_error(){ printf '%s[FAIL]%s %s\n' "$RED" "$RESET" "$*" >&2; }
die(){ log_error "$*"; return 1; }
run(){ if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then printf '[DRY-RUN]'; printf ' %q' "$@"; printf '\n'; else "$@"; fi; }
have(){ command -v "$1" >/dev/null 2>&1; }
require_cmd(){ have "$1" || die "Required command '$1' is missing."; }
detect_os(){
  [[ -r /etc/os-release ]] || die "Cannot identify Linux distribution (/etc/os-release missing)."
  # shellcheck disable=SC1091
  . /etc/os-release
  OS_ID="${ID:-unknown}"; OS_VERSION="${VERSION_ID:-unknown}"; OS_LIKE="${ID_LIKE:-}"
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64|amd64) ARCH=amd64 ;;
    aarch64|arm64) ARCH=arm64 ;;
    *) die "Unsupported CPU architecture '$ARCH'. This repository supports AMD64 and ARM64 only." ;;
  esac
  if command -v apt-get >/dev/null 2>&1; then PKG=apt
  elif command -v dnf >/dev/null 2>&1; then PKG=dnf
  elif command -v yum >/dev/null 2>&1; then PKG=yum
  else PKG=none; fi
  log_info "Detected OS=$OS_ID $OS_VERSION architecture=$ARCH package-manager=$PKG"
}
need_root(){
  if [[ "${EUID:-$(id -u)}" -ne 0 ]] && [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
    have sudo || die "This installation needs root privileges; install sudo or run as root."
    SUDO=sudo
  else SUDO=""
  fi
}
pkg_install(){
  local pkgs=("$@")
  ((${#pkgs[@]})) || return 0
  case "$PKG" in
    apt)
      if [[ "${DEVOPS_APT_UPDATED:-0}" != 1 ]]; then run $SUDO apt-get update; export DEVOPS_APT_UPDATED=1; fi
      run $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y "${pkgs[@]}"
      ;;
    dnf) run $SUDO dnf install -y "${pkgs[@]}" ;;
    yum) run $SUDO yum install -y "${pkgs[@]}" ;;
    *) die "No supported apt/dnf/yum package manager found." ;;
  esac
}
ensure_curl(){ have curl || pkg_install curl; }
ensure_wget(){ have wget || pkg_install wget; }
ensure_unzip(){ have unzip || pkg_install unzip; }
download_to(){
  local url="$1" dest="$2"
  ensure_curl
  if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would download $url -> $dest"; return 0; fi
  curl --fail --location --retry 3 --proto '=https' --tlsv1.2 "$url" -o "$dest"
}
install_github_release(){
  # Downloads a release asset from the official GitHub repository. Set asset name explicitly.
  local repo="$1" asset="$2" dest="$3" version="${4:-latest}"
  ensure_curl; pkg_install ca-certificates
  local api url tag
  if [[ "$version" == latest ]]; then
    api="https://api.github.com/repos/$repo/releases/latest"
    if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest $repo asset $asset"; return 0; fi
    tag="$(curl -fsSL "$api" | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
  else tag="$version"; fi
  url="https://github.com/$repo/releases/download/$tag/$asset"
  local tmp; tmp="$(mktemp)"
  download_to "$url" "$tmp"
  if [[ "$asset" == *.tar.gz || "$asset" == *.tgz ]]; then
    local td; td="$(mktemp -d)"; tar -xzf "$tmp" -C "$td"
    local bin; bin="$(find "$td" -type f -name "$(basename "$dest")" -print -quit)"
    [[ -n "$bin" ]] || { rm -rf "$tmp" "$td"; die "Could not find $(basename "$dest") in $asset"; }
    run $SUDO install -m 0755 "$bin" "$dest"; rm -rf "$td"
  elif [[ "$asset" == *.zip ]]; then
    ensure_unzip; local td; td="$(mktemp -d)"; unzip -q "$tmp" -d "$td"
    local bin; bin="$(find "$td" -type f -name "$(basename "$dest")" -print -quit)"
    [[ -n "$bin" ]] || { rm -rf "$tmp" "$td"; die "Could not find binary in $asset"; }
    run $SUDO install -m 0755 "$bin" "$dest"; rm -rf "$td"
  else run $SUDO install -m 0755 "$tmp" "$dest"; fi
  rm -f "$tmp"
}
install_go_binary(){
  local repo="$1" pattern="$2" dest="$3" version="${4:-latest}"
  ensure_curl
  if [[ "$version" == latest ]]; then
    [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]] && { log_info "Would resolve $repo release"; return 0; }
    version="$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
  fi
  local asset="${pattern//\{arch\}/$ARCH}"
  install_github_release "$repo" "$asset" "$dest" "$version"
}
command_version(){
  local cmd="$1"
  case "$cmd" in
    kubectl) kubectl version --client 2>&1 | head -n1 ;;
    helm) helm version --short 2>&1 | head -n1 ;;
    eksctl) eksctl version 2>&1 | head -n1 ;;
    argocd) argocd version --client 2>&1 | head -n1 ;;
    go) go version 2>&1 | head -n1 ;;
    nginx) nginx -v 2>&1 | head -n1 ;;
    grafana-server) grafana-server -v 2>&1 | head -n1 ;;
    istioctl) istioctl version --remote=false 2>&1 | head -n1 ;;
    velero) velero version --client-only 2>&1 | head -n1 ;;
    kyverno) kyverno version 2>&1 | head -n1 ;;
    kcat|kafkacat) "$cmd" -V 2>&1 | head -n1 ;;
    opentelemetry-bootstrap) "$HOME/.local/share/devops-tool-installation/venvs/opentelemetry/bin/pip" show opentelemetry-distro 2>/dev/null | sed -n 's/^Version: /OpenTelemetry distro /p' | head -n1 ;;
    cilium) cilium version --client 2>&1 | head -n1 ;;
    linkerd) linkerd version --client 2>&1 | head -n1 ;;
    opa) opa version 2>&1 | head -n1 ;;
    *) "$cmd" --version 2>&1 | head -n1 ;;
  esac
}
verify_command(){
  local cmd="$1" label="${2:-$1}" output
  if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]] && ! have "$cmd"; then log_info "Dry run: would verify $label after installation."; return 0; fi
  if ! have "$cmd"; then log_error "$label command '$cmd' not found in PATH."; return 1; fi
  if ! output="$(command_version "$cmd" 2>&1)"; then
    log_error "$label is present but its version check failed: ${output:-command exited unsuccessfully}"
    return 1
  fi
  if [[ -z "$output" || "$output" == *"unknown flag"* || "$output" == *"invalid option"* || "$output" == *"unrecognized option"* || "$output" == *"command not found"* ]]; then
    log_error "$label is present but its version check failed: ${output:-no version output}"
    return 1
  fi
  log_ok "$label installed; version: $output"
}
ensure_user_bin_path(){
  if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then mkdir -p "$HOME/.local/bin"; fi
  case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH";; esac
  local profile="$HOME/.profile"
  if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]] && ! grep -Fq 'export PATH="$HOME/.local/bin:$PATH"' "$profile" 2>/dev/null; then
    printf '%s\n' 'export PATH="$HOME/.local/bin:$PATH"' >> "$profile"
  fi
}
install_python_cli(){
  local package="$1" executable="$2" venv="$HOME/.local/share/devops-tool-installation/venvs/$1"
  pkg_install python3 python3-venv python3-pip
  ensure_user_bin_path
  if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would create isolated Python venv $venv and install $package"; return 0; fi
  python3 -m venv "$venv"
  "$venv/bin/pip" install --upgrade pip
  "$venv/bin/pip" install --upgrade "$package"
  [[ -x "$venv/bin/$executable" ]] || die "Expected executable $executable was not created by $package."
  ln -sfn "$venv/bin/$executable" "$HOME/.local/bin/$executable"
}

service_status(){
  local svc="$1"
  if have systemctl; then
    if systemctl is-active --quiet "$svc"; then log_ok "Service $svc: active"
    elif systemctl list-unit-files "$svc.service" 2>/dev/null | grep -q "$svc"; then
      log_warn "Service $svc: installed but not active"
    fi
  fi
}
enable_start_service(){
  local svc="$1"
  if have systemctl && [[ -d /run/systemd/system ]]; then
    run $SUDO systemctl enable --now "$svc"
    service_status "$svc"
  else log_warn "systemd is unavailable; start $svc manually if it provides a service."; fi
}
install_tool(){
  local id="$1"
  detect_os; need_root
  case "$id" in
    1) # Linux
      log_info "Linux is the host operating system; no OS reinstallation will be attempted."
      log_info "Kernel: $(uname -srmo)"
      log_info "Distribution: ${PRETTY_NAME:-$OS_ID $OS_VERSION}"
      log_ok "Linux environment detected."
      ;;
    2) # Bash
      log_info "Bash is normally supplied by the Linux distribution."
      if ! have bash; then pkg_install bash; fi
      verify_command bash "Bash"
      log_info "Current shell: ${SHELL:-unknown}; Bash path: $(command -v bash)"
      ;;
    3) # Python
      local ver="${PYTHON_VERSION:-3}"
      case "$PKG" in
        apt) pkg_install python"$ver" python3-pip python3-venv ;;
        dnf|yum) pkg_install python3 python3-pip ;;
        *) die "Python installation is unsupported on this host." ;;
      esac
      verify_command python3 Python
      log_info "Use 'python3 -m venv .venv' to create isolated environments."
      ;;
    4) # Git
      pkg_install git
      verify_command git Git
      ;;
    5) # Jenkins
      log_info "Jenkins CLI requires a running Jenkins controller; it is distributed by that controller."
      pkg_install openjdk-17-jre-headless || pkg_install java-17-openjdk-headless
      if [[ -n "${JENKINS_URL:-}" ]]; then
        local jenkins_url="${JENKINS_URL%/}"
        download_to "$jenkins_url/jnlpJars/jenkins-cli.jar" "$HOME/jenkins-cli.jar"
        log_ok "Jenkins CLI downloaded to $HOME/jenkins-cli.jar"
        log_info "Run: java -jar $HOME/jenkins-cli.jar -s '$jenkins_url' help"
      else
        log_warn "Java runtime installed. Set JENKINS_URL to your controller URL and rerun option 5 to download its matching CLI JAR."
      fi
      ;;
    6) # GitHub Actions
      pkg_install curl tar
      local ver="${GITHUB_RUNNER_VERSION:-latest}"
      if [[ "$ver" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest actions/runner release."
        else ver="$(curl -fsSL https://api.github.com/repos/actions/runner/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"].lstrip("v"))')"; fi
      fi
      local runner_arch="x64"; [[ "$ARCH" == arm64 ]] && runner_arch="arm64"
      local asset="actions-runner-linux-${runner_arch}-${ver}.tar.gz"
      local dir="${GITHUB_RUNNER_DIR:-$HOME/actions-runner}"
      if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would install GitHub Actions runner files into $dir"
      else
        mkdir -p "$dir"
        download_to "https://github.com/actions/runner/releases/download/v$ver/$asset" "/tmp/$asset"
        tar -xzf "/tmp/$asset" -C "$dir"; rm -f "/tmp/$asset"
        [[ -x "$dir/config.sh" ]] || die "GitHub Actions runner archive did not contain config.sh."
        if [[ -x "$dir/bin/installdependencies.sh" ]]; then run $SUDO "$dir/bin/installdependencies.sh"; fi
      fi
      log_warn "Runner files installed only. Register with your repository/organization using a short-lived runner token; no token is requested or logged."
      ;;
    7) # Docker
      case "$OS_ID" in ubuntu|debian|linuxmint|pop) ;;
        amzn|rhel|rocky|almalinux|centos|fedora) ;;
        *) die "Docker Engine repository setup is not automated for $OS_ID. See docs/supported-operating-systems.md.";;
      esac
      pkg_install ca-certificates curl
      if [[ "$PKG" == apt ]]; then
        run $SUDO install -m 0755 -d /etc/apt/keyrings
        if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then curl -fsSL "https://download.docker.com/linux/${OS_ID}/gpg" | $SUDO gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg; $SUDO chmod a+r /etc/apt/keyrings/docker.gpg; fi
        local codename="${VERSION_CODENAME:-$(. /etc/os-release; echo "$VERSION_CODENAME")}"
        printf '%s\n' "deb [arch=$([[ "$ARCH" == amd64 ]] && echo amd64 || echo arm64) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$OS_ID $codename stable" | { [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]] && cat >/dev/null || $SUDO tee /etc/apt/sources.list.d/docker.list >/dev/null; }
      else
        if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then $SUDO dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo 2>/dev/null || $SUDO yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo; fi
      fi
      pkg_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin || pkg_install docker docker
      if have systemctl; then enable_start_service docker; fi
      log_info "Add your login to the docker group only if you understand its root-equivalent privileges." 
      verify_command docker Docker
      ;;
    8) # Docker Compose
      if have docker && docker compose version >/dev/null 2>&1; then verify_command docker Docker; docker compose version; log_ok "Docker Compose plugin already available."
      else
        if [[ "$PKG" == apt ]]; then pkg_install docker-compose-plugin
        elif [[ "$PKG" == dnf || "$PKG" == yum ]]; then pkg_install docker-compose-plugin || pkg_install docker-compose
        else die "Install Docker Engine first; Compose package unavailable."; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Dry run: would print Docker Compose version."; else docker compose version 2>/dev/null || docker-compose --version; fi
      ;;
    9) # Kubernetes
      log_info "Kubernetes is a cluster platform, not a single host package."
      log_info "Installing kind (local Kubernetes cluster manager) as a practical CLI option."
      install_github_release kubernetes-sigs/kind "kind-linux-${ARCH}" /usr/local/bin/kind "${KIND_VERSION:-latest}"
      verify_command kind kind
      log_warn "A cluster is not created automatically. Run: kind create cluster (requires Docker)."
      ;;
    10) # kubectl
      pkg_install ca-certificates curl
      if [[ "$PKG" == apt ]]; then
        run $SUDO install -m 0755 -d /etc/apt/keyrings
        if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.34/deb/Release.key | $SUDO gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg; fi
        printf '%s\n' 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.34/deb/ /' | { [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]] && cat >/dev/null || $SUDO tee /etc/apt/sources.list.d/kubernetes.list >/dev/null; }
        pkg_install kubectl
      else
        install_github_release kubernetes/kubernetes "kubectl" /usr/local/bin/kubectl "${KUBECTL_VERSION:-latest}"
      fi
      verify_command kubectl kubectl
      ;;
    11) # Helm
      pkg_install curl
      local v="${HELM_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest Helm release."
        else v="$(curl -fsSL https://api.github.com/repos/helm/helm/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local tmp; tmp="$(mktemp -d)"; curl -fsSL "https://get.helm.sh/helm-${v}-linux-${ARCH}.tar.gz" | tar -xz -C "$tmp"
        run $SUDO install -m 0755 "$tmp/linux-${ARCH}/helm" /usr/local/bin/helm; rm -rf "$tmp"
      fi
      verify_command helm Helm
      ;;
    12) # Terraform
      pkg_install curl unzip
      local v="${TERRAFORM_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest Terraform version."
        else v="$(curl -fsSL https://checkpoint-api.hashicorp.com/v1/check/terraform | python3 -c 'import json,sys; print(json.load(sys.stdin)["current_version"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local tmp; tmp="$(mktemp -d)"; curl -fsSL "https://releases.hashicorp.com/terraform/${v}/terraform_${v}_linux_${ARCH}.zip" -o "$tmp/t.zip"; unzip -q "$tmp/t.zip" -d "$tmp"; run $SUDO install -m 0755 "$tmp/terraform" /usr/local/bin/terraform; rm -rf "$tmp"
      fi
      verify_command terraform Terraform
      ;;
    13) # Ansible
      pkg_install ansible
      verify_command ansible Ansible
      ;;
    14) # AWS
      log_info "AWS is a cloud platform; no cloud account or infrastructure is created."
      log_info "Installing AWS command-line tooling is handled by option 15 (AWS CLI)."
      log_warn "Select option 15 for AWS CLI, or option 16 for eksctl."
      log_ok "AWS platform prerequisites explained."
      ;;
    15) # AWS CLI
      pkg_install curl unzip
      local v="${AWS_CLI_VERSION:-latest}"
      local aws_arch="x86_64"; [[ "$ARCH" == arm64 ]] && aws_arch="aarch64"
      local asset="awscli-exe-linux-${aws_arch}.zip"
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local tmp; tmp="$(mktemp -d)"; curl -fsSL "https://awscli.amazonaws.com/$asset" -o "$tmp/awscliv2.zip"
        unzip -q "$tmp/awscliv2.zip" -d "$tmp"
        if have aws; then run $SUDO "$tmp/aws/install" --update; else run $SUDO "$tmp/aws/install"; fi
        rm -rf "$tmp"
      else log_info "Would install AWS CLI v2 from awscli.amazonaws.com ($v override is informational; AWS publishes the current v2 bundle)."; fi
      verify_command aws "AWS CLI"
      ;;
    16) # eksctl
      pkg_install curl
      local v="${EKSCTL_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest eksctl release."
        else v="$(curl -fsSL https://api.github.com/repos/eksctl-io/eksctl/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then download_to "https://github.com/eksctl-io/eksctl/releases/download/$v/eksctl_Linux_${ARCH}.tar.gz" /tmp/eksctl.tgz; tar -xzf /tmp/eksctl.tgz -C /tmp eksctl; run $SUDO install -m 0755 /tmp/eksctl /usr/local/bin/eksctl; rm -f /tmp/eksctl*; fi
      verify_command eksctl eksctl
      ;;
    17) # Nginx
      pkg_install nginx
      if have systemctl; then enable_start_service nginx; fi
      verify_command nginx Nginx
      ;;
    18) # Prometheus
      pkg_install curl
      local v="${PROMETHEUS_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest Prometheus release."
        else v="$(curl -fsSL https://api.github.com/repos/prometheus/prometheus/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local a="prometheus-${v#v}.linux-${ARCH}.tar.gz" td; td="$(mktemp -d)"
        curl -fsSL "https://github.com/prometheus/prometheus/releases/download/$v/$a" | tar -xz -C "$td"
        local d; d="$(find "$td" -maxdepth 1 -type d -name 'prometheus-*' | head -n1)"
        run $SUDO install -m 0755 "$d/prometheus" "$d/promtool" /usr/local/bin/
        rm -rf "$td"
      fi
      verify_command promtool "Prometheus promtool"
      log_warn "Prometheus server is not deployed by this CLI-focused option."
      ;;
    19) # Grafana
      pkg_install curl tar
      local v="${GRAFANA_VERSION:-latest}" build="${GRAFANA_BUILD:-}" grafana_arch="$ARCH"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest stable Grafana OSS version/build."
        else
          local grafana_meta; grafana_meta="$(curl -fsSL https://grafana.com/api/grafana/versions/stable)"
          v="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["version"])' <<< "$grafana_meta")"
          build="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["build"])' <<< "$grafana_meta")"
        fi
      fi
      if [[ "$grafana_arch" == amd64 ]]; then grafana_arch="amd64"; else grafana_arch="arm64"; fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        [[ -n "$build" ]] || die "For a pinned GRAFANA_VERSION, also provide its matching GRAFANA_BUILD build ID."
        local td; td="$(mktemp -d)"; local asset="grafana_${v}_${build}_linux_${grafana_arch}.tar.gz"
        curl -fsSL "https://dl.grafana.com/oss/release/$asset" -o "$td/grafana.tgz"
        tar -xzf "$td/grafana.tgz" -C "$td"
        local bin; bin="$(find "$td" -type f -name grafana-server -print -quit)"
        [[ -n "$bin" ]] || die "Grafana archive did not contain grafana-server."
        run $SUDO install -m 0755 "$bin" /usr/local/bin/grafana-server
        rm -rf "$td"
      fi
      verify_command grafana-server "Grafana server binary"
      log_warn "Grafana binary installed only; server configuration and service startup are intentionally not performed."
      ;;
    20) # Trivy
      pkg_install curl
      local v="${TRIVY_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest Trivy release."
        else v="$(curl -fsSL https://api.github.com/repos/aquasecurity/trivy/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then curl -fsSL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | $SUDO sh -s -- -b /usr/local/bin "$v"; fi
      verify_command trivy Trivy
      ;;
    21) # Argo CD
      pkg_install curl
      local v="${ARGOCD_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve Argo CD CLI."
        else v="$(curl -fsSL https://api.github.com/repos/argoproj/argo-cd/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then download_to "https://github.com/argoproj/argo-cd/releases/download/$v/argocd-linux-${ARCH}" /tmp/argocd; run $SUDO install -m 0755 /tmp/argocd /usr/local/bin/argocd; rm -f /tmp/argocd; fi
      verify_command argocd "Argo CD CLI"
      log_warn "Argo CD server installation requires a Kubernetes cluster."
      ;;
    22) # GitLab CI/CD
      pkg_install curl
      if [[ "$PKG" == apt ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then curl -fsSL https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh | $SUDO bash; fi
        pkg_install gitlab-runner
      elif [[ "$PKG" == dnf || "$PKG" == yum ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then curl -fsSL https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.rpm.sh | $SUDO bash; fi
        pkg_install gitlab-runner
      else die "GitLab Runner packages are not supported on this OS."; fi
      if have systemctl; then enable_start_service gitlab-runner; fi
      verify_command gitlab-runner "GitLab Runner"
      log_warn "Register the runner with your GitLab project/group using a protected registration workflow."
      ;;
    23) # SonarQube
      pkg_install curl unzip
      log_info "SonarScanner CLI (not the SonarQube server)."
      local sonar_arch="linux-x64"; [[ "$ARCH" == arm64 ]] && sonar_arch="linux-aarch64"
      local v="${SONAR_SCANNER_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve current SonarScanner CLI release."
        else v="$(curl -fsSL https://raw.githubusercontent.com/SonarSource/sonar-update-center-properties/master/scannercli.properties | sed -n 's/^8\.[0-9]*\.downloadUrl\.'"$sonar_arch"'=.*sonar-scanner-cli-\([0-9.]*\)-.*/\1/p' | head -n1)"; [[ -n "$v" ]] || die "Could not resolve SonarScanner version from the official update center."; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local td; td="$(mktemp -d)"
        curl -fsSL "https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-${v}-${sonar_arch}.zip" -o "$td/scanner.zip"
        unzip -q "$td/scanner.zip" -d "$td"
        local bin; bin="$(find "$td" -type f -path '*/bin/sonar-scanner' -print -quit)"
        [[ -n "$bin" ]] || die "SonarScanner archive did not contain bin/sonar-scanner."
        run $SUDO install -m 0755 "$bin" /usr/local/bin/sonar-scanner
        rm -rf "$td"
      fi
      verify_command sonar-scanner "Sonar Scanner"
      ;;
    24) # Nexus/JFrog
      log_info "Installing the JFrog CLI client; Nexus Repository Manager server is not installed."
      pkg_install curl
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then curl -fsSL https://install-cli.jfrog.io | $SUDO sh; fi
      verify_command jf "JFrog CLI"
      log_warn "Nexus Repository Manager server is not installed; use its REST API or a separately managed server."
      ;;
    25) # AWS ECR
      log_info "AWS ECR is an AWS-managed registry; install/verify AWS CLI and Docker client."
      if ! have aws; then
        log_warn "AWS CLI missing; invoking the AWS CLI installer."
        install_tool 15
      fi
      verify_command aws "AWS CLI for ECR"
      have docker && verify_command docker "Docker client" || log_warn "Docker client not found; install option 7 to build/push images."
      log_info "Authenticate with: aws ecr get-login-password --region REGION | docker login --username AWS --password-stdin ACCOUNT.dkr.ecr.REGION.amazonaws.com"
      ;;
    26) # CloudFormation
      log_info "CloudFormation is AWS-managed; installing cfn-lint and verifying AWS CLI."
      install_python_cli cfn-lint cfn-lint
      verify_command cfn-lint "CloudFormation cfn-lint"
      have aws && verify_command aws "AWS CLI" || log_warn "AWS CLI not installed; select option 15."
      ;;
    27) # OpenTelemetry
      pkg_install python3 python3-venv python3-pip
      ensure_user_bin_path
      local otel_venv="$HOME/.local/share/devops-tool-installation/venvs/opentelemetry"
      if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would install OpenTelemetry Python packages in $otel_venv"
      else python3 -m venv "$otel_venv"; "$otel_venv/bin/pip" install --upgrade pip opentelemetry-distro opentelemetry-exporter-otlp; ln -sfn "$otel_venv/bin/opentelemetry-bootstrap" "$HOME/.local/bin/opentelemetry-bootstrap"; fi
      verify_command opentelemetry-bootstrap "OpenTelemetry Python bootstrap"
      log_warn "Instrumentation/export requires application-specific SDKs and an OTLP collector endpoint."
      ;;
    28) # ELK Stack
      log_info "ELK is a multi-service stack; installing supported Elasticsearch client CLI (elasticdump is not a vendor CLI)."
      pkg_install curl
      if have docker; then log_ok "Docker available for a future local ELK lab."; else log_warn "Docker not installed; ELK server components are not deployed by this CLI-focused option."; fi
      log_warn "Use Elastic's official clients and managed/self-hosted cluster endpoint; no Elasticsearch/Kibana/Logstash services are started."
      ;;
    29) # Loki
      pkg_install curl unzip
      local v="${LOKI_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest Loki release."
        else v="$(curl -fsSL https://api.github.com/repos/grafana/loki/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local td; td="$(mktemp -d)"; curl -fsSL "https://github.com/grafana/loki/releases/download/$v/logcli-linux-${ARCH}.zip" -o "$td/logcli.zip"
        unzip -q "$td/logcli.zip" -d "$td"
        local b; b="$(find "$td" -type f -name logcli -print -quit)"; [[ -n "$b" ]] || die "Loki release archive did not contain logcli."
        run $SUDO install -m 0755 "$b" /usr/local/bin/logcli; rm -rf "$td"
      fi
      verify_command logcli "Loki logcli client"
      log_warn "Loki server is not installed; logcli connects to an existing Loki endpoint."
      ;;
    30) # Vault
      pkg_install curl
      local v="${VAULT_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve Vault version."
        else v="$(curl -fsSL https://checkpoint-api.hashicorp.com/v1/check/vault | python3 -c 'import json,sys; print(json.load(sys.stdin)["current_version"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local td; td="$(mktemp -d)"; curl -fsSL "https://releases.hashicorp.com/vault/${v}/vault_${v}_linux_${ARCH}.zip" -o "$td/v.zip"; unzip -q "$td/v.zip" -d "$td"; run $SUDO install -m 0755 "$td/vault" /usr/local/bin/vault; rm -rf "$td"
      fi
      verify_command vault Vault
      log_warn "Vault server is not initialized or unsealed. Do not run an unsecured dev server in production."
      ;;
    31) # Postman
      log_info "Postman desktop is not a CLI. Installing Newman, the official Postman CLI test runner."
      pkg_install nodejs npm
      ensure_user_bin_path
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then npm config set prefix "$HOME/.local"; npm install --global newman; fi
      verify_command newman Newman
      ;;
    32) # Advanced Helm
      log_info "Advanced Helm tooling: installing Helm Diff plugin prerequisites."
      if ! have helm; then install_tool 11; fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then helm plugin install https://github.com/databus23/helm-diff --verify=false 2>/dev/null || helm plugin update diff; fi
      verify_command helm Helm
      log_warn "Plugin installation contacts the official helm-diff repository; inspect plugin source before production use."
      ;;
    33) # Istio
      pkg_install curl tar
      local v="${ISTIO_VERSION:-latest}"; local istio_arch="x86_64"; [[ "$ARCH" == arm64 ]] && istio_arch="arm64"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest Istio release."
        else v="$(curl -fsSL https://api.github.com/repos/istio/istio/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"].lstrip("v"))')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local td; td="$(mktemp -d)"
        (cd "$td" && curl -fsSL https://istio.io/downloadIstio | ISTIO_VERSION="$v" TARGET_ARCH="$istio_arch" sh -)
        local bin; bin="$(find "$td" -type f -path '*/bin/istioctl' -print -quit)"
        [[ -n "$bin" ]] || { rm -rf "$td"; die "Istio archive did not contain bin/istioctl."; }
        run $SUDO install -m 0755 "$bin" /usr/local/bin/istioctl
        rm -rf "$td"
      fi
      verify_command istioctl istioctl
      log_warn "Istio control plane installation requires a Kubernetes cluster."
      ;;
    34) # Checkov
      install_python_cli checkov checkov
      verify_command checkov Checkov
      ;;
    35) # Velero
      pkg_install curl
      local v="${VELERO_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve Velero release."
        else v="$(curl -fsSL https://api.github.com/repos/vmware-tanzu/velero/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local a="velero-${v}-linux-${ARCH}.tar.gz"; local td; td="$(mktemp -d)"
        curl -fsSL "https://github.com/vmware-tanzu/velero/releases/download/$v/$a" -o "$td/velero.tgz"
        tar -xzf "$td/velero.tgz" -C "$td"
        local b; b="$(find "$td" -type f -name velero -print -quit)"; [[ -n "$b" ]] || die "Velero binary missing."
        run $SUDO install -m 0755 "$b" /usr/local/bin/velero; rm -rf "$td"
      fi
      verify_command velero Velero
      log_warn "Velero server/plugins require a Kubernetes cluster and object-storage credentials."
      ;;
    36) # Go
      pkg_install curl
      local v="${GO_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest Go stable version."
        else v="$(curl -fsSL https://go.dev/VERSION?m=text | head -n1)"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local td; td="$(mktemp -d)"; curl -fsSL "https://go.dev/dl/${v}.linux-${ARCH}.tar.gz" -o "$td/go.tgz"
        if [[ -d /usr/local/go ]]; then log_warn "Replacing existing /usr/local/go installation."; run $SUDO rm -rf /usr/local/go; fi
        run $SUDO tar -C /usr/local -xzf "$td/go.tgz"; rm -rf "$td"
        if [[ ! -f /etc/profile.d/go.sh ]]; then printf '%s\n' 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' | $SUDO tee /etc/profile.d/go.sh >/dev/null; fi
      fi
      export PATH="/usr/local/go/bin:$HOME/go/bin:$PATH"
      verify_command go Go
      ;;
    37) # Pulumi
      pkg_install curl
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then curl -fsSL https://get.pulumi.com | sh -s -- --install-root "$HOME/.pulumi"; fi
      export PATH="$HOME/.pulumi/bin:$PATH"
      verify_command pulumi Pulumi
      log_warn "Pulumi cloud deployments require a configured provider and credentials."
      ;;
    38) # OpenTofu
      pkg_install curl
      local v="${OPENTOFU_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve OpenTofu release."
        else v="$(curl -fsSL https://api.github.com/repos/opentofu/opentofu/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then install_github_release opentofu/opentofu "tofu_${v#v}_linux_${ARCH}.zip" /usr/local/bin/tofu "$v"; fi
      verify_command tofu OpenTofu
      ;;
    39) # Cilium
      pkg_install curl
      local v="${CILIUM_CLI_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve Cilium CLI."
        else v="$(curl -fsSL https://api.github.com/repos/cilium/cilium-cli/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local a="cilium-linux-${ARCH}.tar.gz"; download_to "https://github.com/cilium/cilium-cli/releases/download/$v/$a" /tmp/cilium.tgz
        tar -xzf /tmp/cilium.tgz -C /tmp cilium; run $SUDO install -m 0755 /tmp/cilium /usr/local/bin/cilium; rm -f /tmp/cilium*
      fi
      verify_command cilium Cilium
      log_warn "Cilium dataplane installation requires a compatible Kubernetes cluster."
      ;;
    40) # Linkerd
      pkg_install curl
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then curl -fsSL https://run.linkerd.io/install | sh; fi
      export PATH="$HOME/.linkerd2/bin:$PATH"
      if [[ -d "$HOME/.linkerd2/bin" ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then run $SUDO ln -sf "$HOME/.linkerd2/bin/linkerd" /usr/local/bin/linkerd; fi
      fi
      verify_command linkerd Linkerd
      log_warn "Linkerd control plane installation requires a Kubernetes cluster."
      ;;
    41) # Falco
      log_info "Installing falcoctl, the official Falco ecosystem CLI (not the Falco runtime daemon)."
      pkg_install curl tar
      local v="${FALCOCTL_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve latest falcoctl release."
        else v="$(curl -fsSL https://api.github.com/repos/falcosecurity/falcoctl/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"].lstrip("v"))')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local td; td="$(mktemp -d)"; curl -fsSL "https://github.com/falcosecurity/falcoctl/releases/download/v${v}/falcoctl_${v}_linux_${ARCH}.tar.gz" -o "$td/falcoctl.tgz"
        tar -xzf "$td/falcoctl.tgz" -C "$td" falcoctl
        run $SUDO install -m 0755 "$td/falcoctl" /usr/local/bin/falcoctl; rm -rf "$td"
      fi
      verify_command falcoctl falcoctl
      log_warn "Falco runtime/driver is not installed by this CLI-only option."
      ;;
    42) # Kyverno
      pkg_install curl
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local v="${KYVERNO_VERSION:-latest}"
        if [[ "$v" == latest ]]; then v="$(curl -fsSL https://api.github.com/repos/kyverno/kyverno/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
        local kyverno_arch="x86_64"; [[ "$ARCH" == arm64 ]] && kyverno_arch="arm64"
        download_to "https://github.com/kyverno/kyverno/releases/download/$v/kyverno-cli_${v}_linux_${kyverno_arch}.tar.gz" /tmp/kyverno.tgz
        tar -xzf /tmp/kyverno.tgz -C /tmp kyverno; run $SUDO install -m 0755 /tmp/kyverno /usr/local/bin/kyverno; rm -f /tmp/kyverno*
      fi
      verify_command kyverno Kyverno
      log_warn "Kyverno admission controller requires Kubernetes deployment."
      ;;
    43) # OPA
      pkg_install curl
      local v="${OPA_VERSION:-latest}"
      if [[ "$v" == latest ]]; then
        if [[ "${DEVOPS_DRY_RUN:-0}" == 1 ]]; then log_info "Would resolve OPA release."
        else v="$(curl -fsSL https://api.github.com/repos/open-policy-agent/opa/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"; fi
      fi
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then download_to "https://openpolicyagent.org/downloads/$v/opa_linux_${ARCH}_static" /tmp/opa; run $SUDO install -m 0755 /tmp/opa /usr/local/bin/opa; rm -f /tmp/opa; fi
      verify_command opa OPA
      ;;
    44) # Kafka
      log_info "Kafka CLI utilities: install kcat client (broker must be supplied separately)."
      pkg_install kcat || pkg_install kafkacat
      verify_command kcat kcat || verify_command kafkacat kafkacat
      log_warn "No Kafka broker is installed or started; configure bootstrap servers and authentication."
      ;;
    45) # RabbitMQ
      log_info "RabbitMQ CLI client utilities."
      if [[ "$PKG" == apt ]]; then pkg_install rabbitmqadmin || log_warn "rabbitmqadmin may need to be downloaded from a RabbitMQ Management endpoint."
      else pkg_install rabbitmqadmin || log_warn "rabbitmqadmin package not available in configured repositories."; fi
      if have rabbitmqadmin; then verify_command rabbitmqadmin rabbitmqadmin
      else log_warn "RabbitMQ management CLI unavailable from this distro repository. Install it from your RabbitMQ server's management plugin endpoint."; fi
      log_warn "RabbitMQ broker is not installed or started."
      ;;
    46) # Datadog
      log_info "Datadog Agent CLI/installer. Requires a Datadog site and API key at install time."
      if [[ -z "${DD_API_KEY:-}" ]]; then log_warn "Set DD_API_KEY and optionally DD_SITE, then rerun. No secret is stored by this repository."; return 0; fi
      pkg_install curl
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then DD_API_KEY="$DD_API_KEY" DD_SITE="${DD_SITE:-datadoghq.com}" bash -c "$(curl -L https://install.datadoghq.com/scripts/install_script_agent7.sh)"; fi
      if have systemctl; then enable_start_service datadog-agent; fi
      verify_command datadog-agent "Datadog Agent"
      ;;
    47) # Dynatrace
      log_info "Dynatrace OneAgent installer requires environment-specific tenant URL and PaaS token."
      if [[ -z "${DT_API_URL:-}" || -z "${DT_PAAS_TOKEN:-}" ]]; then log_warn "Set DT_API_URL and DT_PAAS_TOKEN from your Dynatrace tenant, then rerun. Credentials are not logged."; return 0; fi
      pkg_install curl
      if [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
        local tmp; tmp="$(mktemp -d)"; curl -fsSL -H "Authorization: Api-Token $DT_PAAS_TOKEN" "$DT_API_URL/api/v1/deployment/installer/agent/unix/default/latest? Api-Token=$DT_PAAS_TOKEN" -o "$tmp/oneagent.sh" || die "Could not download OneAgent; verify tenant URL/token."
        chmod +x "$tmp/oneagent.sh"; run $SUDO "$tmp/oneagent.sh"; rm -rf "$tmp"
      fi
      log_warn "Confirm OneAgent service status in your Dynatrace tenant."
      ;;
    48) # Crossplane
      log_info "Crossplane is installed as a kubectl plugin/CLI where available; control plane is a Kubernetes workload."
      pkg_install curl
      if ! have kubectl; then log_warn "kubectl is required; select option 10 first."; return 0; fi
      log_info "Install Crossplane control plane into a selected cluster with the official Helm chart after reviewing cluster context."
      log_warn "No cluster deployment is performed automatically to avoid modifying an unintended cluster."
      verify_command kubectl kubectl
      ;;
    49) # Karpenter
      log_info "Karpenter is a Kubernetes autoscaler controller, not a standalone host CLI."
      if ! have kubectl; then log_warn "kubectl is required; select option 10."; return 0; fi
      if ! have helm; then log_warn "Helm is required; select option 11."; return 0; fi
      verify_command kubectl kubectl; verify_command helm Helm
      log_warn "Karpenter deployment requires EKS cluster, IAM roles/policies, networking and Helm configuration. No cloud resources are created."
      ;;
    50) # Kubecost
      log_info "Kubecost CLI access is through its Kubernetes Helm chart; no standalone client is distributed."
      if ! have kubectl; then log_warn "kubectl is required; select option 10."; return 0; fi
      if ! have helm; then log_warn "Helm is required; select option 11."; return 0; fi
      verify_command kubectl kubectl; verify_command helm Helm
      log_warn "Kubecost deployment requires a Kubernetes cluster and cost-data integrations; no chart is deployed automatically."
      ;;
    *) die "Unknown tool id: $id" ;;
  esac
}
