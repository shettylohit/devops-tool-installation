# DevOps Tool Installation Manager

A modular, numbered-menu repository for installing or preparing 50 commonly used DevOps tools on Linux hosts, including AWS EC2. Select only the tools you need; the installer never installs all tools automatically.

> **Important scope note:** This project uses a CLI/client-first approach. Some entries are operating-system capabilities, cloud services, or Kubernetes control-plane products rather than host CLI packages. Their scripts verify prerequisites, install the appropriate client where one exists, and clearly explain what remains external. They do not claim to deploy production infrastructure.

## Features

- Interactive menu with stable numbering from 1 to 50.
- Comma-separated selections, duplicate removal, validation and confirmation.
- `--help`, `--list`, `--check`, `--select` and `--dry-run`.
- One executable script per menu item, backed by shared functions.
- Ubuntu, Debian, Amazon Linux 2023/2, RHEL-family support where package/vendor support permits.
- x86_64 and ARM64-aware downloads where upstream publishes both.
- Configurable versions through environment variables for supported binaries.
- Timestamped logs in `logs/`; failures do not prevent later selected tools from being attempted.
- Version/status output after installation routines.

## Tool catalogue

1. **Linux** — `linux`
2. **Bash** — `bash`
3. **Python** — `python`
4. **Git** — `git`
5. **Jenkins** — `jenkins`
6. **GitHub Actions** — `github-actions`
7. **Docker** — `docker`
8. **Docker Compose** — `docker-compose`
9. **Kubernetes** — `kubernetes`
10. **kubectl** — `kubectl`
11. **Helm** — `helm`
12. **Terraform** — `terraform`
13. **Ansible** — `ansible`
14. **AWS** — `aws`
15. **AWS CLI** — `aws-cli`
16. **eksctl** — `eksctl`
17. **Nginx** — `nginx`
18. **Prometheus** — `prometheus`
19. **Grafana** — `grafana`
20. **Trivy** — `trivy`
21. **Argo CD** — `argo-cd`
22. **GitLab CI/CD** — `gitlab-ci-cd`
23. **SonarQube** — `sonarqube`
24. **Nexus/JFrog** — `nexus-jfrog`
25. **AWS ECR** — `aws-ecr`
26. **CloudFormation** — `cloudformation`
27. **OpenTelemetry** — `opentelemetry`
28. **ELK Stack** — `elk-stack`
29. **Loki** — `loki`
30. **Vault** — `vault`
31. **Postman** — `postman`
32. **Advanced Helm** — `advanced-helm`
33. **Istio** — `istio`
34. **Checkov** — `checkov`
35. **Velero** — `velero`
36. **Go** — `go`
37. **Pulumi** — `pulumi`
38. **OpenTofu** — `opentofu`
39. **Cilium** — `cilium`
40. **Linkerd** — `linkerd`
41. **Falco** — `falco`
42. **Kyverno** — `kyverno`
43. **OPA** — `opa`
44. **Kafka** — `kafka`
45. **RabbitMQ** — `rabbitmq`
46. **Datadog** — `datadog`
47. **Dynatrace** — `dynatrace`
48. **Crossplane** — `crossplane`
49. **Karpenter** — `karpenter`
50. **Kubecost** — `kubecost`

## Requirements

- Linux host with Bash 4+ and `systemd` for automatic service startup where a service is installed.
- `curl` or `wget`, `tar`, `gzip`, `unzip` and Python 3 may be installed automatically when needed. On APT-based systems, the installer refreshes package metadata once per batch before installing packages.
- Internet access to official distribution/vendor repositories.
- `sudo` or root for system packages, `/usr/local/bin`, repository configuration and services.
- x86_64 or ARM64/Graviton. A particular vendor asset may not support both.
- Some actions require an existing Docker daemon, Kubernetes context, AWS account, vendor tenant or credential. These are called out by the relevant script.

## Quick start

```bash
git clone <YOUR_REPOSITORY_URL>
cd devops-tool-installation
bash install.sh
```

Enter one or more numbers, separated by commas. Confirm the selection before installation.

### Examples

Install Docker only:

```bash
bash install.sh
# enter: 7
```

Install Docker and Compose:

```bash
bash install.sh
# enter: 7,8
```

Install Docker, Compose, AWS CLI, kubectl and eksctl:

```bash
bash install.sh
# enter: 7,8,15,10,16
```

Non-interactive selection (confirmation remains enabled):

```bash
bash install.sh --select 7,8,15,10,16
```

Preview commands without changing the machine:

```bash
bash install.sh --select 7,8 --dry-run
```

Other commands:

```bash
bash install.sh --help
bash install.sh --list
bash install.sh --check
```

## Version overrides

The default is the latest stable version exposed by the upstream release endpoint or vendor installer. Set a tool-specific variable before running the menu to pin a version. Examples:

```bash
export TERRAFORM_VERSION=1.9.8
export HELM_VERSION=v3.16.4
export KUBECTL_VERSION=v1.31.0
bash install.sh --select 11,12,10
```

