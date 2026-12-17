# 04 - Git

**Administrator rights needed:** ⚠️ Partly - The user-level part works without administrator rights; system-wide parts (system services, ports below 1024, OS packages) need an administrator.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64). The commands *for an administrator* were not run.

Installs Git from conda-forge into your home directory (no administrator rights needed).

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
mm_install git-env git
mm_link git-env git
)
```

## Verify

```bash
git --version
git ls-remote https://github.com/git/git.git HEAD | head -1     # proves HTTPS/certificates work
```

## Configure your identity

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

## If an administrator can help

```bash
# If an administrator can help (Debian/Ubuntu | RHEL family):
sudo apt-get install -y git
sudo dnf install -y git
```

## Uninstall

```bash
rm -f ~/.local/bin/git; micromamba env remove -y -n git-env
```

## Notes

- Behind a corporate proxy with a private CA, point Git at your company's certificate bundle: `git config --global http.sslCAInfo /path/to/company-ca.pem`.

---
[Back to the index](README.md)
