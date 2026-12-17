# 42 - Kyverno

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs the `kyverno` CLI (checksum verified) for testing policies offline. The Kyverno admission controller runs in a cluster and is not installed here.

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
VER=""      # empty = latest, or e.g. VER=1.13.2
TAG="$(tag_of v "$VER" kyverno/kyverno)"
case "$A_GO" in amd64) P=x86_64 ;; arm64) P=arm64 ;; esac
A="kyverno-cli_${TAG}_linux_${P}.tar.gz"; B="https://github.com/kyverno/kyverno/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/checksums.txt" "$A"
tar -xzf "$T/$A" -C "$T" kyverno
inst "$T/kyverno"
)
```

## Verify

```bash
kyverno version
```

## Uninstall

```bash
rm -f ~/.local/bin/kyverno
```

---
[Back to the index](README.md)
