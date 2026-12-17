# Windows PowerShell manual commands

These are manual terminal commands, not calls to `install.sh`. Use only commands allowed by your company. User-local commands generally write under your home directory.

## Common user-local PATH setup

```powershell
New-Item -ItemType Directory -Force "$HOME\bin" | Out-Null
$env:Path = "$HOME\bin;$env:Path"
```

Persist only in the current user PATH (not machine PATH):

```powershell
$p = [Environment]::GetEnvironmentVariable("Path", "User")
if (($p -split ';') -notcontains "$HOME\bin") { [Environment]::SetEnvironmentVariable("Path", (($p.TrimEnd(';') + ";$HOME\bin").Trim(';')), "User") }
```

## 01. Linux

Not applicable: Linux is the host OS. On Windows, use an approved WSL environment only if already enabled by IT.

## 02. Bash

If Git Bash is already installed, check `bash --version`. Git for Windows includes Git Bash; user-scope install may be offered by `winget install --id Git.Git -e --scope user`, subject to package scope and policy.

## 03. Python

If user-scope package installation is allowed: `winget install --id Python.Python.3.13 -e --scope user`; reopen PowerShell and run `py --version`. Otherwise request the company-approved Python distribution.

## 04. Git

`winget install --id Git.Git -e --scope user` if the manifest supports user scope; verify `git --version`. Otherwise use Company Portal/IT deployment.

## 05. Jenkins CLI / Java

With Java present, download the controller-matched CLI JAR: `$d="$HOME\.jenkins-cli"; New-Item -ItemType Directory -Force $d | Out-Null; Invoke-WebRequest "$env:JENKINS_URL/jnlpJars/jenkins-cli.jar" -OutFile "$d\jenkins-cli.jar"; java -jar "$d\jenkins-cli.jar" -s $env:JENKINS_URL help`. Java may require IT deployment. Docs: https://www.jenkins.io/doc/book/using/cli/

## 06. GitHub Actions Runner

Use the exact Windows PowerShell commands shown under Repository/Organization Settings → Actions → Runners → New self-hosted runner. Registration needs a short-lived token. Installing/running as a Windows service requires admin. Docs: https://docs.github.com/actions/hosting-your-own-runners/managing-self-hosted-runners

## 07. Docker Engine / Desktop

Docker Desktop/WSL/virtualization setup often needs administrator approval. If IT has provided Docker, check `docker version`; otherwise request IT installation. No command can safely bypass the required privileges.

## 08. Docker Compose

Docker Desktop includes Compose v2. Check `docker compose version`. Compose alone cannot run containers without an approved Docker-compatible engine.

## 09. Kubernetes local cluster (kind)

If Scoop is already approved: `scoop install kind`; verify `kind version`. A container runtime such as Docker Desktop is also required and may need admin approval.

## 10. kubectl

PowerShell user-local AMD64 install: `$v=(Invoke-RestMethod https://dl.k8s.io/release/stable.txt); New-Item -ItemType Directory -Force "$HOME\bin" | Out-Null; Invoke-WebRequest "https://dl.k8s.io/release/$v/bin/windows/amd64/kubectl.exe" -OutFile "$HOME\bin\kubectl.exe"; $env:Path="$HOME\bin;$env:Path"; kubectl version --client`. Docs: https://kubernetes.io/docs/tasks/tools/

## 11. Helm

If Scoop is approved: `scoop install helm`; otherwise download the Windows archive from https://github.com/helm/helm/releases, extract `helm.exe` into `$HOME\bin`, add that directory to the user PATH and run `helm version --short`.

## 12. Terraform

If Scoop is approved: `scoop install terraform`; alternatively `winget install --id Hashicorp.Terraform -e --scope user` if user scope is supported. Verify `terraform version`. Docs: https://developer.hashicorp.com/terraform/install

## 13. Ansible

Ansible control node is not natively supported on Windows. Use an IT-approved WSL/Linux environment or a managed Linux control node. Windows can be a managed target. Docs: https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html

## 14. AWS Cloud Platform

AWS is a cloud service, not a local package. Use approved AWS console/SSO. CLI access is through tool 15 and permissions are controlled by IAM.

## 15. AWS CLI v2

For no-admin use an approved user-scoped Scoop package if available (`scoop install aws`) or request IT to deploy the official AWS CLI v2. The official Windows MSI may require admin. Verify `aws --version`. Docs: https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html

