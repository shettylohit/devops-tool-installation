# Validation report — repair pass

## Source of the fixes

The repair pass used the EC2 run log supplied with the project. That run was on Ubuntu 26.04 (Resolute), AMD64. It recorded 17 failed selections and several version checks that printed errors despite being reported as successful.

## Changes made

| Observed issue | Change in this revision |
|---|---|
| Jenkins CLI download returned 404 | Removed the guessed versioned artifact URL. Installs Java; downloads the matching CLI JAR from `JENKINS_URL` only when a controller URL is supplied. |
| GitHub Actions runner download returned 404 | Corrected the Linux asset architecture names to `x64` / `arm64`, validates `config.sh`, and runs the runner dependency installer. |
| AWS CLI download returned 404 | Corrected AWS bundle architecture names to `x86_64` / `aarch64`. |
| Grafana download returned 404 | Uses Grafana's stable-version metadata and version/build-specific official archive naming. |
| Trivy download returned 404 | Uses the official Trivy installation script with the resolved release version. |
| SonarScanner asset returned 404 | Resolves the published scanner distribution from SonarSource's update-center properties and uses the matching Linux architecture package. |
| JFrog CLI download returned 404 | Uses JFrog's documented official installer endpoint. |
| AWS ECR failed because AWS CLI failed | ECR continues to use option 15; the AWS CLI architecture URL was corrected. |
| cfn-lint, OpenTelemetry and Checkov failed with Ubuntu PEP 668 | Installs Python CLI packages into isolated virtual environments; adds user-local executable links and PATH setup. Does not bypass the externally-managed-environment protection. |
| Loki binary missing | Option 29 now installs `logcli`, the supported Loki client, instead of guessing the Loki server binary archive layout. |
| Newman failed with npm permission denied | Uses a user-owned npm prefix under `~/.local`. |
| Istio CLI not found after download | Extracts the Istio archive in a dedicated temporary directory and installs the discovered `istioctl` binary. |
| Velero and Kyverno download paths failed | Corrected release archive names and architecture labels. |
| Falco package `falcoctl` unavailable in APT | Installs the official `falcoctl` release archive directly. |
| kubectl, Helm, eksctl, Argo CD, Go, Nginx and other version checks emitted invalid-flag errors | Added tool-specific version commands and made verification fail if the command is missing or its version check exits unsuccessfully. |
| Executable bits could be lost on ZIP extraction | `bash install.sh` repairs execute permissions on the installer and all 50 scripts; the menu invokes child scripts with Bash. |
| Repeated APT metadata refreshes | APT metadata is refreshed once per batch before package installation. |

## Checks performed in this repair environment

- `bash -n` passed for `install.sh`, `lib/common.sh`, and all 50 numbered scripts.
- Menu `--help` and `--list` passed; the list includes all 50 entries.
- Invalid selection was rejected. Duplicate selection was deduplicated.
- A dry-run selection of all 50 entries completed with 50 completed and 0 failed. This checks control flow only; it does not download or install packages.
- Permission recovery was tested by clearing executable bits in a temporary copy and starting it with `bash install.sh`; the installer restored its own and all child-script execute bits.
- The `--check` version output for Nginx was checked against the local Nginx executable.

## Important limits

This environment cannot resolve external hosts, so no live artifact download or real package installation was performed during this repair pass. The repository has not been re-run on a fresh Ubuntu 26.04 EC2 instance, nor on ARM64, Amazon Linux, Debian, Fedora, or RHEL. The successful all-50 dry run must not be interpreted as a successful all-50 installation. Re-run the installation on the target EC2 instance and share the new log for the next verification pass.

Some selections intentionally install only a client or prerequisites: Jenkins CLI requires `JENKINS_URL`; GitHub Actions runner registration requires a short-lived token; Loki installs `logcli`; Falco installs `falcoctl`; Grafana installs its binary but does not configure/start a server; cluster controllers are not deployed automatically. Review each warning in the run output.
