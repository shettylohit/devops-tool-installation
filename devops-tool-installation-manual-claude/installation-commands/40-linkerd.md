# 40 - Linkerd

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs the `linkerd` CLI from the GitHub releases of linkerd/linkerd2 (the upstream project publishes *edge* releases). A checksum is verified when GitHub offers one; otherwise you are told and HTTPS is the only protection.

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
VER=""      # empty = latest release tag, or e.g. VER=edge-24.11.8
TAG="${VER:-$(gh_latest linkerd/linkerd2)}"
A="linkerd2-cli-${TAG}-linux-${A_GO}"; B="https://github.com/linkerd/linkerd2/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/$A.sha256" "$A" optional
inst "$T/$A" linkerd
)
```

## Verify

```bash
linkerd version --client --short
```

## Uninstall

```bash
rm -f ~/.local/bin/linkerd
```

---
[Back to the index](README.md)
