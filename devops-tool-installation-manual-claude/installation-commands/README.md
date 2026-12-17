# installation-commands

Copy-and-paste commands for all 50 tools, for machines where you **cannot become root and cannot run scripts** (for example a locked-down corporate laptop or server). The scripts in `scripts/` and the menu in `install.sh` are not needed here and are not changed.

**The rules of this folder**

- No `sudo`, no root, no script files to run: you paste commands into a terminal.
- Everything is installed under **your home directory**: programs in `~/.local/bin`, bigger packages in `~/opt`.
- Downloads use HTTPS only and are **checked against the vendor's published SHA-256** wherever one exists. If a vendor publishes none, the command says so.
- Tools that truly need an administrator (Docker daemon, Kubernetes node, Falco, Datadog agent, Dynatrace OneAgent) are marked **No** below. For those you get what *can* be done without root, plus the exact commands to hand to an administrator.

## How to use it (3 steps)

1. Open a `bash` terminal.
2. Open **[00-common-helpers.md](00-common-helpers.md)** and paste its block **once** (it defines helper functions only).
3. Open the file of the tool you want, e.g. **[16-eksctl.md](16-eksctl.md)**, paste the **Install** block, then the **Verify** block.

Install blocks are wrapped in `( ... )`, so a failing step stops that block without closing your terminal. Every block that installs a program has a line like `VER=""` - leave it empty for the latest version, or type a version (for example `VER=0.200.0`) to pin it.

## Proxy and certificates (company networks)

```bash
export https_proxy="http://proxy.example.com:3128"  http_proxy="$https_proxy"   # your company proxy
export NO_PROXY="localhost,127.0.0.1"
# if your company inspects TLS, point tools at the company CA bundle:
export SSL_CERT_FILE=/path/to/company-ca.pem CURL_CA_BUNDLE=/path/to/company-ca.pem
```

## If something does not work

| Problem | What to do |
|---|---|
| `Permission denied` when running a program from your home directory | your administrator may have mounted the home/tmp directory `noexec`; try another location you are allowed to execute from, or ask |
| `command not found` after installing | run `export PATH="$HOME/.local/bin:$PATH"` (or paste the helpers again) |
| `Download failed` / timeouts | proxy or firewall: see the proxy block above, and check the vendor host is allowed |
| `CHECKSUM MISMATCH` | nothing was installed; retry once, then stop and report it - do not work around it |
| No `curl`? | use `wget -qO- URL` instead of `curl -fsSL URL` in the helper `dl`/`dlt` functions, or ask for `curl` |
| `unzip` missing | the helpers fall back to `bsdtar` or Python automatically |

## The 50 tools

Admin = does it need administrator rights? Status = was it executed in a no-root test environment while preparing this folder (**29** fully tested, **1** partly tested, **20** not run here because the vendor download site was unreachable from the build environment - their commands use the same vendor download locations as the scripts in `scripts/`).

