# 20 - Trivy

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Downloads Trivy from its GitHub release, verifies the checksum and installs it into `~/.local/bin`.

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
VER=""      # empty = latest, or e.g. VER=0.58.0
TAG="$(tag_of v "$VER" aquasecurity/trivy)"; V="${TAG#v}"
case "$A_GO" in amd64) P=64bit ;; arm64) P=ARM64 ;; esac
A="trivy_${V}_Linux-${P}.tar.gz"; B="https://github.com/aquasecurity/trivy/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/trivy_${V}_checksums.txt" "$A"
tar -xzf "$T/$A" -C "$T" trivy
inst "$T/trivy"
)
```

## Verify

```bash
trivy --version | head -1
```

## Uninstall

```bash
rm -f ~/.local/bin/trivy; rm -rf ~/.cache/trivy
```

## Notes

- The first scan downloads the vulnerability database into `~/.cache/trivy` (needs internet access to `ghcr.io`).

---
[Back to the index](README.md)