## 16. eksctl

Download the Windows AMD64/ARM64 ZIP from https://github.com/eksctl-io/eksctl/releases/latest, extract `eksctl.exe` into `$HOME\bin`, add to user PATH and run `eksctl version`. Docs: https://docs.aws.amazon.com/eks/latest/eksctl/installation.html

## 17. Nginx

Download the Windows ZIP from https://nginx.org/en/download.html and extract to a user-owned directory. Run `nginx.exe` on an unprivileged port if permitted. Windows service/firewall configuration and production use require IT.

## 18. Prometheus

Download the Windows ZIP from https://prometheus.io/download/, extract to a user-owned directory and run `prometheus.exe --config.file=prometheus.yml`. Service/firewall setup requires IT.

## 19. Grafana

Download the Windows ZIP from https://grafana.com/grafana/download, extract to a user-owned folder and run `bin\grafana-server.exe`. Installing a Windows service/firewall rules requires IT.

## 20. Trivy

If Scoop is approved: `scoop install trivy`; otherwise download the Windows ZIP from https://github.com/aquasecurity/trivy/releases/latest, extract `trivy.exe` to `$HOME\bin`, add to user PATH and run `trivy --version`.

## 21. Argo CD CLI

Download `argocd-windows-amd64.exe` from https://github.com/argoproj/argo-cd/releases/latest, save as `$HOME\bin\argocd.exe`, add to user PATH and run `argocd version --client`.

## 22. GitLab Runner

Download the Windows runner binary from https://docs.gitlab.com/runner/install/windows/ into `$HOME\bin\gitlab-runner.exe`; run `gitlab-runner.exe --version`. Interactive user-mode may work; Windows service installation requires admin.

## 23. SonarScanner CLI

Download the Windows ZIP from https://docs.sonarsource.com/sonarqube-server/analyzing-source-code/scanners/sonarscanner/, extract into a user-owned directory, add `bin` to user PATH and run `sonar-scanner --version`.

## 24. JFrog CLI (Nexus is a server)

Download JFrog CLI Windows executable from https://github.com/jfrog/jfrog-cli/releases, save as `$HOME\bin\jf.exe`, add to user PATH and run `jf --version`. Nexus Repository Manager is a separate server.

## 25. AWS ECR

No separate ECR tool is needed. With AWS CLI and Docker installed: `$pw=aws ecr get-login-password --region REGION; $pw | docker login --username AWS --password-stdin ACCOUNT.dkr.ecr.REGION.amazonaws.com`. Requires IAM and Docker access.

## 26. CloudFormation / cfn-lint

User venv: `py -m venv "$HOME\venvs\cfn-lint"; & "$HOME\venvs\cfn-lint\Scripts\python.exe" -m pip install --upgrade pip cfn-lint; & "$HOME\venvs\cfn-lint\Scripts\cfn-lint.exe" --version`. AWS CloudFormation itself is AWS-managed.

## 27. OpenTelemetry Python tools

User venv: `py -m venv "$HOME\venvs\otel"; & "$HOME\venvs\otel\Scripts\python.exe" -m pip install --upgrade pip opentelemetry-distro opentelemetry-exporter-otlp; & "$HOME\venvs\otel\Scripts\opentelemetry-bootstrap.exe" --help`. Collector deployment is separate.

## 28. ELK Stack

ELK is a multi-service server stack, not a single Windows CLI. Use Elastic Cloud or an IT-managed deployment. Local services/containers may require admin and network permissions. Docs: https://www.elastic.co/guide/index.html

## 29. Loki logcli

Download the Windows Loki release ZIP from https://github.com/grafana/loki/releases/latest, extract `logcli.exe` to `$HOME\bin`, add to user PATH and run `logcli --version`. Loki server is separate.

## 30. HashiCorp Vault CLI

Download the Windows ZIP from https://developer.hashicorp.com/vault/install, extract `vault.exe` to `$HOME\bin`, add to user PATH and run `vault version`. Server/service deployment requires admin.

## 31. Newman (Postman CLI runner)

With Node.js/npm already available: `npm config set prefix "$env:APPDATA\npm"; npm install --global newman; $env:Path="$env:APPDATA\npm;$env:Path"; newman --version`. This installs Newman, not Postman Desktop.

## 32. Helm Diff plugin

With Helm installed, run `helm plugin install https://github.com/databus23/helm-diff` in PowerShell and verify `helm plugin list`. Plugin is installed for the current user.

