# Prerequisites

## On the machine where you run the installer

| Requirement | Why |
|---|---|
| A supported Linux distribution (see [supported-operating-systems.md](supported-operating-systems.md)) | OS detection stops with a clear message otherwise |
| `bash` 4.0 or newer | all scripts use Bash features (Amazon Linux 2 ships 4.2, which is fine) |
| A user with `sudo` rights (or root) | installing packages and writing to `/usr/local`, `/opt`, `/etc` |
| Outbound HTTPS (port 443) | downloads from vendor sites and package repositories |
| `curl` | installed automatically if missing |
| `systemd` (normal on EC2 VMs) | services are only enabled/started when systemd is running; inside containers they are skipped with a warning |
| Disk space and RAM appropriate for the tool | e.g. ELK needs about 4 GB RAM; Docker images and Elasticsearch data need disk |

## Tools that need more than the installer can provide

The installer only installs software. These tools additionally need things only you can supply. **Nothing is ever hard-coded or stored by this project.**

| # | Tool | What you must provide yourself |
|---|------|--------------------------------|
| 6 | GitHub Actions | a runner registration token from GitHub (`./config.sh --url ... --token ...`) |
| 9 | Kubernetes | a container runtime, swap disabled, kernel modules/sysctls; `kubeadm init` is not run |
| 14, 15, 25, 26, 49 | AWS tooling | AWS credentials (prefer an IAM role on EC2) |
| 16 | eksctl | AWS credentials with permission to create EKS resources |
| 21, 33, 35, 39, 40, 42, 48, 50 | CLIs for Argo CD, Istio, Velero, Cilium, Linkerd, Kyverno, Crossplane, Kubecost | a Kubernetes cluster and a working `kubeconfig` for actual use; only the **client** is installed |
| 22 | GitLab CI/CD | a runner authentication token from GitLab (`gitlab-runner register`) |
| 23 | SonarQube | a SonarQube/SonarCloud server and token; only **SonarScanner** is installed |
| 24 | Nexus/JFrog | your Artifactory/Nexus URL and credentials; only the **JFrog CLI** is installed |
| 28 | ELK Stack | ≥ 4 GB RAM; you start the services and keep the generated `elastic` password |
| 30 | Vault | you configure storage/TLS, initialise and unseal it |
| 31 | Postman | a Postman API key to sign in the CLI |
| 41 | Falco | kernel 5.8+ with BTF (modern eBPF driver) |
| 44 | Kafka | you create/format storage and start the broker |
| 46 | Datadog | `DD_API_KEY` (and `DD_SITE`) - **required**, otherwise the step is skipped |
| 47 | Dynatrace | `DT_ENV_URL` and `DT_PAAS_TOKEN` to install OneAgent (Monaco CLI is installed without them) |
| 49 | Karpenter | an EKS cluster, IAM roles and AWS credentials; only the prerequisite CLIs are installed |

## Network access on EC2

Open ports only to the addresses that need them:

| Tool | Default port |
|---|---|
| Jenkins | 8080 |
| Grafana | 3000 |
| Prometheus | 9090 (listens on 127.0.0.1 only by default) |
| Loki | 3100 (no authentication) |
| Nginx | 80 |
| RabbitMQ | 5672 (management UI 15672 if you enable it) |
| Kafka | 9092 / 9093 (no authentication by default) |
| Kibana | 5601 |
