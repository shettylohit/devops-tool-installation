# 21 - Argo CD

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs the `argocd` command-line client (checksum verified). The Argo CD *server* runs inside a Kubernetes cluster and is not installed here.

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
VER=""      # empty = latest
TAG="$(tag_of v "$VER" argoproj/argo-cd)"
A="argocd-linux-${A_GO}"; B="https://github.com/argoproj/argo-cd/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/cli_checksums.txt" "$A"
inst "$T/$A" argocd
)
```

## Verify

```bash
argocd version --client --short
```

## Uninstall

```bash
rm -f ~/.local/bin/argocd
```

## Notes

- Connect to your server with `argocd login SERVER`.

---
[Back to the index](README.md)
