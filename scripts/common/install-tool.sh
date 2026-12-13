#!/usr/bin/env bash
# Main installer implementation. Each public tool script calls this file with a tool ID.
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"
detect_os
install_curl_ca

install_binary_release() {
  local url="$1" binary="$2" archive="${3:-}"
  local tmp; tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN
  download_to "$url" "$tmp/pkg"
  if [[ -n "$archive" ]]; then
    case "$archive" in
      tar.gz) tar -xzf "$tmp/pkg" -C "$tmp" ;;
      tgz) tar -xzf "$tmp/pkg" -C "$tmp" ;;
      zip) unzip -q "$tmp/pkg" -d "$tmp" ;;
      *) die "Unsupported archive type: $archive" ;;
    esac
    local found; found="$(find "$tmp" -type f -name "$binary" -perm -u+x | head -n1)"
    [[ -n "$found" ]] || found="$(find "$tmp" -type f -name "$binary" | head -n1)"
    [[ -n "$found" ]] || die "Could not find $binary in downloaded archive."
    as_root install -m 0755 "$found" "/usr/local/bin/$binary"
  else
    as_root install -m 0755 "$tmp/pkg" "/usr/local/bin/$binary"
  fi
  rm -rf "$tmp"
  trap - RETURN
}

install_kubectl() {
  local version; version="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
  install_binary_release "https://dl.k8s.io/release/${version}/bin/linux/${ARCH}/kubectl" kubectl
  verify_cmd kubectl "version --client"
}
install_helm() {
  local version; version="$(curl -fsSL https://api.github.com/repos/helm/helm/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
  local tmp; tmp="$(mktemp -d)"
  download_to "https://get.helm.sh/helm-${version}-linux-${ARCH}.tar.gz" "$tmp/helm.tgz"
  tar -xzf "$tmp/helm.tgz" -C "$tmp"
  as_root install -m 0755 "$tmp/linux-${ARCH}/helm" /usr/local/bin/helm
  rm -rf "$tmp"; verify_cmd helm
}
install_eksctl() {
  local platform="Linux_${ARCH}"
  local tmp; tmp="$(mktemp -d)"
  download_to "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_${platform}.tar.gz" "$tmp/eksctl.tgz"
  tar -xzf "$tmp/eksctl.tgz" -C "$tmp"
  as_root install -m 0755 "$tmp/eksctl" /usr/local/bin/eksctl
  rm -rf "$tmp"; verify_cmd eksctl
}
install_awscli() {
  local tmp; tmp="$(mktemp -d)"
  download_to "https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip" "$tmp/awscliv2.zip"
  unzip -q "$tmp/awscliv2.zip" -d "$tmp"
  as_root "$tmp/aws/install" --update
  rm -rf "$tmp"; verify_cmd aws
}
install_docker() {
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    local codename repo_os
    codename="$(. /etc/os-release; echo "${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}")"
    [[ -n "$codename" ]] || die "Could not determine Ubuntu/Debian codename."
    repo_os="ubuntu"
    [[ "${OS_ID}" == "debian" ]] && repo_os="debian"
    as_root install -m 0755 -d /etc/apt/keyrings
    download_to "https://download.docker.com/linux/${repo_os}/gpg" /tmp/docker.asc
    as_root install -m 0644 /tmp/docker.asc /etc/apt/keyrings/docker.asc
    rm -f /tmp/docker.asc
    printf 'Types: deb\nURIs: https://download.docker.com/linux/%s\nSuites: %s\nComponents: stable\nArchitectures: %s\nSigned-By: /etc/apt/keyrings/docker.asc\n' "$repo_os" "$codename" "$(dpkg --print-architecture)" | as_root tee /etc/apt/sources.list.d/docker.sources >/dev/null
    as_root apt-get update
    pkg_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  else
    # Docker CE repository for RHEL-family systems.
    as_root "$PKG_MANAGER" install -y yum-utils
    as_root yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
    pkg_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  fi
  as_root systemctl enable --now docker
  if id -nG "${SUDO_USER:-$USER}" 2>/dev/null | grep -qw docker; then :; else
    as_root usermod -aG docker "${SUDO_USER:-$USER}" || warn "Could not add user to docker group."
  fi
  verify_cmd docker; verify_cmd docker "compose version"
  warn "Docker group membership grants root-equivalent privileges. Log out/in for group changes to apply."
}
install_terraform() {
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    as_root install -m 0755 -d /etc/apt/keyrings
    download_to https://apt.releases.hashicorp.com/gpg /tmp/hashicorp.gpg
    as_root gpg --dearmor -o /etc/apt/keyrings/hashicorp-archive-keyring.gpg /tmp/hashicorp.gpg
    rm -f /tmp/hashicorp.gpg
    local codename; codename="$(. /etc/os-release; echo "${VERSION_CODENAME:-}")"
    printf 'deb [signed-by=/etc/apt/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com %s main\n' "$codename" | as_root tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
    as_root apt-get update; pkg_install terraform
  else
    as_root "$PKG_MANAGER" install -y yum-utils
    as_root yum-config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
    pkg_install terraform
  fi
  verify_cmd terraform
}
install_vault() {
  # Vault is a separate HashiCorp package; install it from the official repository.
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    as_root install -m 0755 -d /etc/apt/keyrings
    download_to https://apt.releases.hashicorp.com/gpg /tmp/hashicorp-vault.gpg
    as_root gpg --dearmor -o /etc/apt/keyrings/hashicorp-vault-archive-keyring.gpg /tmp/hashicorp-vault.gpg
    rm -f /tmp/hashicorp-vault.gpg
    local codename; codename="$(. /etc/os-release; echo "${VERSION_CODENAME:-}")"
    printf 'deb [signed-by=/etc/apt/keyrings/hashicorp-vault-archive-keyring.gpg] https://apt.releases.hashicorp.com %s main\n' "$codename" | as_root tee /etc/apt/sources.list.d/hashicorp-vault.list >/dev/null
    as_root apt-get update; pkg_install vault
  else
    as_root "$PKG_MANAGER" install -y yum-utils
    as_root yum-config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
    pkg_install vault
  fi
  verify_cmd vault
  warn "Vault is installed but not initialized/configured. Configure TLS, storage, auth methods and unsealing before use."
}
install_ansible() {
  if [[ "$PKG_MANAGER" == "apt" ]]; then pkg_install ansible
  else pkg_install ansible-core
  fi
  verify_cmd ansible
}
install_jenkins() {
  # Jenkins LTS uses a supported Java runtime; package availability varies by distro.
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    pkg_install fontconfig openjdk-21-jre
    as_root install -m 0755 -d /etc/apt/keyrings
    download_to https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key /tmp/jenkins.key
    as_root gpg --dearmor -o /etc/apt/keyrings/jenkins.gpg /tmp/jenkins.key
    rm -f /tmp/jenkins.key
    echo "deb [signed-by=/etc/apt/keyrings/jenkins.gpg] https://pkg.jenkins.io/debian-stable binary/" | as_root tee /etc/apt/sources.list.d/jenkins.list >/dev/null
    as_root apt-get update; pkg_install jenkins
  else
    pkg_install java-21-openjdk
    as_root wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
    as_root rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
    pkg_install jenkins
  fi
  as_root systemctl enable --now jenkins
  verify_cmd java "-version"
  log "Initial admin password (if required): sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
}
install_nginx() {
  if [[ "$PKG_MANAGER" == "apt" ]]; then pkg_install nginx; else pkg_install nginx; fi
  as_root systemctl enable --now nginx
  verify_cmd nginx "-v"
}
install_grafana() {
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    as_root install -m 0755 -d /etc/apt/keyrings
    download_to https://apt.grafana.com/gpg.key /tmp/grafana.key
    as_root gpg --dearmor -o /etc/apt/keyrings/grafana.gpg /tmp/grafana.key
    rm -f /tmp/grafana.key
    echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | as_root tee /etc/apt/sources.list.d/grafana.list >/dev/null
    as_root apt-get update; pkg_install grafana
  else
    cat <<'EOF' | as_root tee /etc/yum.repos.d/grafana.repo >/dev/null
[grafana]
name=grafana
baseurl=https://rpm.grafana.com
repo_gpgcheck=1
enabled=1
gpgcheck=1
gpgkey=https://rpm.grafana.com/gpg.key
sslverify=1
EOF
    pkg_install grafana
  fi
  as_root systemctl enable --now grafana-server
  verify_cmd grafana-server "-v"
}
install_trivy() {
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    as_root install -m 0755 -d /etc/apt/keyrings
    download_to https://aquasecurity.github.io/trivy-repo/deb/public.key /tmp/trivy.key
    as_root gpg --dearmor -o /etc/apt/keyrings/trivy.gpg /tmp/trivy.key
    rm -f /tmp/trivy.key
    echo "deb [signed-by=/etc/apt/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | as_root tee /etc/apt/sources.list.d/trivy.list >/dev/null
    as_root apt-get update; pkg_install trivy
  else
    local tmp; tmp="$(mktemp -d)"
    download_to "https://github.com/aquasecurity/trivy/releases/latest/download/trivy_${OS_ID}-latest_${ARCH}.tar.gz" "$tmp/trivy.tgz"
    tar -xzf "$tmp/trivy.tgz" -C "$tmp"
    as_root install -m 0755 "$tmp/trivy" /usr/local/bin/trivy
    rm -rf "$tmp"
  fi
  verify_cmd trivy
}
install_go() {
  local version; version="$(curl -fsSL https://go.dev/VERSION?m=text | head -n1)"
  local tmp; tmp="$(mktemp -d)"
  download_to "https://go.dev/dl/${version}.linux-${GOARCH}.tar.gz" "$tmp/go.tgz"
  as_root rm -rf /usr/local/go
  as_root tar -C /usr/local -xzf "$tmp/go.tgz"
  rm -rf "$tmp"
  log "Add /usr/local/go/bin to PATH (e.g. export PATH=\$PATH:/usr/local/go/bin)."
  /usr/local/go/bin/go version
}
install_pulumi() {
  curl -fsSL https://get.pulumi.com | sh
  log "Pulumi installed for current user; ensure ~/.pulumi/bin is on PATH."
  "$HOME/.pulumi/bin/pulumi" version
}
install_opentofu() {
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    as_root install -m 0755 -d /etc/apt/keyrings
    download_to https://get.opentofu.org/opentofu.gpg /tmp/opentofu.gpg
    as_root install -m 0644 /tmp/opentofu.gpg /etc/apt/keyrings/opentofu.gpg
    rm -f /tmp/opentofu.gpg
    local codename; codename="$(. /etc/os-release; echo "${VERSION_CODENAME:-}")"
    echo "deb [signed-by=/etc/apt/keyrings/opentofu.gpg] https://packages.opentofu.org/opentofu/tofu/any any main" | as_root tee /etc/apt/sources.list.d/opentofu.list >/dev/null
    as_root apt-get update; pkg_install tofu
  else
    warn "OpenTofu package repository setup varies by RHEL derivative; using official install script."
    curl --proto '=https' --tlsv1.2 -fsSL https://get.opentofu.org/install-opentofu.sh | sh
  fi
  verify_cmd tofu
}
install_opa() {
  local version; version="$(curl -fsSL https://api.github.com/repos/open-policy-agent/opa/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
  install_binary_release "https://openpolicyagent.org/downloads/${version}/opa_linux_${ARCH}" opa
  verify_cmd opa
}
install_argocd() {
  install_binary_release "https://argoproj.github.io/argo-cd/stable/argocd-linux-${ARCH}" argocd
  verify_cmd argocd
}
install_istio() {
  local version; version="$(curl -fsSL https://api.github.com/repos/istio/istio/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
  local tmp; tmp="$(mktemp -d)"
  download_to "https://github.com/istio/istio/releases/download/${version}/istio-${version}-linux-${ARCH}.tar.gz" "$tmp/istio.tgz"
  tar -xzf "$tmp/istio.tgz" -C "$tmp"
  as_root install -m 0755 "$tmp/istio-${version}/bin/istioctl" /usr/local/bin/istioctl
  rm -rf "$tmp"; verify_cmd istioctl "version --remote=false"
}
install_cilium() {
  local version; version="$(curl -fsSL https://api.github.com/repos/cilium/cilium-cli/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["tag_name"])')"
  install_binary_release "https://github.com/cilium/cilium-cli/releases/download/${version}/cilium-linux-${ARCH}.tar.gz" cilium tar.gz
  verify_cmd cilium
}
install_linkerd() {
  local version; version="$(curl -fsSL https://api.github.com/repos/linkerd/linkerd2/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
  install_binary_release "https://github.com/linkerd/linkerd2/releases/download/${version}/linkerd2-cli-stable-${version}-linux-${ARCH}" linkerd
  verify_cmd linkerd "version --client"
}
install_kyverno() {
  local version; version="$(curl -fsSL https://api.github.com/repos/kyverno/kyverno/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
  install_binary_release "https://github.com/kyverno/kyverno/releases/download/${version}/kyverno-cli_${version#v}_linux_${ARCH}.tar.gz" kyverno tar.gz
  verify_cmd kyverno
}
install_velero() {
  local version; version="$(curl -fsSL https://api.github.com/repos/vmware-tanzu/velero/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])')"
  local tmp; tmp="$(mktemp -d)"
  download_to "https://github.com/vmware-tanzu/velero/releases/download/${version}/velero-${version}-linux-${ARCH}.tar.gz" "$tmp/velero.tgz"
  tar -xzf "$tmp/velero.tgz" -C "$tmp"
  local bin; bin="$(find "$tmp" -type f -name velero | head -n1)"
  as_root install -m 0755 "$bin" /usr/local/bin/velero
  rm -rf "$tmp"; verify_cmd velero
}
install_python_tool() {
  pkg_install python3 python3-pip python3-venv
  local venv="$HOME/.venvs/devops-tools"
  python3 -m venv "$venv"
  "$venv/bin/pip" install --upgrade pip
  "$venv/bin/pip" install checkov
  log "Checkov installed in $venv; run: $venv/bin/checkov --version"
}
install_datadog() {
  [[ -n "${DD_API_KEY:-}" && -n "${DD_SITE:-}" ]] || die "Set DD_API_KEY and DD_SITE first. Example: DD_API_KEY=... DD_SITE=datadoghq.com $0"
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    DD_API_KEY="$DD_API_KEY" DD_SITE="$DD_SITE" bash -c "$(curl -L https://install.datadoghq.com/scripts/install_script_agent7.sh)"
  else
    DD_API_KEY="$DD_API_KEY" DD_SITE="$DD_SITE" bash -c "$(curl -L https://install.datadoghq.com/scripts/install_script_agent7.sh)"
  fi
  log "Datadog Agent installation requested; verify with sudo datadog-agent status."
}
install_falco() {
  warn "Falco kernel driver support depends on kernel headers and runtime. Installing the Falco package does not guarantee the driver is active."
  if [[ "$PKG_MANAGER" == "apt" ]]; then
    curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | as_root gpg --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" | as_root tee /etc/apt/sources.list.d/falcosecurity.list >/dev/null
    as_root apt-get update; pkg_install falco
  else
    warn "Use the official Falco RPM instructions for your exact RHEL/Amazon Linux release."
    die "Automatic Falco installation is disabled on this RPM-based host to avoid installing an incompatible driver."
  fi
  verify_cmd falco
}
install_service_stack() {
  local tool="$1" dir="/opt/devops-stack/$1" compose=""
  need_cmd docker
  case "$tool" in
    prometheus)
      compose='services:
  prometheus:
    image: prom/prometheus:latest
    container_name: devops-prometheus
    ports: ["9090:9090"]
    volumes: ["./prometheus.yml:/etc/prometheus/prometheus.yml:ro"]
    restart: unless-stopped'
      as_root mkdir -p "$dir"
      cat <<'EOF' | as_root tee "$dir/prometheus.yml" >/dev/null
