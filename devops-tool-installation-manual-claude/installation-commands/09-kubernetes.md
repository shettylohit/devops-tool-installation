# 09 - Kubernetes

**Administrator rights needed:** ❌ Yes - This cannot be done without administrator rights. Below are what you *can* do, and the exact commands to give to an administrator.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem. The commands *for an administrator* were not run.

A Kubernetes *node* (kubeadm/kubelet) needs root, a container runtime and kernel settings, so it cannot be set up without an administrator. Without root you can still install the **kubeadm, kubelet and kubectl binaries** (for example to check versions or generate configuration), and use kubectl against an existing cluster.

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
for b in kubeadm kubelet kubectl; do
  fv "$B/$b" "$T/$b" "$B/$b.sha256" "$b"
  inst "$T/$b"
done
)
```

## Verify

```bash
kubeadm version -o short; kubelet --version; kubectl version --client
```

## If an administrator can help

```bash
# For a real node, an administrator runs (Debian/Ubuntu example, Kubernetes v1.31 - change the version as needed):
K=v1.31
sudo apt-get update && sudo apt-get install -y apt-transport-https ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/$K/deb/Release.key | sudo tee /etc/apt/keyrings/kubernetes.asc >/dev/null
echo "deb [signed-by=/etc/apt/keyrings/kubernetes.asc] https://pkgs.k8s.io/core:/stable:/$K/deb/ /" | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update && sudo apt-get install -y kubelet kubeadm kubectl && sudo apt-mark hold kubelet kubeadm kubectl
# Prerequisites NOT covered: container runtime (containerd), swap off, br_netfilter/overlay modules, sysctls.
# Or: bash install.sh --select 9 -y   (this repository, run by an administrator)
```

## Uninstall

```bash
rm -f ~/.local/bin/{kubeadm,kubelet}
```

## Notes

- For a throw-away cluster on your own machine without root, look at `kind` or `minikube`; both still need a container runtime (see option 7).
- `kubectl` alone is in option 10.

---
[Back to the index](README.md)
