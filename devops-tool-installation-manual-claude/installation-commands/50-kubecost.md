# 50 - Kubecost

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Kubecost runs inside a Kubernetes cluster. These commands install the `kubectl-cost` plugin (kubectl and Helm are needed too: run **10-kubectl.md** and **11-helm.md** first).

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
VER=""      # empty = latest, or e.g. VER=0.4.1
TAG="$(tag_of v "$VER" kubecost/kubectl-cost)"
A="kubectl-cost-linux-${A_GO}.tar.gz"; B="https://github.com/kubecost/kubectl-cost/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/checksums.txt" "$A" optional
tar -xzf "$T/$A" -C "$T" kubectl-cost
inst "$T/kubectl-cost"
)
```

## Verify

```bash
kubectl-cost --help 2>&1 | head -3
```

## Deploy Kubecost into your current cluster (review the chart first)

```bash
helm upgrade --install kubecost oci://ghcr.io/kubecost/charts/cost-analyzer --namespace kubecost --create-namespace
kubectl cost namespace --window 7d
```

## Uninstall

```bash
rm -f ~/.local/bin/kubectl-cost
```

---
[Back to the index](README.md)
