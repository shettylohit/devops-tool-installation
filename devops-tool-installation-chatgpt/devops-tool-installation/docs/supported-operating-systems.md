# Supported operating systems

The shared package layer detects `/etc/os-release` and selects `apt`, `dnf`, or `yum`. Support is per tool, not universal.

| Distribution | Package manager | Notes |
|---|---|---|
| Ubuntu | apt | Broadest coverage; vendor repositories may be added by selected scripts. |
| Debian | apt | Broad package coverage; some vendor repositories/assets may differ. |
| Amazon Linux 2023 | dnf | Supported by RPM-compatible package paths where upstream publishes packages. |
| Amazon Linux 2 | yum | Legacy support is limited; newer upstream binaries/packages may not support it. |
| RHEL | dnf/yum | Requires repository access and possibly subscription entitlements. |
| Rocky Linux | dnf | RPM-compatible packages where supported upstream. |
| AlmaLinux | dnf | RPM-compatible packages where supported upstream. |

Architecture mapping recognizes `x86_64`/`amd64` and `aarch64`/`arm64`. The installer does not claim that every vendor publishes every package for every architecture. Unsupported combinations stop or report a clear limitation.

The project was validated for shell syntax and menu behavior in its build environment only. It has not been executed against all listed distributions or CPU architectures.
