# 01 - Linux

**Administrator rights needed:** ⚠️ Partly - The user-level part works without administrator rights; system-wide parts (system services, ports below 1024, OS packages) need an administrator.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64). The commands *for an administrator* were not run.

Linux itself is the operating system and cannot be installed without administrator rights. These commands give you the everyday command-line utilities (jq, tmux, tree, rsync, wget, zip/unzip, lsof, vim, htop) inside your home directory using conda-forge packages.

## Before you start

1. Use a `bash` terminal (type `bash` first if your shell is something else).
2. Paste the **[common helpers](00-common-helpers.md)** block once in that terminal (it only defines small functions; it installs nothing and needs no root).
3. Behind a company proxy? See *Proxy and certificates* in the [README](README.md).

## Install (no root)

Paste the whole block. It runs in a protected subshell: if a step fails it stops and your terminal stays open.

```bash
(
set -euo pipefail
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
mm_install devops-tools jq tmux tree rsync wget unzip zip lsof vim htop
mm_link devops-tools jq tmux tree rsync wget unzip zip lsof vim htop
)
```

## Verify

```bash
uname -srm; grep PRETTY_NAME /etc/os-release
jq --version; tmux -V; tree --version | head -1; rsync --version | head -1
```

## If an administrator can help

```bash
# Only if an administrator can run commands for you (Debian/Ubuntu):
sudo apt-get update && sudo apt-get install -y curl wget vim jq unzip zip tmux rsync tree lsof net-tools dnsutils iproute2 procps htop
# RHEL / Rocky / Alma / Amazon Linux:
sudo dnf install -y wget vim-enhanced jq unzip zip tmux rsync tree lsof net-tools bind-utils iproute procps-ng
```

## Uninstall

```bash
rm -f ~/.local/bin/{jq,tmux,tree,rsync,wget,unzip,zip,lsof,vim,htop}; micromamba env remove -y -n devops-tools
```

## Notes

- The first command downloads micromamba (a single binary) and then the packages; it can take a few minutes.
- These programs are linked into `~/.local/bin`; they do not replace the system versions for other users.

---
[Back to the index](README.md)
