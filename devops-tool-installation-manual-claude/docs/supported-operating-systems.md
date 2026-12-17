# Supported operating systems

The scripts are **written for** these distributions and are selected by OS detection (`/etc/os-release`):

| Distribution | Versions the installer accepts | Package manager |
|---|---|---|
| Ubuntu | 20.04 and newer (a full run on Ubuntu 26.04 LTS has been done - see below) | apt |
| Debian | 11 and newer | apt |
| Amazon Linux 2023 | 2023 | dnf |
| Amazon Linux 2 | 2 | yum |
| Red Hat Enterprise Linux | 8 and newer | dnf |
| Rocky Linux | 8 and newer | dnf |
| AlmaLinux | 8 and newer | dnf |

CPU architectures: **x86_64** and **aarch64 / arm64** (for example Graviton EC2 instances). Anything else is rejected with a message.

> **Honesty note.** The code paths for these distributions follow each vendor's own documentation, but this project has **not** been run on every distribution, version and architecture. The author of the repository packaging verified syntax, menu logic and input handling; actual installations depend on vendor repositories and networks. Test on a disposable instance first and use the logs (`logs/`) when something fails.

Other distributions (Fedora, CentOS Stream, Linux Mint, SUSE, ...) are refused unless you set `ALLOW_UNSUPPORTED_OS=1`, which is "try anyway, at your own risk".

## Known limits per tool (the scripts print these as clear messages)

| Tool | Limitation |
|---|---|
| 5 Jenkins | needs Java 17+: not available on Debian 11 and Amazon Linux 2 may lack a suitable package |
| 7 Docker | Amazon Linux uses Amazon's `docker` package (no Compose/Buildx plugin); Rocky/Alma use Docker's `centos` repository, which is Docker's documented path for CentOS, not an explicit Rocky/Alma statement |
| 9 Kubernetes | Amazon Linux 2 is best effort |
| 13 Ansible, 26 CloudFormation, 34 Checkov | need Python 3.10 / 3.9 / 3.9. Ubuntu 20.04, Debian 11 and Amazon Linux 2 have no suitable Python in their repositories for Ansible and the script stops with a message |
| 28 ELK | memory warning below ~4 GB RAM |
| 41 Falco | needs kernel 5.8+ with BTF; refused on Ubuntu 20.04 and typically Amazon Linux 2. RPM packages may need EPEL (`dkms`) |
| 44 Kafka | needs Java 17 (not available on Debian 11) |
| 45 RabbitMQ | Debian/Ubuntu: distro package; RHEL-family: RabbitMQ team repos for 8/9; Amazon Linux 2023: el/9 packages, best effort/untested; Amazon Linux 2: not supported |
| 46 Datadog, 22 GitLab Runner | use the vendors' own repository scripts, so exact OS coverage is decided by the vendor |

Run `./install.sh --check` any time to see what is installed.

## What has actually been exercised

Honest status of this repository at packaging time:

| Area | Verified how |
|---|---|
| Menu, option parsing, input validation, duplicates, confirmation, failure isolation, summary | `tests/validate.sh` (stub scripts) |
| OS/version detection matrix for all 7 distributions (supported and unsupported versions) | simulated `os-release` values |
| Real installs with SHA-256 verification | run on **Ubuntu 24.04 x86_64** (no systemd): Bash, Linux utilities, eksctl, Prometheus, OPA, Trivy, Argo CD, Istio, Velero, Pulumi, OpenTofu, Cilium, Kyverno, Linkerd, GitHub Actions runner, Monaco, Checkov, Nginx |
| Not run | the dnf/yum code paths (Amazon Linux, RHEL, Rocky, Alma), arm64, systemd service start-up, and every vendor-hosted download that the build environment could not reach (Docker/Jenkins/Terraform/Grafana/Elastic/Falco/RabbitMQ repositories, AWS CLI, kubectl, Helm, Go, Kafka, Datadog, ...) |

A complete 50-tool run on **Ubuntu 26.04.1 LTS (EC2)** found and led to fixes for: the rotated Jenkins signing key (now 2026), a broken repository poisoning later apt steps (broken repos are now rolled back), the GitHub Actions runner under `sudo`, the OpenTelemetry and SonarScanner checks, helm-diff on Helm 4 (now installed from its checksum-verified release tarball), and Crossplane version detection. Tools whose vendor repositories already published `resolute` packages (Docker, Kubernetes, HashiCorp, Grafana, Elastic, Falco) reached those repositories correctly.

Please report anything that fails on your distribution together with the log file.