## 33. Istioctl

Download the Windows istioctl archive from https://istio.io/latest/docs/ops/diagnostic-tools/istioctl/, extract `istioctl.exe` to `$HOME\bin`, add to user PATH and run `istioctl version --remote=false`. Cluster deployment requires permissions.

## 34. Checkov

User venv: `py -m venv "$HOME\venvs\checkov"; & "$HOME\venvs\checkov\Scripts\python.exe" -m pip install --upgrade pip checkov; & "$HOME\venvs\checkov\Scripts\checkov.exe" --version`.

## 35. Velero CLI

Download the Windows CLI archive from https://github.com/vmware-tanzu/velero/releases/latest, extract `velero.exe` to `$HOME\bin`, add to user PATH and run `velero version --client-only`.

## 36. Go

Download the Windows ZIP from https://go.dev/dl/, extract to `$HOME\sdk\go`, add `$HOME\sdk\go\bin` to the user PATH and run `go version`.

## 37. Pulumi

Pulumi provides a user-only installer that installs under `%USERPROFILE%\.pulumi\bin`. Follow the official Windows instructions at https://www.pulumi.com/docs/install/; run `pulumi version`. Do not bypass corporate PowerShell policy.

## 38. OpenTofu

Download the Windows ZIP from https://github.com/opentofu/opentofu/releases/latest, extract `tofu.exe` to `$HOME\bin`, add to user PATH and run `tofu version`.

## 39. Cilium CLI

Download the Windows CLI archive from https://github.com/cilium/cilium-cli/releases/latest, extract `cilium.exe` to `$HOME\bin`, add to user PATH and run `cilium version --client`. Cluster deployment needs Kubernetes permissions.

## 40. Linkerd CLI

Download the Windows Linkerd CLI from https://linkerd.io/2/getting-started/, save as `$HOME\bin\linkerd.exe`, add to user PATH and run `linkerd version --client`. Control-plane install requires cluster permissions.

## 41. Falcoctl CLI

Falco runtime is Linux-focused. falcoctl Windows availability depends on upstream release assets; if no Windows asset is published, use approved WSL/Linux or a managed Linux host. Runtime/driver installation requires admin/kernel support. Docs: https://falco.org/docs/

## 42. Kyverno CLI

Download a Windows Kyverno CLI asset from https://github.com/kyverno/kyverno/releases/latest if one is published; place `kyverno.exe` in `$HOME\bin`, add to user PATH and run `kyverno version`. Otherwise use approved WSL/Linux. Cluster deployment needs cluster-admin.

## 43. OPA CLI

Download the Windows OPA executable from https://openpolicyagent.org/downloads/, save as `$HOME\bin\opa.exe`, add to user PATH and run `opa version`.

## 44. Kafka client (kcat)

This entry is kcat client only, not a Kafka broker. Native Windows kcat packages are not consistently available. Use an approved WSL/Linux environment or approved Kafka client distribution; do not install a broker unless authorized.

## 45. RabbitMQ management CLI

`rabbitmqadmin` is normally downloaded from an existing RabbitMQ Management endpoint. Ask the broker administrator for the matching script; save in a user-owned folder and run with Python. Broker/service installation requires admin.

## 46. Datadog Agent

Datadog Windows Agent requires administrator rights, service installation and an approved API key/site. Ask IT to deploy it; do not place secrets in shared command history. Docs: https://docs.datadoghq.com/agent/

## 47. Dynatrace OneAgent

Dynatrace OneAgent requires administrator rights and tenant-specific URL/token. Ask IT to deploy it through the approved Dynatrace process. Docs: https://docs.dynatrace.com/docs/ingest-from/dynatrace-oneagent

## 48. Crossplane

Crossplane is installed into Kubernetes using Helm, not as a Windows host binary. Follow https://docs.crossplane.io/latest/software/install/ only with an approved cluster context and Kubernetes permissions.

## 49. Karpenter

Karpenter is an EKS controller, not a Windows CLI. Deployment requires EKS, IAM and cluster permissions. Ask the platform team. Docs: https://karpenter.sh/docs/getting-started/

## 50. Kubecost

Kubecost is deployed to Kubernetes using Helm; it is not a Windows host CLI. Requires a cluster context and permission to install the chart. Ask the cluster administrator. Docs: https://www.kubecost.com/install
