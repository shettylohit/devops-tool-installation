#!/usr/bin/env bash
# DevOps Tool Installation Manager
#
# Usage:
#   ./install.sh                         Interactive menu
#   ./install.sh docker                  Install one tool by ID
#   ./install.sh terraform               Install one tool by ID
#   ./install.sh --level 1                Install all Level 1 tools
#   ./install.sh --level 2                Install all Level 2 tools
#   ./install.sh --level 3                Install all Level 3 tools
#   ./install.sh --check                 Check installed command-line tools
#   ./install.sh --list                  List all supported tool IDs
#   ./install.sh --help                  Show help
#
# Environment:
#   ASSUME_YES=1          Skip interactive confirmation prompts.
#   CONTINUE_ON_ERROR=1   Continue a level install after a tool fails.
#
# Review scripts before running. Some installers add system repositories,
# install system services, or require cloud/Kubernetes configuration.

set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
export ASSUME_YES="${ASSUME_YES:-0}"

tools_level_1=(
  linux bash python git jenkins github-actions docker docker-compose
  kubernetes kubectl helm terraform ansible aws aws-cli eksctl nginx
  prometheus grafana trivy
)
tools_level_2=(
  argocd gitlab-ci sonarqube nexus-jfrog aws-ecr cloudformation
  opentelemetry elk loki vault postman helm-advanced istio checkov velero
)
tools_level_3=(
  go pulumi opentofu cilium linkerd falco kyverno opa kafka rabbitmq
  datadog dynatrace crossplane karpenter kubecost
)

usage() {
  cat <<'EOF'
DevOps Tool Installation Manager

Usage:
  ./install.sh                         Open interactive menu
  ./install.sh TOOL_ID                 Install one tool
  ./install.sh --level 1|2|3           Install a complete learning level
  ./install.sh --check                 Check locally installed commands
  ./install.sh --list                  List all tool IDs
  ./install.sh --help                  Show this help

Examples:
  ./install.sh docker
  ./install.sh terraform
  ./install.sh --level 1
  ./install.sh --check

Optional environment variables:
  ASSUME_YES=1          Skip confirmation prompts where supported.
  CONTINUE_ON_ERROR=1   Continue level installation if one tool fails.

Tool IDs are listed in README.md and docs/script-index.md.
EOF
}

find_tool_script() {
  local id="$1" level
  for level in level-1 level-2 level-3; do
    if [[ -f "$ROOT/scripts/$level/$id.sh" ]]; then
      printf '%s\n' "$ROOT/scripts/$level/$id.sh"
      return 0
    fi
  done
  return 1
}

run_tool() {
  local id="$1" file
  if ! file="$(find_tool_script "$id")"; then
    echo "ERROR: Unknown tool ID '$id'." >&2
    echo "Run './install.sh --list' to see valid IDs." >&2
    return 2
  fi

  echo
  echo "=================================================="
  echo " Installing: $id"
  echo "=================================================="
  bash "$file"
}

run_level() {
  local level="$1" id failed=0
  local -a selected=()

  case "$level" in
    1) selected=("${tools_level_1[@]}") ;;
    2) selected=("${tools_level_2[@]}") ;;
    3) selected=("${tools_level_3[@]}") ;;
    *) echo "ERROR: Level must be 1, 2 or 3." >&2; return 2 ;;
  esac

  echo "Starting Level $level installation (${#selected[@]} tools)."
  for id in "${selected[@]}"; do
    if ! run_tool "$id"; then
      failed=$((failed + 1))
      echo "FAILED: $id" >&2
      if [[ "${CONTINUE_ON_ERROR:-0}" != "1" ]]; then
        echo "Stopping after first failure. Set CONTINUE_ON_ERROR=1 to continue." >&2
        return 1
      fi
    fi
  done

  if (( failed > 0 )); then
    echo "Level $level completed with $failed failed installation(s)." >&2
    return 1
  fi
  echo "Level $level installation completed."
}

list_tools() {
  printf '%s\n' "Level 1: ${tools_level_1[*]}" \
                 "Level 2: ${tools_level_2[*]}" \
                 "Level 3: ${tools_level_3[*]}"
}

interactive_menu() {
  local choice id
  while true; do
    echo
    echo "=================================================="
    echo "       DevOps Tool Installation Manager"
    echo "=================================================="
    echo "1. Level 1 - Essential tools"
    echo "2. Level 2 - Should-know tools"
    echo "3. Level 3 - Advanced tools"
    echo "4. Install a single tool by ID"
    echo "5. Check installed tools"
    echo "6. List all tool IDs"
    echo "7. Exit"
    read -r -p "Select an option: " choice

    case "$choice" in
      1) run_level 1 ;;
      2) run_level 2 ;;
      3) run_level 3 ;;
      4)
        read -r -p "Enter tool ID (e.g. docker, terraform, argocd): " id
        run_tool "$id"
        ;;
      5) bash "$ROOT/check-installed.sh" ;;
      6) list_tools ;;
      7) echo "Goodbye."; return 0 ;;
      *) echo "Invalid choice. Select 1-7." ;;
    esac
  done
}

main() {
  if [[ $# -eq 0 ]]; then
    interactive_menu
    return
  fi

  case "$1" in
    --help|-h)
      usage
      ;;
    --list)
      list_tools
      ;;
    --check)
      bash "$ROOT/check-installed.sh"
      ;;
    --level)
      [[ $# -eq 2 ]] || { usage >&2; return 2; }
      run_level "$2"
      ;;
    --level=*)
      run_level "${1#*=}"
      ;;
    -*)
      echo "ERROR: Unknown option '$1'." >&2
      usage >&2
      return 2
      ;;
    *)
      [[ $# -eq 1 ]] || { usage >&2; return 2; }
      run_tool "$1"
      ;;
  esac
}

main "$@"
