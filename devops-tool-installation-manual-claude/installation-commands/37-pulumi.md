# 37 - Pulumi

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Downloads the Pulumi CLI from its GitHub release (checksum verified) into `~/.pulumi/bin` and links the executables into `~/.local/bin`.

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
VER=""      # empty = latest, or e.g. VER=3.140.0
TAG="$(tag_of v "$VER" pulumi/pulumi)"; V="${TAG#v}"
case "$A_GO" in amd64) P=x64 ;; arm64) P=arm64 ;; esac
A="pulumi-${TAG}-linux-${P}.tar.gz"; B="https://github.com/pulumi/pulumi/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/pulumi-${V}-checksums.txt" "$A"
tar -xzf "$T/$A" -C "$T"
rm -rf ~/.pulumi/bin; mkdir -p ~/.pulumi/bin; cp "$T"/pulumi/* ~/.pulumi/bin/
for f in ~/.pulumi/bin/pulumi*; do ln -sfn "$f" ~/.local/bin/"$(basename "$f")"; done
)
```

## Verify

```bash
pulumi version
```

## Choose where state is stored

```bash
pulumi login --local        # state on this machine; or: pulumi login   (Pulumi Cloud)
```

## Uninstall

```bash
rm -rf ~/.pulumi/bin; rm -f ~/.local/bin/pulumi*
```

---
[Back to the index](README.md)
