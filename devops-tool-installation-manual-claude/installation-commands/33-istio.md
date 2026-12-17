# 33 - Istio

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs `istioctl` (checksum verified). Nothing is deployed to a cluster.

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
VER=""      # empty = latest, or e.g. VER=1.24.1
V="$(tag_of "" "$VER" istio/istio)"
A="istioctl-${V}-linux-${A_GO}.tar.gz"; B="https://github.com/istio/istio/releases/download/$V"
fv "$B/$A" "$T/$A" "$B/$A.sha256" "$A"
tar -xzf "$T/$A" -C "$T" istioctl
inst "$T/istioctl"
)
```

## Verify

```bash
istioctl version --remote=false
```

## Uninstall

```bash
rm -f ~/.local/bin/istioctl
```

## Notes

- With a cluster and kubectl configured: `istioctl x precheck`, then `istioctl install --set profile=demo`.

---
[Back to the index](README.md)