| # | Tool | Admin needed | Status |
|---|------|--------------|--------|
| 1 | [Linux](01-linux.md) | ⚠️ Partly | ✅ |
| 2 | [Bash](02-bash.md) | ⚠️ Partly | ✅ |
| 3 | [Python](03-python.md) | ✅ No | ✅ |
| 4 | [Git](04-git.md) | ⚠️ Partly | ✅ |
| 5 | [Jenkins](05-jenkins.md) | ⚠️ Partly | ⚠️ not run here |
| 6 | [GitHub Actions](06-github-actions.md) | ✅ No | ✅ |
| 7 | [Docker](07-docker.md) | ❌ Yes | ⚠️ not run here |
| 8 | [Docker Compose](08-docker-compose.md) | ✅ No | ✅ |
| 9 | [Kubernetes](09-kubernetes.md) | ❌ Yes | ⚠️ not run here |
| 10 | [kubectl](10-kubectl.md) | ✅ No | ⚠️ not run here |
| 11 | [Helm](11-helm.md) | ✅ No | ⚠️ not run here |
| 12 | [Terraform](12-terraform.md) | ✅ No | ⚠️ not run here |
| 13 | [Ansible](13-ansible.md) | ✅ No | ✅ |
| 14 | [AWS](14-aws.md) | ⚠️ Partly | ⚠️ not run here |
| 15 | [AWS CLI](15-aws-cli.md) | ✅ No | ⚠️ not run here |
| 16 | [eksctl](16-eksctl.md) | ✅ No | ✅ |
| 17 | [Nginx](17-nginx.md) | ⚠️ Partly | ✅ |
| 18 | [Prometheus](18-prometheus.md) | ✅ No | ✅ |
| 19 | [Grafana](19-grafana.md) | ✅ No | ⚠️ not run here |
| 20 | [Trivy](20-trivy.md) | ✅ No | ✅ |
| 21 | [Argo CD](21-argocd.md) | ✅ No | ✅ |
| 22 | [GitLab CI/CD](22-gitlab-cicd.md) | ✅ No | ⚠️ not run here |
| 23 | [SonarQube](23-sonarqube.md) | ✅ No | ⚠️ not run here |
| 24 | [Nexus/JFrog](24-nexus-jfrog.md) | ✅ No | ⚠️ not run here |
| 25 | [AWS ECR](25-aws-ecr.md) | ✅ No | ⚠️ not run here |
| 26 | [CloudFormation](26-cloudformation.md) | ✅ No | ✅ |
| 27 | [OpenTelemetry](27-opentelemetry.md) | ✅ No | ✅ |
| 28 | [ELK Stack](28-elk-stack.md) | ✅ No | ⚠️ not run here |
| 29 | [Loki](29-loki.md) | ✅ No | ✅ |
| 30 | [Vault](30-vault.md) | ✅ No | ⚠️ not run here |
| 31 | [Postman](31-postman.md) | ✅ No | ✅ |
| 32 | [Advanced Helm](32-advanced-helm.md) | ✅ No | ✅ partly |
| 33 | [Istio](33-istio.md) | ✅ No | ✅ |
| 34 | [Checkov](34-checkov.md) | ✅ No | ✅ |
| 35 | [Velero](35-velero.md) | ✅ No | ✅ |
| 36 | [Go](36-go.md) | ✅ No | ⚠️ not run here |
| 37 | [Pulumi](37-pulumi.md) | ✅ No | ✅ |
| 38 | [OpenTofu](38-opentofu.md) | ✅ No | ✅ |
| 39 | [Cilium](39-cilium.md) | ✅ No | ✅ |
| 40 | [Linkerd](40-linkerd.md) | ✅ No | ✅ |
| 41 | [Falco](41-falco.md) | ❌ Yes | ⚠️ not run here |
| 42 | [Kyverno](42-kyverno.md) | ✅ No | ✅ |
| 43 | [OPA](43-opa.md) | ✅ No | ✅ |
| 44 | [Kafka](44-kafka.md) | ✅ No | ⚠️ not run here |
| 45 | [RabbitMQ](45-rabbitmq.md) | ⚠️ Partly | ✅ |
| 46 | [Datadog](46-datadog.md) | ❌ Yes | ✅ |
| 47 | [Dynatrace](47-dynatrace.md) | ⚠️ Partly | ✅ |
| 48 | [Crossplane](48-crossplane.md) | ✅ No | ⚠️ not run here |
| 49 | [Karpenter](49-karpenter.md) | ✅ No | ⚠️ not run here |
| 50 | [Kubecost](50-kubecost.md) | ✅ No | ✅ |

## Honest limits

- A tool that normally runs as a **system service** (Jenkins, Nginx, Grafana, ...) is run here as a **normal process** on a high port. It stops when you log out unless you use `tmux`/`nohup` (if your policy allows long-running user processes) - and it will not start at boot.
- Ports **below 1024** (80, 443) cannot be used without root.
- Some conda-forge packages (option 1, 2, 4, 17, 31, 44, 45) are community builds, not the vendors' own packages. Where a vendor offers an official tarball, that is used instead.
- If your organisation forbids downloading and running binaries, none of this will be allowed; ask your platform team for an approved internal mirror.
