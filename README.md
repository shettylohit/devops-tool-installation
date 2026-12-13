# DevOps Tool Installation

A modular, menu-driven toolkit for installing and preparing DevOps tools on Linux hosts.

> **Supported targets:** Ubuntu/Debian and RHEL-family distributions, including Amazon Linux where the vendor package/repository supports that release. Not every upstream project supports every distro release or CPU architecture. Review the script and upstream compatibility matrix before running on production systems.

## Repository layout

```text
devops-tool-installation/
├── install.sh
├── check-installed.sh
├── scripts/
│   ├── common/
│   │   ├── common.sh
│   │   └── install-tool.sh
│   ├── level-1/     # Essential tools
│   ├── level-2/     # Should-know tools
│   └── level-3/     # Advanced/specialist tools
├── docs/
│   ├── cluster-tools.md
│   └── observability-integrations.md
└── README.md
```

## Quick start

```bash
git clone https://github.com/YOUR_USERNAME/devops-tool-installation.git
cd devops-tool-installation
chmod +x install.sh check-installed.sh scripts/level-*/*.sh
./install.sh
```

The manager supports both an interactive menu and direct command-line usage:

```bash
# Interactive menu
./install.sh

# Install an individual tool by its ID
./install.sh docker
./install.sh terraform
./install.sh argocd
./install.sh kafka

# Install an entire learning level
./install.sh --level 1
./install.sh --level 2
./install.sh --level 3

# Check installed command-line tools, list IDs, or view help
./install.sh --check
./install.sh --list
./install.sh --help
```

You can still run an individual script directly if you prefer:

```bash
bash scripts/level-1/docker.sh
bash scripts/level-1/terraform.sh
bash scripts/level-2/argocd.sh
bash scripts/level-3/kafka.sh
```

Run a non-interactive individual install only after reviewing the script:

```bash
ASSUME_YES=1 bash scripts/level-1/docker.sh
```

`ASSUME_YES=1` is used by scripts that need confirmation. It does not make production configuration safe; inspect all changes first.

## Tool coverage

### Level 1 — Essential

Linux checks, Bash, Python, Git, Jenkins, GitHub Actions guidance, Docker, Docker Compose, Kubernetes guidance, kubectl, Helm, Terraform, Ansible, AWS guidance, AWS CLI, eksctl, Nginx, Prometheus, Grafana, Trivy.

### Level 2 — Should know

Argo CD CLI, GitLab CI/CD guidance, SonarQube, Nexus Repository, AWS ECR guidance, CloudFormation guidance, OpenTelemetry Collector, ELK, Loki, Vault guidance, Postman guidance, Helm advanced, Istio CLI, Checkov, Velero CLI.

### Level 3 — Advanced / specialization

Go, Pulumi, OpenTofu, Cilium CLI, Linkerd CLI, Falco, Kyverno CLI, OPA, Kafka, RabbitMQ, Datadog, Dynatrace guidance, Crossplane guidance, Karpenter guidance, Kubecost guidance.

# Tool Coverage

## Level 1 — Essential

| Category | Tools / Technologies |
|---|---|
| Linux & Scripting | Linux checks, Bash, Python |
| Version Control | Git |
| CI/CD | Jenkins, GitHub Actions guidance |
| Containers | Docker, Docker Compose |
| Container Orchestration | Kubernetes guidance, kubectl |
| Kubernetes Package Management | Helm |
| Infrastructure as Code (IaC) | Terraform |
| Configuration Management | Ansible |
| Cloud Platform | AWS guidance, AWS CLI |
| Kubernetes on AWS | eksctl |
| Web Server / Reverse Proxy | Nginx |
| Monitoring & Metrics | Prometheus, Grafana |
| Security & Vulnerability Scanning | Trivy |

## Level 2 — Should Know

| Category | Tools / Technologies |
|---|---|
| GitOps | Argo CD CLI |
| CI/CD | GitLab CI/CD guidance |
| Code Quality | SonarQube |
| Artifact Management | Nexus Repository |
| Container Registry | AWS ECR guidance |
| Infrastructure as Code (IaC) | CloudFormation guidance |
| Observability | OpenTelemetry Collector |
| Logging & Monitoring | ELK, Loki |
| Secrets Management | Vault guidance |
| API Testing | Postman guidance |
| Kubernetes Package Management | Helm advanced |
| Service Mesh | Istio CLI |
| Infrastructure Security | Checkov |
| Backup & Disaster Recovery | Velero CLI |