global:
  scrape_interval: 15s
scrape_configs:
  - job_name: prometheus
    static_configs:
      - targets: ["localhost:9090"]
EOF
      ;;
    sonarqube)
      compose='services:
  sonarqube:
    image: sonarqube:community
    ports: ["9000:9000"]
    environment:
      SONAR_ES_BOOTSTRAP_CHECKS_DISABLE: "true"
    volumes: ["sonarqube_data:/opt/sonarqube/data", "sonarqube_extensions:/opt/sonarqube/extensions", "sonarqube_logs:/opt/sonarqube/logs"]
    restart: unless-stopped
volumes:
  sonarqube_data:
  sonarqube_extensions:
  sonarqube_logs:'
      warn "Lab configuration only. Set vm.max_map_count and secure credentials before production use."
      ;;
    nexus-jfrog)
      compose='services:
  nexus:
    image: sonatype/nexus3:latest
    ports: ["8081:8081"]
    volumes: ["nexus_data:/nexus-data"]
    restart: unless-stopped
volumes:
  nexus_data:'
      ;;
    opentelemetry)
      compose='services:
  otel-collector:
    image: otel/opentelemetry-collector:latest
    command: ["--config=/etc/otelcol/config.yaml"]
    volumes: ["./otel-collector.yaml:/etc/otelcol/config.yaml:ro"]
    ports: ["4317:4317", "4318:4318", "8888:8888"]
    restart: unless-stopped'
      as_root mkdir -p "$dir"
      cat <<'EOF' | as_root tee "$dir/otel-collector.yaml" >/dev/null
