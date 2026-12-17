#!/usr/bin/env bash
# Interactive numbered installer for 50 DevOps tools.
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# ZIP extraction tools sometimes drop executable bits; repair permissions before use.
chmod +x "$ROOT/install.sh" "$ROOT"/scripts/*.sh 2>/dev/null || true
mkdir -p "$ROOT/logs"
export DEVOPS_LOG_FILE="${DEVOPS_LOG_FILE:-$ROOT/logs/install-$(date +%Y%m%d-%H%M%S).log}"
TOOLS=(
  "Linux|scripts/01-linux.sh"
  "Bash|scripts/02-bash.sh"
  "Python|scripts/03-python.sh"
  "Git|scripts/04-git.sh"
  "Jenkins|scripts/05-jenkins.sh"
  "GitHub Actions|scripts/06-github-actions.sh"
  "Docker|scripts/07-docker.sh"
  "Docker Compose|scripts/08-docker-compose.sh"
  "Kubernetes|scripts/09-kubernetes.sh"
  "kubectl|scripts/10-kubectl.sh"
  "Helm|scripts/11-helm.sh"
  "Terraform|scripts/12-terraform.sh"
  "Ansible|scripts/13-ansible.sh"
  "AWS|scripts/14-aws.sh"
  "AWS CLI|scripts/15-aws-cli.sh"
  "eksctl|scripts/16-eksctl.sh"
  "Nginx|scripts/17-nginx.sh"
  "Prometheus|scripts/18-prometheus.sh"
  "Grafana|scripts/19-grafana.sh"
  "Trivy|scripts/20-trivy.sh"
  "Argo CD|scripts/21-argo-cd.sh"
  "GitLab CI/CD|scripts/22-gitlab-ci-cd.sh"
  "SonarQube|scripts/23-sonarqube.sh"
  "Nexus/JFrog|scripts/24-nexus-jfrog.sh"
  "AWS ECR|scripts/25-aws-ecr.sh"
  "CloudFormation|scripts/26-cloudformation.sh"
  "OpenTelemetry|scripts/27-opentelemetry.sh"
  "ELK Stack|scripts/28-elk-stack.sh"
  "Loki|scripts/29-loki.sh"
  "Vault|scripts/30-vault.sh"
  "Postman|scripts/31-postman.sh"
  "Advanced Helm|scripts/32-advanced-helm.sh"
  "Istio|scripts/33-istio.sh"
  "Checkov|scripts/34-checkov.sh"
  "Velero|scripts/35-velero.sh"
  "Go|scripts/36-go.sh"
  "Pulumi|scripts/37-pulumi.sh"
  "OpenTofu|scripts/38-opentofu.sh"
  "Cilium|scripts/39-cilium.sh"
  "Linkerd|scripts/40-linkerd.sh"
  "Falco|scripts/41-falco.sh"
  "Kyverno|scripts/42-kyverno.sh"
  "OPA|scripts/43-opa.sh"
  "Kafka|scripts/44-kafka.sh"
  "RabbitMQ|scripts/45-rabbitmq.sh"
  "Datadog|scripts/46-datadog.sh"
  "Dynatrace|scripts/47-dynatrace.sh"
  "Crossplane|scripts/48-crossplane.sh"
  "Karpenter|scripts/49-karpenter.sh"
  "Kubecost|scripts/50-kubecost.sh"
)
usage(){
cat <<'HELP'
DevOps Tool Installation Manager

Usage:
  ./install.sh             Interactive numbered menu
  ./install.sh --help      Show help
  ./install.sh --list      List all 50 tools
  ./install.sh --check     Check common installed commands
  ./install.sh --select 7,8 [--dry-run]
  ./install.sh --dry-run   Interactive dry run

Options:
  --select LIST  Comma-separated tool numbers (confirmation is still required)
  --dry-run      Print commands without changing the host
HELP
}
list_tools(){
  printf '%s\n' "==================================================" "       DevOps Tool Installation Manager" "=================================================="
  for i in "${!TOOLS[@]}"; do printf "%2d. %s\n" "$((i+1))" "${TOOLS[$i]%%|*}"; done
}
check_tools(){
  local commands=(bash python3 git docker kubectl helm terraform ansible aws eksctl nginx promtool grafana-server trivy argocd gitlab-runner sonar-scanner jf cfn-lint logcli vault newman istioctl checkov velero go pulumi tofu cilium linkerd falcoctl kyverno opa kcat rabbitmqadmin datadog-agent)
  printf '%-20s %-12s %s\n' "COMMAND" "STATUS" "VERSION"
  for c in "${commands[@]}"; do
    if command -v "$c" >/dev/null 2>&1; then
      local v
      case "$c" in
        kubectl) v="$(kubectl version --client 2>&1 | head -n1)" ;;
        helm) v="$(helm version --short 2>&1 | head -n1)" ;;
        eksctl) v="$(eksctl version 2>&1 | head -n1)" ;;
        argocd) v="$(argocd version --client 2>&1 | head -n1)" ;;
        go) v="$(go version 2>&1 | head -n1)" ;;
        nginx) v="$(nginx -v 2>&1 | head -n1)" ;;
        grafana-server) v="$(grafana-server -v 2>&1 | head -n1)" ;;
        istioctl) v="$(istioctl version --remote=false 2>&1 | head -n1)" ;;
        velero) v="$(velero version --client-only 2>&1 | head -n1)" ;;
        kyverno) v="$(kyverno version 2>&1 | head -n1)" ;;
        kcat|kafkacat) v="$("$c" -V 2>&1 | head -n1)" ;;
        cilium) v="$(cilium version --client 2>&1 | head -n1)" ;;
        linkerd) v="$(linkerd version --client 2>&1 | head -n1)" ;;
        opa) v="$(opa version 2>&1 | head -n1)" ;;
        *) v="$("$c" --version 2>&1 | head -n1)" ;;
      esac
      printf '%-20s %-12s %s\n' "$c" "installed" "${v//$'\n'/ }"
    else printf '%-20s %-12s %s\n' "$c" "not found" "-"; fi
  done
}
parse_selection(){
  local raw="$1" item
  IFS=',' read -r -a parts <<< "$raw"
  SELECTED=()
  declare -A seen=()
  for item in "${parts[@]}"; do
    item="${item//[[:space:]]/}"
    [[ "$item" =~ ^[0-9]+$ ]] || { echo "Invalid selection '$item': enter numbers 1-50 separated by commas." >&2; return 2; }
    (( item >= 1 && item <= ${#TOOLS[@]} )) || { echo "Invalid number '$item': valid range is 1-${#TOOLS[@]}." >&2; return 2; }
    if [[ -z "${seen[$item]+x}" ]]; then SELECTED+=("$item"); seen[$item]=1; fi
  done
  ((${#SELECTED[@]})) || { echo "No tools selected." >&2; return 2; }
}
run_selection(){
  local n name rel answer
  echo
  echo "Selected tools:"
  for n in "${SELECTED[@]}"; do name="${TOOLS[$((n-1))]%%|*}"; printf '  %2d. %s\n' "$n" "$name"; done
  echo
  if [[ "${AUTO_CONFIRM:-0}" != 1 ]]; then
    read -r -p "Proceed with installation? [y/N]: " answer
    [[ "$answer" =~ ^([yY]|[yY][eE][sS])$ ]] || { echo "Cancelled."; return 0; }
  fi
  # Refresh APT metadata once for the whole batch, not once per package/tool.
  if command -v apt-get >/dev/null 2>&1; then
    local needs_apt=0
    for n in "${SELECTED[@]}"; do [[ "$n" == 1 || "$n" == 14 ]] || needs_apt=1; done
    if (( needs_apt )) && [[ "${DEVOPS_DRY_RUN:-0}" != 1 ]]; then
      if [[ "$EUID" -eq 0 ]]; then apt-get update
      elif command -v sudo >/dev/null 2>&1; then sudo apt-get update
      else echo "APT update requires root or sudo privileges." >&2; return 1; fi
      export DEVOPS_APT_UPDATED=1
    fi
  fi
  local failures=0 successes=0
  for n in "${SELECTED[@]}"; do
    name="${TOOLS[$((n-1))]%%|*}"
    rel="${TOOLS[$((n-1))]#*|}"
    echo
    printf '%s\n' "==================================================" "Installing $n. $name" "=================================================="
    if bash "$ROOT/$rel" 2>&1 | tee -a "$DEVOPS_LOG_FILE"; then echo "[SUCCESS] $name installation routine completed."; successes=$((successes+1))
    else echo "[FAILED] $name (continuing with remaining selections)." >&2; failures=$((failures+1)); fi
  done
  echo
  echo "=================================================="
  echo "Installation summary"
  echo "=================================================="
  echo "Selected: ${#SELECTED[@]}  Completed: $successes  Failed: $failures"
  echo "Log file(s): $ROOT/logs/"
  if (( failures > 0 )); then echo "One or more installations failed. Review the log."; return 1; fi
}
DRY=0; SELECTION=""
while (($#)); do
  case "$1" in
    --help|-h) usage; exit 0 ;;
    --list) list_tools; exit 0 ;;
    --check) check_tools; exit 0 ;;
    --select) (($# >= 2)) || { echo "--select requires a comma-separated list." >&2; exit 2; }; SELECTION="$2"; shift 2; continue ;;
    --dry-run) DRY=1; shift; continue ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done
if (( DRY )); then export DEVOPS_DRY_RUN=1; fi
if [[ -z "$SELECTION" ]]; then
  list_tools
  echo
  echo "--------------------------------------------------"
  echo "Enter tool number(s), separated by commas."
  echo "Examples: 7 | 7,8 | 7,8,15,10,16"
  echo "--------------------------------------------------"
  read -r -p "Your selection: " SELECTION
fi
parse_selection "$SELECTION"
run_selection