## Level 3 — Advanced / Specialization

| Category | Tools / Technologies |
|---|---|
| Programming Language | Go |
| Infrastructure as Code (IaC) | Pulumi, OpenTofu |
| Kubernetes Networking | Cilium CLI |
| Service Mesh | Linkerd CLI |
| Runtime Security | Falco |
| Kubernetes Policy Management | Kyverno CLI, OPA |
| Messaging & Streaming | Kafka, RabbitMQ |
| Observability Platforms | Datadog, Dynatrace guidance |
| Kubernetes Infrastructure Management | Crossplane guidance |
| Kubernetes Autoscaling | Karpenter guidance |
| Cloud Cost Management | Kubecost guidance |

You can copy this directly into your .md or README.md file.


## Installation behavior

- Each tool has an individual wrapper script under its level directory.
- Shared OS detection, package helpers, logging and error handling live in `scripts/common/`.
- `install.sh` provides a menu for installing a level or one tool.
- `check-installed.sh` reports locally available command-line tools.
- Docker Compose stacks are written to `/opt/devops-stack/<tool>/compose.yaml`; they are not automatically started.
- Cluster tools install their CLI only unless explicitly documented otherwise.
- Cloud services (AWS ECR, CloudFormation, GitHub Actions, GitLab CI/CD) are managed services, not local daemons. The scripts provide the required client or guidance.

## Important safety notes

1. **Do not install every tool on a small EC2 instance.** Elasticsearch/ELK, SonarQube, Kafka, monitoring stacks and Jenkins can consume substantial CPU, RAM and disk.
2. Review each script before running it. Scripts use `sudo` and may add vendor package repositories or system services.
3. Use a non-production lab host first. Do not run service deployment commands against production clusters without change control.
4. Prefer IAM roles / instance profiles over long-lived AWS access keys.
5. Never commit passwords, API keys, cloud credentials, runner registration tokens, kubeconfigs or private keys.
6. Docker group membership grants root-equivalent privileges.
7. Compose examples are for local labs. Some intentionally simplify authentication or TLS; do not expose them publicly.
8. Pin versions and image tags for reproducible production deployments. `latest` tags are used in selected lab examples.
9. Ubuntu 26.04 and newer RHEL/Amazon Linux releases may not yet be supported by every upstream repository. If a vendor repository has no package for the detected release, stop and use the vendor's supported installation method rather than substituting a different distro repository.

## Tool-specific notes

- **Linux:** Linux is an operating system, not an installable application. The script checks core tools.
- **Bash / Python / Git:** Installed through the system package manager.
- **GitHub Actions / GitLab CI/CD:** Hosted services. Self-hosted runners require a registration step in the respective platform.
- **Kubernetes:** The installer provides kubectl; a cluster is separate (EKS, kind, Minikube, etc.).
- **Docker Compose:** Installed as the Docker Compose v2 plugin; use `docker compose`, not the legacy `docker-compose`.
- **AWS / ECR / CloudFormation:** AWS-managed services; AWS CLI and IAM permissions are required.
- **Argo CD, Istio, Cilium, Linkerd, Kyverno, Crossplane, Karpenter, Kubecost:** CLI installation is separate from deployment into a compatible Kubernetes cluster. See `docs/cluster-tools.md`.
- **Datadog / Dynatrace:** Hosted products requiring tenant credentials and region-specific setup. See `docs/observability-integrations.md`.
- **Vault:** Production Vault requires storage, TLS, unsealing/auto-unseal and access-control design. Follow official Vault documentation.
- **Postman:** Desktop installation is vendor-specific; use the official download page for desktop app.

## Troubleshooting

```bash
cat /etc/os-release
uname -m
command -v apt-get || command -v dnf || command -v yum
sudo systemctl status docker
docker compose version
kubectl version --client
```

For package repository errors, check the vendor's current supported OS matrix and signing-key instructions. Do not disable signature verification to work around repository issues.

## Contributing

- Keep scripts idempotent where possible.
- Add comments, prerequisites, supported architectures and a verification step.
- Avoid hard-coded secrets and unpinned production deployments.
- Test on a disposable VM for each supported OS family before merging.
- Keep cloud-service setup and Kubernetes deployment separate from local CLI installation.

## Disclaimer

This repository is a learning and automation starter kit, not a vendor-supported installer. Upstream URLs, package names, compatibility and release policies can change. Always review upstream documentation before production use.
