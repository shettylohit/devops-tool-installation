# 49 - Karpenter

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Karpenter runs *inside* an EKS cluster and is deployed with Helm; there is no program to install on your machine. These commands set up the tools the Karpenter guide needs. Run the blocks from **15-aws-cli.md**, **10-kubectl.md**, **16-eksctl.md** and **11-helm.md**, then check that the official chart is reachable.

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
# 1) run the install blocks of files 15, 10, 16 and 11 first, then:
need aws kubectl eksctl helm
VER=""      # empty = latest release
V="$(tag_of v "$VER" aws/karpenter-provider-aws)"; V="${V#v}"
echo "Karpenter release: $V"
helm show chart oci://public.ecr.aws/karpenter/karpenter --version "$V" | head -8
)
```

## Verify

```bash
aws --version; kubectl version --client; eksctl version; helm version --short
```

## Deploy step (inside your EKS cluster - needs a cluster, IAM roles and credentials)

```bash
# follow https://karpenter.sh/docs/getting-started/ and then, for example:
helm upgrade --install karpenter oci://public.ecr.aws/karpenter/karpenter --version "$V" --namespace kube-system --create-namespace --set settings.clusterName=YOUR_CLUSTER
```

## Uninstall

```bash
# nothing of its own to remove; see files 15, 10, 16, 11
```

---
[Back to the index](README.md)
