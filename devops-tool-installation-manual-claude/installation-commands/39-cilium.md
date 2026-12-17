# 39 - Cilium

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs the `cilium` CLI (checksum verified). Cilium itself (the CNI) is installed into a cluster, not here.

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
VER=""      # empty = latest, or e.g. VER=0.16.20
TAG="$(tag_of v "$VER" cilium/cilium-cli)"
A="cilium-linux-${A_GO}.tar.gz"; B="https://github.com/cilium/cilium-cli/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/$A.sha256sum" "$A"
tar -xzf "$T/$A" -C "$T" cilium
inst "$T/cilium"
)
```

## Verify

```bash
cilium version --client
```

## Uninstall

```bash
rm -f ~/.local/bin/cilium
```

---
[Back to the index](README.md)
