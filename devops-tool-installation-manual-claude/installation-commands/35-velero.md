# 35 - Velero

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs the `velero` CLI (checksum verified). The server components run in a cluster and need storage credentials, so they are not installed.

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
VER=""      # empty = latest, or e.g. VER=1.15.0
TAG="$(tag_of v "$VER" vmware-tanzu/velero)"
A="velero-${TAG}-linux-${A_GO}.tar.gz"; B="https://github.com/vmware-tanzu/velero/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/CHECKSUM" "$A"
mkdir -p "$T/x" && tar -xzf "$T/$A" -C "$T/x"
inst "$(find "$T/x" -type f -name velero | head -n 1)"
)
```

## Verify

```bash
velero version --client-only
```

## Uninstall

```bash
rm -f ~/.local/bin/velero
```

---
[Back to the index](README.md)
