# 38 - OpenTofu

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Downloads OpenTofu from its GitHub release (checksum verified) and installs `tofu` into `~/.local/bin`.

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
VER=""      # empty = latest, or e.g. VER=1.8.5
TAG="$(tag_of v "$VER" opentofu/opentofu)"; V="${TAG#v}"
A="tofu_${V}_linux_${A_GO}.zip"; B="https://github.com/opentofu/opentofu/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/tofu_${V}_SHA256SUMS" "$A"
unzip_to "$T/$A" "$T/x"
inst "$T/x/tofu"
)
```

## Verify

```bash
tofu version
```

## Uninstall

```bash
rm -f ~/.local/bin/tofu
```

---
[Back to the index](README.md)