receivers:
  otlp:
    protocols:
      grpc:
      http:
exporters:
  debug:
    verbosity: basic
service:
  pipelines:
    traces:
      receivers: [otlp]
      exporters: [debug]
    metrics:
      receivers: [otlp]
      exporters: [debug]
EOF
      ;;
    elk)
      compose='services:
  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:8.15.0
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
      - ES_JAVA_OPTS=-Xms1g -Xmx1g
    ports: ["9200:9200"]
    volumes: ["esdata:/usr/share/elasticsearch/data"]
  kibana:
    image: docker.elastic.co/kibana/kibana:8.15.0
    environment:
      - ELASTICSEARCH_HOSTS=http://elasticsearch:9200
    ports: ["5601:5601"]
    depends_on: [elasticsearch]
  logstash:
    image: docker.elastic.co/logstash/logstash:8.15.0
    depends_on: [elasticsearch]
volumes:
  esdata:'
      warn "ELK is resource intensive. This starter stack disables Elasticsearch security and is for isolated labs only."
      ;;
    loki)
      compose='services:
  loki:
    image: grafana/loki:latest
    command: ["-config.file=/etc/loki/local-config.yaml"]
    ports: ["3100:3100"]
    restart: unless-stopped'
      ;;
    kafka)
      compose='services:
  kafka:
    image: apache/kafka:latest
    hostname: kafka
    ports: ["9092:9092"]
    environment:
      KAFKA_NODE_ID: 1
      KAFKA_PROCESS_ROLES: broker,controller
      KAFKA_LISTENERS: PLAINTEXT://:9092,CONTROLLER://:9093
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092
      KAFKA_CONTROLLER_LISTENER_NAMES: CONTROLLER
      KAFKA_CONTROLLER_QUORUM_VOTERS: 1@kafka:9093
      KAFKA_LISTENER_SECURITY_PROTOCOL_MAP: CONTROLLER:PLAINTEXT,PLAINTEXT:PLAINTEXT
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1
      KAFKA_TRANSACTION_STATE_LOG_REPLICATION_FACTOR: 1
      KAFKA_TRANSACTION_STATE_LOG_MIN_ISR: 1
      KAFKA_GROUP_INITIAL_REBALANCE_DELAY_MS: 0
      KAFKA_NUM_PARTITIONS: 1
    restart: unless-stopped'
      ;;
    rabbitmq)
      compose='services:
  rabbitmq:
    image: rabbitmq:management
    ports: ["5672:5672", "15672:15672"]
    volumes: ["rabbitmq_data:/var/lib/rabbitmq"]
    restart: unless-stopped
