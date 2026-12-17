#!/usr/bin/env bash
# =============================================================================
# lib/tools.sh - THE single list of tools. Menu numbers come from here.
#
# Format:  NUMBER|slug|Display name|what gets installed|version override variable
# The script for tool N is scripts/NN-slug.sh (NN = number with 2 digits).
# Do not change an existing number: README, menu and scripts all rely on it.
# =============================================================================

[[ -n "${_TOOLS_LOADED:-}" ]] && return 0
_TOOLS_LOADED=1

TOOL_REGISTRY=(
"1|linux|Linux|Core admin utilities (curl, wget, vim, jq, unzip, zip, tmux, rsync, tree, lsof, net-tools, DNS tools)|-"
"2|bash|Bash|bash-completion (Bash itself is preinstalled; it is only upgraded with --force)|-"
"3|python|Python|Python 3 + pip + venv from your distribution's repositories|PYTHON_VERSION"
"4|git|Git|Git from your distribution's repositories|-"
"5|jenkins|Jenkins|Jenkins LTS from the official repo + Java 21; enables and starts the service (port 8080)|JENKINS_VERSION"
"6|github-actions|GitHub Actions|Self-hosted runner downloaded to ~/actions-runner (checksum verified, NOT registered)|RUNNER_VERSION"
"7|docker|Docker|Docker Engine (official repo; Amazon's package on Amazon Linux); starts the service, adds you to the docker group|DOCKER_VERSION"
"8|docker-compose|Docker Compose|Docker Compose v2 plugin (checksum verified)|COMPOSE_VERSION"
"9|kubernetes|Kubernetes|kubeadm, kubelet and kubectl from pkgs.k8s.io (no cluster is created)|KUBERNETES_VERSION"
"10|kubectl|kubectl|kubectl binary from dl.k8s.io (checksum verified)|KUBECTL_VERSION"
"11|helm|Helm|Helm binary from get.helm.sh (checksum verified)|HELM_VERSION"
"12|terraform|Terraform|Terraform from the official HashiCorp repo|TERRAFORM_VERSION"
"13|ansible|Ansible|Ansible from PyPI in its own virtual environment (/opt/ansible)|ANSIBLE_VERSION"
"14|aws|AWS|AWS CLI v2 + Session Manager plugin (command-line tooling for AWS)|AWSCLI_VERSION"
"15|aws-cli|AWS CLI|AWS CLI v2 using AWS's official installer|AWSCLI_VERSION"
"16|eksctl|eksctl|eksctl binary from GitHub releases (checksum verified)|EKSCTL_VERSION"
"17|nginx|Nginx|Nginx from your distribution's repositories; enables and starts the service|-"
"18|prometheus|Prometheus|Prometheus + promtool, system user and systemd service on 127.0.0.1:9090|PROMETHEUS_VERSION"
"19|grafana|Grafana|Grafana OSS from the official repo; enables and starts the service (port 3000)|GRAFANA_VERSION"
"20|trivy|Trivy|Trivy scanner binary (checksum verified)|TRIVY_VERSION"
"21|argocd|Argo CD|argocd CLI (checksum verified; the Argo CD server is not deployed)|ARGOCD_VERSION"
"22|gitlab-cicd|GitLab CI/CD|GitLab Runner from GitLab's official repo (NOT registered)|GITLAB_RUNNER_VERSION"
"23|sonarqube|SonarQube|SonarScanner CLI (the SonarQube server is not installed)|SONAR_SCANNER_VERSION"
"24|nexus-jfrog|Nexus/JFrog|JFrog CLI (jf); the Nexus server is not installed|JFROG_CLI_VERSION"
"25|aws-ecr|AWS ECR|AWS CLI v2 + Amazon ECR Docker credential helper|ECR_HELPER_VERSION"
"26|cloudformation|CloudFormation|AWS CLI v2 (aws cloudformation) + cfn-lint|CFN_LINT_VERSION"
"27|opentelemetry|OpenTelemetry|OpenTelemetry Collector (contrib) package; enables and starts the service|OTELCOL_VERSION"
"28|elk-stack|ELK Stack|Elasticsearch, Logstash and Kibana from the Elastic repo (installed, NOT started)|ELK_VERSION"
"29|loki|Loki|Grafana Loki from the Grafana repo; enables and starts the service (port 3100)|LOKI_VERSION"
"30|vault|Vault|HashiCorp Vault from the official repo (installed, NOT started)|VAULT_VERSION"
"31|postman|Postman|Postman CLI via Postman's official installer (the desktop app is a GUI)|-"
"32|advanced-helm|Advanced Helm|Helm + Helmfile + kubeconform + helm-diff plugin|HELMFILE_VERSION"
"33|istio|Istio|istioctl (checksum verified; nothing is deployed to a cluster)|ISTIO_VERSION"
"34|checkov|Checkov|Checkov from PyPI in its own virtual environment (/opt/checkov)|CHECKOV_VERSION"
"35|velero|Velero|velero CLI (checksum verified)|VELERO_VERSION"
"36|go|Go|Go toolchain from go.dev into /usr/local/go (checksum verified)|GO_VERSION"
"37|pulumi|Pulumi|Pulumi CLI (checksum verified)|PULUMI_VERSION"
"38|opentofu|OpenTofu|tofu binary (checksum verified)|OPENTOFU_VERSION"
"39|cilium|Cilium|cilium CLI (checksum verified)|CILIUM_CLI_VERSION"
"40|linkerd|Linkerd|linkerd CLI from the GitHub releases|LINKERD_VERSION"
"41|falco|Falco|Falco from the official repo using the modern eBPF driver (installed, NOT started)|FALCO_VERSION"
"42|kyverno|Kyverno|kyverno CLI (checksum verified)|KYVERNO_VERSION"
"43|opa|OPA|Open Policy Agent binary (checksum verified)|OPA_VERSION"
"44|kafka|Kafka|Apache Kafka (checksum verified) in /opt/kafka + Java 17; no service is configured|KAFKA_VERSION"
"45|rabbitmq|RabbitMQ|RabbitMQ server + Erlang; enables and starts the service|RABBITMQ_VERSION"
"46|datadog|Datadog|Datadog Agent via Datadog's official installer (needs your DD_API_KEY)|DD_AGENT_MINOR_VERSION"
"47|dynatrace|Dynatrace|Monaco CLI (+ OneAgent only if DT_ENV_URL and DT_PAAS_TOKEN are set)|MONACO_VERSION"
"48|crossplane|Crossplane|crossplane CLI via Crossplane's official installer|CROSSPLANE_VERSION"
"49|karpenter|Karpenter|Prerequisite CLIs (aws, kubectl, eksctl, helm); Karpenter itself runs inside EKS|KARPENTER_VERSION"
"50|kubecost|Kubecost|Helm + kubectl + the kubectl-cost plugin (Kubecost itself runs inside a cluster)|KUBECTL_COST_VERSION"
)

TOOL_COUNT=${#TOOL_REGISTRY[@]}
declare -a TOOL_SLUG TOOL_NAME_OF TOOL_INFO TOOL_VERSION_VAR

_load_registry() {
  local entry n slug name info var
  for entry in "${TOOL_REGISTRY[@]}"; do
    IFS='|' read -r n slug name info var <<< "$entry"
    TOOL_SLUG[n]="$slug"; TOOL_NAME_OF[n]="$name"; TOOL_INFO[n]="$info"; TOOL_VERSION_VAR[n]="$var"
  done
}
_load_registry

# tool_script_path N - absolute path of the installation script for tool N.
tool_script_path() { printf '%s/scripts/%02d-%s.sh' "$REPO_ROOT" "$1" "${TOOL_SLUG[$1]}"; }
