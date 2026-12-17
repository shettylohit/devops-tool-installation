# 32 - Advanced Helm

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Partly tested:** the install commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64); the Verify step needs another tool (see the summary) that was not available in the test environment.

Needs Helm (run the block from **11-helm.md** first). This adds Helmfile, kubeconform and the helm-diff plugin, all checksum verified, without root.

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
VER_HELMFILE=""; VER_KUBECONFORM=""; VER_DIFF=""      # empty = latest
# Helmfile
TAG="$(tag_of v "$VER_HELMFILE" helmfile/helmfile)"; V="${TAG#v}"
A="helmfile_${V}_linux_${A_GO}.tar.gz"; B="https://github.com/helmfile/helmfile/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/helmfile_${V}_checksums.txt" "$A"
tar -xzf "$T/$A" -C "$T" helmfile; inst "$T/helmfile"
# kubeconform
TAG="$(tag_of v "$VER_KUBECONFORM" yannh/kubeconform)"
A="kubeconform-linux-${A_GO}.tar.gz"; B="https://github.com/yannh/kubeconform/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/CHECKSUMS" "$A"
tar -xzf "$T/$A" -C "$T" kubeconform; inst "$T/kubeconform"
# helm-diff plugin (release tarball, unpacked into Helm's plugin directory)
TAG="$(tag_of v "$VER_DIFF" databus23/helm-diff)"; V="${TAG#v}"
A="helm-diff-linux-${A_GO}.tgz"; B="https://github.com/databus23/helm-diff/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/helm-diff_${V}_checksums.txt" "$A"
P="${XDG_DATA_HOME:-$HOME/.local/share}/helm/plugins"; mkdir -p "$P"; rm -rf "$P/diff"
tar -xzf "$T/$A" -C "$P"
)
```

## Verify

```bash
helm version --short; helmfile --version; kubeconform -v; helm diff version
```

## Uninstall

```bash
rm -f ~/.local/bin/{helmfile,kubeconform}; rm -rf "${XDG_DATA_HOME:-$HOME/.local/share}/helm/plugins/diff"
```

## Notes

- Helm 4 refuses to install unsigned plugins from a git URL; unpacking the checksum-verified release tarball avoids disabling that protection.

---
[Back to the index](README.md)