volumes:
  rabbitmq_data:'
      ;;
    *)
      die "No Compose deployment template for $tool."
      ;;
  esac
  write_compose_stack "$dir" "$compose"
  log "Review ports, passwords, persistence and resource requirements before exposing this service."
}
install_tool() {
  local tool="$1"
  case "$tool" in
    linux) log "Linux is already the OS. Installed utilities:"; for c in bash ssh systemctl journalctl ip ss; do command -v "$c" || true; done ;;
    bash) pkg_install bash coreutils findutils grep sed gawk; verify_cmd bash "--version" ;;
    python) pkg_install python3 python3-pip python3-venv; verify_cmd python3 "--version"; verify_cmd pip3 "--version" ;;
    git) pkg_install git; verify_cmd git "--version"; log "GitHub is a hosted service; configure SSH keys or GitHub CLI separately." ;;
    jenkins) install_jenkins ;;
    github-actions) log "GitHub Actions is hosted by GitHub; no local install is needed."; log "For self-hosted runners, create a runner in GitHub > Settings > Actions > Runners and follow its generated commands." ;;
    docker|docker-compose) install_docker ;;
    kubernetes) log "Kubernetes is a cluster platform. Install a local cluster with: kind or minikube; for cloud use EKS/AKS/GKE."; install_kubectl ;;
    kubectl) install_kubectl ;;
    helm|helm-advanced|crossplane|karpenter|kubecost) install_helm; [[ "$tool" == "helm" || "$tool" == "helm-advanced" ]] || log "$tool requires a Kubernetes cluster and additional configuration; see docs/cluster-tools.md." ;;
    terraform) install_terraform ;;
    ansible) install_ansible ;;
    aws|aws-cli|aws-ecr|cloudformation) install_awscli; log "AWS services require an AWS account and IAM permissions. Prefer an EC2 instance profile over long-lived access keys." ;;
    eksctl) install_eksctl ;;
    nginx) install_nginx ;;
    prometheus|sonarqube|nexus-jfrog|opentelemetry|elk|loki|kafka|rabbitmq) install_service_stack "$tool" ;;
    grafana) install_grafana ;;
    trivy) install_trivy ;;
    argocd) install_argocd; log "Argo CD server is deployed into Kubernetes separately; see docs/cluster-tools.md." ;;
    gitlab-ci) log "GitLab CI/CD is a GitLab service. To use a self-managed runner, install GitLab Runner from https://docs.gitlab.com/runner/install/." ;;
    opentelemetry) install_service_stack opentelemetry ;;
    vault) install_vault ;;
    postman) log "Postman Desktop is not installed automatically by this portable script. See https://www.postman.com/downloads/."; log "For API checks in automation, use curl or Newman installed via npm." ;;
    istio) install_istio; log "Install the control plane only after selecting a compatible Kubernetes cluster and profile." ;;
    checkov) install_python_tool ;;
    velero) install_velero; log "Configure cloud object storage, IAM and a Kubernetes cluster before running velero install." ;;
    go) install_go ;;
    pulumi) install_pulumi ;;
    opentofu) install_opentofu ;;
    cilium) install_cilium; log "Cilium deployment requires a compatible Kubernetes cluster and CNI migration planning." ;;
    linkerd) install_linkerd; log "Install the control plane with linkerd install after cluster pre-checks." ;;
    falco) install_falco ;;
    kyverno) install_kyverno; log "Deploy Kyverno to a Kubernetes cluster using its Helm chart." ;;
    opa) install_opa ;;
    datadog) install_datadog ;;
    dynatrace) log "Dynatrace OneAgent needs your environment URL and generated installer/token. Follow docs/observability-integrations.md." ;;
    *) die "Unknown tool ID: $tool" ;;
  esac
}
[[ $# -eq 1 ]] || die "Usage: $0 TOOL_ID"
install_tool "$1"
log "Finished: $1"