Supported overrides are implemented per script and include `PYTHON_VERSION`, `HELM_VERSION`, `TERRAFORM_VERSION`, `KUBECTL_VERSION`, `EKSCTL_VERSION`, `PROMETHEUS_VERSION`, `GRAFANA_VERSION` (pair a pinned version with `GRAFANA_BUILD`), `TRIVY_VERSION`, `ARGOCD_VERSION`, `SONAR_SCANNER_VERSION`, `LOKI_VERSION`, `VAULT_VERSION`, `ISTIO_VERSION`, `VELERO_VERSION`, `GO_VERSION`, `OPENTOFU_VERSION`, `CILIUM_CLI_VERSION`, `KYVERNO_VERSION`, `OPA_VERSION`, `GITHUB_RUNNER_VERSION`, and related variables. AWS CLI v2 currently uses AWS's current v2 installer bundle; `AWS_CLI_VERSION` is informational and does not select an archived release.

## Services and status

Services installed by package managers (for example Docker, Nginx and GitLab Runner) are enabled and started automatically when systemd is available. CLI-only tools do not create a background service. The script reports command/version and service status where applicable. Running as a non-root user requires `sudo` for system changes.

Docker group membership is deliberately not changed automatically: membership in the `docker` group is effectively root-level access. Review your security requirements before adding users.

## Cloud, cluster and vendor prerequisites

- **AWS / ECR / CloudFormation / eksctl:** AWS account, IAM permissions and `aws configure` or environment/role-based credentials. Never put credentials in this repository.
- **Kubernetes ecosystem:** kubectl needs a cluster context; Argo CD, Istio, Cilium, Linkerd, Kyverno, Velero, Crossplane, Karpenter and Kubecost components require compatible clusters and often cloud-specific IAM/storage configuration. This CLI-first repository does not silently modify a cluster.
- **GitHub Actions runner:** runner binaries are prepared locally; register with a short-lived repository/organization token using GitHub's official workflow.
- **GitLab Runner:** service is installed/started; register it to a project/group separately.
- **Datadog:** provide `DD_API_KEY` and optionally `DD_SITE` in the environment. Do not paste keys into scripts or command history.
- **Dynatrace:** provide tenant-specific `DT_API_URL` and `DT_PAAS_TOKEN` in the environment.
- **Jenkins / SonarQube / Nexus / ELK / Kafka / RabbitMQ:** this repository installs clients or supporting CLI tooling where available, not the full server stack.
- **Vault:** installs the CLI only; initialization, unsealing, storage and TLS configuration are operational tasks.

## Repository layout

```text
devops-tool-installation/
├── install.sh
├── README.md
├── LICENSE
├── .gitignore
├── scripts/                 # 50 numbered executable entry points
├── lib/common.sh            # OS detection, logging, package helpers and installers
├── docs/
│   ├── prerequisites.md
│   ├── supported-operating-systems.md
│   └── troubleshooting.md
└── logs/                    # Timestamped logs; ignored by Git
```

## Logs and troubleshooting

Each run creates `logs/install-YYYYMMDD-HHMMSS.log`. Check the most recent log after a failure:

```bash
ls -lt logs/
tail -n 100 logs/install-*.log
```

See [troubleshooting](docs/troubleshooting.md), [prerequisites](docs/prerequisites.md), and [OS support](docs/supported-operating-systems.md).

## Safety and limitations

- Review scripts before running them on production hosts.
- Vendor repository setup can modify apt/dnf/yum repository configuration.
- Downloads use HTTPS and official upstream release endpoints where practical. Release checksum/signature verification is not uniformly exposed by all upstreams; the scripts do not claim cryptographic verification where unavailable.
- Latest release asset naming can change upstream. Pin a tested version when reproducibility matters.
- Amazon Linux 2 is in maintenance mode and newer vendor packages may no longer support it.
- No credentials are hardcoded; secrets are not intentionally written to logs.
- This project has been syntax- and menu-validated in the build environment, not tested on every listed Linux distribution or architecture.

## License

MIT. See [LICENSE](LICENSE).


## Notes about client-only tools

- Jenkins option 5 installs a Java runtime. The Jenkins CLI JAR is downloaded from the Jenkins controller itself, so set `JENKINS_URL` before rerunning option 5 if you already have a controller.
- GitHub Actions option 6 installs runner files only; registration requires a short-lived token from GitHub and is deliberately not automated.
- CloudFormation (`cfn-lint`), Checkov, and OpenTelemetry Python packages use isolated virtual environments under `~/.local/share/devops-tool-installation/venvs/`; they do not use system `pip` and do not bypass Ubuntu's externally-managed-environment protection.
- Postman option 31 installs Newman (the CLI test runner), not the Postman desktop application, using a user-owned npm prefix under `~/.local`.
- Loki option 29 installs `logcli`, the Loki client. It does not install a Loki server.
- Falco option 41 installs `falcoctl`, the Falco ecosystem CLI. It does not install the Falco runtime daemon or kernel driver.
- Grafana option 19 installs the Grafana server binary only; it does not configure a server or enable a service.
- A successful menu result means the requested CLI/binary check passed or the option completed its documented prerequisite-only workflow. Review warnings for tools that require a separate controller, cluster, credentials, or service configuration.
