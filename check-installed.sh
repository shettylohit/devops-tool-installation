#!/usr/bin/env bash
# Report availability and versions for common DevOps commands.
set -u
commands=(bash python3 git java docker kubectl helm terraform ansible aws eksctl nginx prometheus grafana-server trivy argocd gitlab-runner checkov vault istioctl velero go pulumi tofu opa cilium linkerd kyverno falco kafka rabbitmq-server)
for cmd in "${commands[@]}"; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf '[FOUND] %-18s %s\n' "$cmd" "$(command -v "$cmd")"
  else
    printf '[MISS ] %-18s\n' "$cmd"
  fi
done
echo
echo "Note: hosted services and Kubernetes add-ons cannot be verified by local command checks."
