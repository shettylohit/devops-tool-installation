# devops-tool-installation

A beginner-friendly, GitHub-ready collection of **50 modular installation scripts** for common DevOps tools, driven by one **numbered menu**. Use it on AWS EC2 instances and other Linux machines to install exactly the tools you need, when you need them.

```text
==================================================
       DevOps Tool Installation Manager
==================================================

 1. Linux
 2. Bash
 ...
50. Kubecost

Your selection: 7,8,15,10,16
```

Type `7,8,15,10,16` and you get Docker, Docker Compose, AWS CLI, kubectl and eksctl - **only** those, in that order. Nothing is installed without your confirmation, and the full list is never installed automatically.

## Contents

- [How it works](#how-it-works)
- [The 50 tools](#the-50-tools)
- [Repository structure](#repository-structure)
- [Supported operating systems](#supported-operating-systems)
- [Prerequisites](#prerequisites)
- [Quick start](#quick-start)
- [No root or cannot run scripts? Copy-paste commands](#no-root-or-cannot-run-scripts-copy-paste-commands)
- [Usage examples](#usage-examples)
- [Choosing versions](#choosing-versions)
- [Checking what is installed](#checking-what-is-installed)
- [Logs](#logs)
- [Security and reliability](#security-and-reliability)
- [Tools that need credentials, clusters or external services](#tools-that-need-credentials-clusters-or-external-services)
- [Troubleshooting](#troubleshooting)
- [Testing](#testing)
- [Contributing a new tool](#contributing-a-new-tool)
- [License](#license)

## How it works

1. `./install.sh` shows the numbered menu (1-50). The numbers are defined once in `lib/tools.sh` and are the same in the menu, in this README and in the file names (`scripts/07-docker.sh` is tool 7).
2. You enter one or more numbers separated by commas. Invalid entries are rejected; duplicates are ignored with a notice.
3. A confirmation screen lists the selected tools, what each will change and whether it is already installed. You must answer `y`.
4. Each selected tool's script runs on its own. **If one fails, the others still run**, and a summary at the end shows *Installed / Skipped / Not supported / Needs input / Failed* with the version of each tool.

Every script follows the same flow (implemented in `lib/common.sh`): detect OS and CPU, skip if the tool is already installed, check prerequisites, install, **verify** that the tool is really there, and print its **version**.

## The 50 tools

| # | Tool | What gets installed | Version override |
|---|------|---------------------|------------------|
| 1 | Linux | Core admin utilities (curl, wget, vim, jq, unzip, zip, tmux, rsync, tree, lsof, net-tools, DNS tools) | – |
| 2 | Bash | bash-completion (Bash itself is preinstalled; it is only upgraded with --force) | – |
| 3 | Python | Python 3 + pip + venv from your distribution's repositories | `PYTHON_VERSION` |
| 4 | Git | Git from your distribution's repositories | – |
| 5 | Jenkins | Jenkins LTS from the official repo + Java 21; enables and starts the service (port 8080) | `JENKINS_VERSION` |
| 6 | GitHub Actions | Self-hosted runner downloaded to ~/actions-runner (checksum verified, NOT registered) | `RUNNER_VERSION` |
| 7 | Docker | Docker Engine (official repo; Amazon's package on Amazon Linux); starts the service, adds you to the docker group | `DOCKER_VERSION` |
| 8 | Docker Compose | Docker Compose v2 plugin (checksum verified) | `COMPOSE_VERSION` |
| 9 | Kubernetes | kubeadm, kubelet and kubectl from pkgs.k8s.io (no cluster is created) | `KUBERNETES_VERSION` |
| 10 | kubectl | kubectl binary from dl.k8s.io (checksum verified) | `KUBECTL_VERSION` |
| 11 | Helm | Helm binary from get.helm.sh (checksum verified) | `HELM_VERSION` |
| 12 | Terraform | Terraform from the official HashiCorp repo | `TERRAFORM_VERSION` |
| 13 | Ansible | Ansible from PyPI in its own virtual environment (/opt/ansible) | `ANSIBLE_VERSION` |
| 14 | AWS | AWS CLI v2 + Session Manager plugin (command-line tooling for AWS) | `AWSCLI_VERSION` |
| 15 | AWS CLI | AWS CLI v2 using AWS's official installer | `AWSCLI_VERSION` |
| 16 | eksctl | eksctl binary from GitHub releases (checksum verified) | `EKSCTL_VERSION` |
| 17 | Nginx | Nginx from your distribution's repositories; enables and starts the service | – |
| 18 | Prometheus | Prometheus + promtool, system user and systemd service on 127.0.0.1:9090 | `PROMETHEUS_VERSION` |
| 19 | Grafana | Grafana OSS from the official repo; enables and starts the service (port 3000) | `GRAFANA_VERSION` |
| 20 | Trivy | Trivy scanner binary (checksum verified) | `TRIVY_VERSION` |
| 21 | Argo CD | argocd CLI (checksum verified; the Argo CD server is not deployed) | `ARGOCD_VERSION` |
| 22 | GitLab CI/CD | GitLab Runner from GitLab's official repo (NOT registered) | `GITLAB_RUNNER_VERSION` |
| 23 | SonarQube | SonarScanner CLI (the SonarQube server is not installed) | `SONAR_SCANNER_VERSION` |
| 24 | Nexus/JFrog | JFrog CLI (jf); the Nexus server is not installed | `JFROG_CLI_VERSION` |
| 25 | AWS ECR | AWS CLI v2 + Amazon ECR Docker credential helper | `ECR_HELPER_VERSION` |
| 26 | CloudFormation | AWS CLI v2 (aws cloudformation) + cfn-lint | `CFN_LINT_VERSION` |
| 27 | OpenTelemetry | OpenTelemetry Collector (contrib) package; enables and starts the service | `OTELCOL_VERSION` |
| 28 | ELK Stack | Elasticsearch, Logstash and Kibana from the Elastic repo (installed, NOT started) | `ELK_VERSION` |
| 29 | Loki | Grafana Loki from the Grafana repo; enables and starts the service (port 3100) | `LOKI_VERSION` |
| 30 | Vault | HashiCorp Vault from the official repo (installed, NOT started) | `VAULT_VERSION` |
| 31 | Postman | Postman CLI via Postman's official installer (the desktop app is a GUI) | – |
| 32 | Advanced Helm | Helm + Helmfile + kubeconform + helm-diff plugin | `HELMFILE_VERSION` |
| 33 | Istio | istioctl (checksum verified; nothing is deployed to a cluster) | `ISTIO_VERSION` |
| 34 | Checkov | Checkov from PyPI in its own virtual environment (/opt/checkov) | `CHECKOV_VERSION` |
| 35 | Velero | velero CLI (checksum verified) | `VELERO_VERSION` |
| 36 | Go | Go toolchain from go.dev into /usr/local/go (checksum verified) | `GO_VERSION` |
| 37 | Pulumi | Pulumi CLI (checksum verified) | `PULUMI_VERSION` |
| 38 | OpenTofu | tofu binary (checksum verified) | `OPENTOFU_VERSION` |
| 39 | Cilium | cilium CLI (checksum verified) | `CILIUM_CLI_VERSION` |
| 40 | Linkerd | linkerd CLI from the GitHub releases | `LINKERD_VERSION` |
| 41 | Falco | Falco from the official repo using the modern eBPF driver (installed, NOT started) | `FALCO_VERSION` |
| 42 | Kyverno | kyverno CLI (checksum verified) | `KYVERNO_VERSION` |
| 43 | OPA | Open Policy Agent binary (checksum verified) | `OPA_VERSION` |
| 44 | Kafka | Apache Kafka (checksum verified) in /opt/kafka + Java 17; no service is configured | `KAFKA_VERSION` |
| 45 | RabbitMQ | RabbitMQ server + Erlang; enables and starts the service | `RABBITMQ_VERSION` |
| 46 | Datadog | Datadog Agent via Datadog's official installer (needs your DD_API_KEY) | `DD_AGENT_MINOR_VERSION` |
| 47 | Dynatrace | Monaco CLI (+ OneAgent only if DT_ENV_URL and DT_PAAS_TOKEN are set) | `MONACO_VERSION` |
| 48 | Crossplane | crossplane CLI via Crossplane's official installer | `CROSSPLANE_VERSION` |
| 49 | Karpenter | Prerequisite CLIs (aws, kubectl, eksctl, helm); Karpenter itself runs inside EKS | `KARPENTER_VERSION` |
| 50 | Kubecost | Helm + kubectl + the kubectl-cost plugin (Kubecost itself runs inside a cluster) | `KUBECTL_COST_VERSION` |

Honest scope notes:

- **Linux (1)** and **AWS (14)** are not single programs. Option 1 installs core Linux utilities; option 14 installs AWS CLI v2 plus the Session Manager plugin.
- **SonarQube (23)**, **Nexus/JFrog (24)** and **Kubecost (50)** are servers/cluster workloads. Only their client tools are installed (SonarScanner, JFrog CLI, kubectl-cost + Helm). **Karpenter (49)** has no host program: the script installs its prerequisite CLIs and checks that the official chart is reachable.
- **GitHub Actions (6)** and **GitLab CI/CD (22)** install the **runners** (they are not registered for you).
- Tools that run inside a cluster (Argo CD, Istio, Velero, Cilium, Linkerd, Kyverno, Crossplane, ...) install their **CLI/client only**. No cluster is created or modified.

## Repository structure

```text
devops-tool-installation/
├── install.sh                 # the numbered menu (start here)
├── README.md
├── LICENSE                    # MIT
├── .gitignore
├── scripts/
│   ├── 01-linux.sh            # one script per tool, numbered like the menu
│   ├── 02-bash.sh
│   ├── ...
│   └── 50-kubecost.sh
├── lib/
│   ├── common.sh              # shared flow: packages, repos, downloads, services, tool_main
│   ├── os-detection.sh        # distribution / package manager / CPU detection
│   ├── logging.sh             # console + timestamped log file, secret masking
│   ├── verification.sh        # SHA-256/512 checks, version helpers
│   ├── repos.sh               # vendor repos shared by several tools (HashiCorp, Grafana)
│   └── tools.sh               # THE list of 50 tools (single source of truth)
├── installation-commands/     # copy-paste commands for all 50 tools (no root, no scripts needed)
│   ├── README.md              # how to use it + status table
│   ├── 00-common-helpers.md   # paste once per terminal
│   └── 01-linux.md ... 50-kubecost.md
├── logs/                      # timestamped install logs (git-ignored)
├── docs/
│   ├── prerequisites.md
│   ├── supported-operating-systems.md
│   └── troubleshooting.md
└── tests/
    └── validate.sh            # safe self-test (installs nothing)
```

## Supported operating systems

Ubuntu 20.04+, Debian 11+, Amazon Linux 2023, Amazon Linux 2, RHEL 8+, Rocky Linux 8+, AlmaLinux 8+ on **x86_64** and **aarch64/arm64**. Details and per-tool limits: [docs/supported-operating-systems.md](docs/supported-operating-systems.md).

> The scripts follow each vendor's official instructions, but they have **not** been tested on every distribution/version/architecture. Try them on a disposable instance first. If a tool cannot work on your OS, the script says so and exits without running an incompatible command.

## Prerequisites

- A supported Linux distribution, Bash 4+, and a user with `sudo` (or root).
- Outbound HTTPS access (vendor sites, package repositories, GitHub).
- Tools that need cloud accounts, tokens, clusters or lots of RAM: see [Tools that need credentials...](#tools-that-need-credentials-clusters-or-external-services) and [docs/prerequisites.md](docs/prerequisites.md).

## Quick start

Run everything as your **normal user** (for example `ubuntu` on EC2) - **not** as root and not inside `sudo -i`. The installer asks for `sudo` only for the steps that need it.

```bash
git clone <YOUR_REPOSITORY_URL>      # as your normal user, NOT under sudo
cd devops-tool-installation

chmod +x install.sh scripts/*.sh tests/*.sh
./install.sh
```

**Good to know**

- If you see `Permission denied` for `./install.sh`, the executable bit was lost (this happens when files are uploaded through the GitHub web page or a ZIP). Either run `chmod +x install.sh`, or simply start it with `bash install.sh` - the tool scripts are always started with `bash`, so they do not need the bit. To keep the bit in Git: `git update-index --chmod=+x install.sh scripts/*.sh tests/*.sh`.
- If you cloned as root (`sudo -i` / `sudo git clone`), the folder belongs to root and a normal user cannot `chmod` it. Fix with `sudo chown -R "$USER:$USER" devops-tool-installation`, or clone again as your normal user.
- Running `sudo ./install.sh` also works: per-user items (such as the GitHub Actions runner) are placed in the home directory of the user who typed `sudo`.
- Your user must be allowed to use `sudo` (the `ubuntu` user on EC2 is). If you redirect the output to a file (`> log.txt`), run `sudo -v` first so you can type the sudo password.
- The log file in `logs/` records every command; the summary at the end of a run lists the **reason** for each tool that failed.

## No root or cannot run scripts? Copy-paste commands

On a locked-down machine (for example a corporate laptop) where you cannot become root and cannot run script files, use the **[`installation-commands/`](installation-commands/README.md)** folder instead. It has one Markdown file per tool (`01-linux.md` ... `50-kubecost.md`, same numbers as the menu) with commands you paste into a terminal:

- everything installs under your **home directory** (`~/.local/bin`, `~/opt`) - no `sudo`;
- downloads are HTTPS-only and **checksum-verified** where the vendor publishes a checksum;
- tools that truly need an administrator (Docker daemon, Kubernetes node, Falco, Datadog agent, Dynatrace OneAgent) are marked, with what you *can* do without root and the exact commands to hand to an administrator;
- start with [`00-common-helpers.md`](installation-commands/00-common-helpers.md) (paste once per terminal), then open the tool you need.

The scripts and `install.sh` above are unchanged; the folder is an alternative for restricted machines.

## Usage examples

**Install one tool** (Docker):

```text
Your selection: 7
```

**Install several tools** (Docker and Docker Compose):

```text
Your selection: 7,8
```

**Docker, Docker Compose, AWS CLI, kubectl and eksctl:**

```text
Your selection: 7,8,15,10,16
```

Spaces are tolerated (`7, 8`), duplicates are ignored (`7,7,8` -> 7 and 8) and anything outside 1-50 is rejected so you can retry. Type `q` to quit.

**Command-line options**

```bash
./install.sh --help            # usage
./install.sh --list            # print the 1-50 list and exit
./install.sh --check           # installed? + version, for all 50 tools
./install.sh --check 7,8       # ... only for the given tools
./install.sh --select 7,8,10   # skip the menu (still asks for confirmation)
./install.sh --select 7 --yes  # no confirmation question (e.g. for automation)
./install.sh --select 7 --dry-run   # show what would run, install nothing
./install.sh --select 7 --force     # reinstall even if already installed
```

You can also run a single script directly: `bash scripts/07-docker.sh` (add `--help`, `--check` or `--force`).

## Choosing versions

By default the **latest stable** version is installed. Most tools accept a version variable (the "Version override" column above):

```bash
TERRAFORM_VERSION=1.9.8 ./install.sh --select 12
HELM_VERSION=3.16.3 KUBECTL_VERSION=1.30.5 ./install.sh --select 10,11
```

- For tools downloaded as binaries (kubectl, Helm, eksctl, ...) the version is exact.
- For tools installed from a package repository (Terraform, Vault, Grafana, Jenkins, ...) the value is matched as a version **prefix**.
- Helm: the default is the newest stable release, which may be Helm 4. To stay on Helm 3 use `HELM_VERSION=3.x.y`.
- Tools taken from your distribution's repositories (Git, Nginx, Bash, Python) use whatever version your OS provides; a variable is ignored with a warning (Python accepts `PYTHON_VERSION=3.11` if your OS packages it).

Other switches: `FORCE_REINSTALL=1`, `ALLOW_UNSUPPORTED_OS=1` (try an unlisted distro at your own risk), `STRICT_VERIFY=1` (fail when a vendor publishes no checksum), `ALLOW_UNVERIFIED=1` (do **not** use unless you understand the risk).

## Checking what is installed

```bash
./install.sh --check
```

```text
==================================================
 Installed tools
==================================================
  7. Docker           installed: Docker version 27.3.1, build ce12230
  8. Docker Compose   not installed
...
```

## Logs

Every run of `install.sh` writes one timestamped log to `logs/` (for example `logs/install-20260101-120000.log`); scripts run directly write `logs/<NN>-<tool>-<timestamp>.log`. Logs contain every command and its output with obvious secrets (passwords, tokens, API keys) masked, and are created with permission `600`.

```bash
ls -t logs | head -1                     # newest log
less "logs/$(ls -t logs | head -1)"      # read it
```

## Security and reliability

- **Official sources only:** vendor package repositories (apt/yum, GPG-signed), vendor installers, or binaries from the vendor's release pages.
- **Checksums:** binary downloads are verified with the SHA-256 the vendor publishes. A mismatch aborts the installation of that tool. Where a vendor publishes no checksum (for example AWS CLI v2, the Session Manager plugin, and a few others) the script says so with a warning and relies on HTTPS. Downloads are HTTPS-only (TLS 1.2+).
- **Vendor installer scripts** (GitLab, Datadog, Postman, Crossplane, Dynatrace) are downloaded to a temporary file and then run - never piped straight into a shell.
- **Repository changes are announced** in each script's header and while it runs: keys go to `/etc/apt/keyrings` and are bound to their repository with `signed-by`, never into the global keyring.
- **Existing configuration is protected:** config files are only replaced after a timestamped backup in `/var/backups/devops-tool-installation/`; for Prometheus' `prometheus.yml` and similar, an existing file is never touched.
- **No secrets stored:** the scripts contain no credentials. Datadog/Dynatrace keys are read from environment variables (or a hidden prompt), passed through the environment (not the command line) and masked in logs. Tokens for runners are yours to enter.
- **Safe defaults:** Prometheus listens on `127.0.0.1` only; services that need deliberate configuration (Vault, ELK, Falco, Kafka) are installed but not started; adding your user to the `docker` group (root-equivalent) is announced and can be disabled with `DOCKER_ADD_USER=0`.
- **Safe to re-run:** installed tools are detected and skipped.
- **Failures are never silent:** each script stops on the first failed step, prints what failed, and exits non-zero; `install.sh` continues with the remaining tools and lists failures in the summary.

## Tools that need credentials, clusters or external services

| Situation | Tools | What the script does |
|---|---|---|
| Needs a **cloud account / credentials** | 14, 15, 16, 25, 26, 49 | installs the CLI; you supply credentials (prefer an IAM role on EC2) |
| Needs a **vendor key** | 46 Datadog (`DD_API_KEY`), 47 Dynatrace OneAgent (`DT_ENV_URL`, `DT_PAAS_TOKEN`) | Datadog stops with "prerequisite missing" without a key; Dynatrace still installs the Monaco CLI |
| Needs a **Kubernetes cluster** | 21, 32, 33, 35, 39, 40, 42, 48, 49, 50 | installs the **client only**; nothing is deployed into a cluster |
| Needs a **registration token** | 6 GitHub runner, 22 GitLab Runner | installs the runner, prints the registration command |
| Needs **server setup** by you | 9 Kubernetes (`kubeadm init`), 28 ELK, 30 Vault, 41 Falco, 44 Kafka | installs software, prints the next steps, does not start/configure it |

The installer never claims that a production deployment has been done: it tells you exactly what was installed and what is left to do.

## Troubleshooting

Short version: read the newest file in `logs/`. A table of symptoms and fixes is in [docs/troubleshooting.md](docs/troubleshooting.md). Common ones:

- `NOT SUPPORTED ...` - the OS/CPU is not on the list for that tool (message says why).
- `docker: permission denied` right after installing Docker - log out and in again (group membership).
- `Could not determine the latest ... version` - GitHub is unreachable or rate limiting; set the version variable.
- Exit status of `install.sh` is non-zero if any selected tool failed.

## Testing

```bash
./tests/validate.sh
```

Checks (without installing anything): all 50 scripts exist and match the menu, `bash -n` on every shell file, executable bits, `--help`/`--list`/`--check`, invalid and duplicate input, that only selected tools run (using stub scripts), failure isolation, and README/registry consistency. This validates the packaging and menu logic; it does **not** prove that every vendor download works on every OS.

## Contributing a new tool

1. Add one line to `TOOL_REGISTRY` in `lib/tools.sh` (use the next free number - never renumber).
2. Copy any script in `scripts/` to `NN-slug.sh`, set `TOOL_NUM`/`TOOL_NAME`, and implement `tool_version` (print the version, fail if absent) and `tool_install`.
3. Add the row to the table above and run `./tests/validate.sh`.

## License

MIT - see [LICENSE](LICENSE). Replace `<YOUR NAME>` in the license file with your name before publishing.
