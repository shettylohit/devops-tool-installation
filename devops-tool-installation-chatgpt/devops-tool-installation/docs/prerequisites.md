# Prerequisites

- Bash 4 or newer and a supported Linux distribution.
- Network access to OS repositories and official vendor release endpoints.
- `sudo`/root for system package installation, writing `/usr/local/bin`, repository configuration and service management.
- x86_64 or ARM64 host; verify upstream asset availability for each selected tool.
- For systemd service activation, systemd must be PID 1 and available.
- For AWS operations, use an IAM role on EC2 where possible or configure credentials using AWS-supported secure methods.
- For Kubernetes tools, configure a context deliberately (`kubectl config current-context`) before making cluster changes. This repository does not automatically deploy most control planes.
- For Datadog/Dynatrace, inject credentials via environment variables or a secret manager. Never commit them.
