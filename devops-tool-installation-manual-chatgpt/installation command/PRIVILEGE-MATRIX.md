# Privilege matrix

| # | Tool | Typical no-admin feasibility | Why / limitation |
|---:|---|---|---|
| 1 | Linux | Not a standalone local install | Operating system, cloud platform, or multi-service stack. |
| 2 | Bash | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 3 | Python | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 4 | Git | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 5 | Jenkins CLI / Java | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 6 | GitHub Actions Runner | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 7 | Docker Engine / Desktop | Usually requires IT/admin | Daemon, service, driver, protected host setting, or machine-level agent. |
| 8 | Docker Compose | Usually requires IT/admin | Daemon, service, driver, protected host setting, or machine-level agent. |
| 9 | Kubernetes local cluster (kind) | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 10 | kubectl | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 11 | Helm | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 12 | Terraform | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 13 | Ansible | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 14 | AWS Cloud Platform | Not a standalone local install | Operating system, cloud platform, or multi-service stack. |
| 15 | AWS CLI v2 | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 16 | eksctl | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 17 | Nginx | Usually requires IT/admin | Daemon, service, driver, protected host setting, or machine-level agent. |
| 18 | Prometheus | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 19 | Grafana | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 20 | Trivy | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 21 | Argo CD CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 22 | GitLab Runner | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 23 | SonarScanner CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 24 | JFrog CLI (Nexus is a server) | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 25 | AWS ECR | Cloud/cluster permission | Needs AWS IAM or Kubernetes RBAC; not a local executable install. |
| 26 | CloudFormation / cfn-lint | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 27 | OpenTelemetry Python tools | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 28 | ELK Stack | Not a standalone local install | Operating system, cloud platform, or multi-service stack. |
| 29 | Loki logcli | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 30 | HashiCorp Vault CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 31 | Newman (Postman CLI runner) | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 32 | Helm Diff plugin | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 33 | Istioctl | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 34 | Checkov | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 35 | Velero CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 36 | Go | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 37 | Pulumi | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 38 | OpenTofu | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 39 | Cilium CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 40 | Linkerd CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 41 | Falcoctl CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 42 | Kyverno CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 43 | OPA CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 44 | Kafka client (kcat) | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 45 | RabbitMQ management CLI | Often user-local | Can often be placed in a home directory or venv, depending on OS/vendor support and company policy. |
| 46 | Datadog Agent | Usually requires IT/admin | Daemon, service, driver, protected host setting, or machine-level agent. |
| 47 | Dynatrace OneAgent | Usually requires IT/admin | Daemon, service, driver, protected host setting, or machine-level agent. |
| 48 | Crossplane | Cloud/cluster permission | Needs AWS IAM or Kubernetes RBAC; not a local executable install. |
| 49 | Karpenter | Cloud/cluster permission | Needs AWS IAM or Kubernetes RBAC; not a local executable install. |
| 50 | Kubecost | Cloud/cluster permission | Needs AWS IAM or Kubernetes RBAC; not a local executable install. |

**Important:** This is a practical guide, not a guarantee. A vendor installer may require elevation, and corporate controls can block user-local binaries. Request approved deployment rather than bypassing controls.
