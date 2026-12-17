# 16 - eksctl

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Downloads eksctl from its official GitHub release, verifies it against the release's `eksctl_checksums.txt` and installs it into `~/.local/bin`.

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
VER=""      # empty = latest, or e.g. VER=0.200.0
TAG="$(tag_of v "$VER" eksctl-io/eksctl)"
A="eksctl_Linux_${A_GO}.tar.gz"; B="https://github.com/eksctl-io/eksctl/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/eksctl_checksums.txt" "$A"
tar -xzf "$T/$A" -C "$T" eksctl
inst "$T/eksctl"
)
```

## Verify

```bash
eksctl version
```

## Uninstall

```bash
rm -f ~/.local/bin/eksctl
```

## Notes

- Needs AWS credentials (option 15) to create or manage clusters.

---
[Back to the index](README.md)
