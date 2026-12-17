# 10 - kubectl

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Downloads kubectl from the official Kubernetes release server, verifies the published SHA-256 and installs it into `~/.local/bin`.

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
VER=""      # empty = latest stable, or e.g. VER=1.31.2
if [ -n "$VER" ]; then V="v${VER#v}"; else V="$(dlt https://dl.k8s.io/release/stable.txt)"; fi
B="https://dl.k8s.io/release/$V/bin/linux/$A_GO"
fv "$B/kubectl" "$T/kubectl" "$B/kubectl.sha256" kubectl
inst "$T/kubectl"
)
```

## Verify

```bash
kubectl version --client
```

## Uninstall

```bash
rm -f ~/.local/bin/kubectl
```

## Notes

- kubectl needs a kubeconfig (`~/.kube/config`) from your cluster administrator, or for EKS: `aws eks update-kubeconfig --name CLUSTER --region REGION` (option 15).

---
[Back to the index](README.md)
