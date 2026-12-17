# 11 - Helm

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Downloads the Helm release from `get.helm.sh`, verifies the published SHA-256 and installs it into `~/.local/bin`. The default is the newest release, which may be Helm 4; set `VER=3.x.y` to stay on Helm 3.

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
VER=""      # empty = latest (may be Helm 4), or e.g. VER=3.16.3
TAG="$(tag_of v "$VER" helm/helm)"
A="helm-${TAG}-linux-${A_GO}.tar.gz"
fv "https://get.helm.sh/$A" "$T/$A" "https://get.helm.sh/$A.sha256sum" "$A"
tar -xzf "$T/$A" -C "$T" "linux-${A_GO}/helm"
inst "$T/linux-${A_GO}/helm"
)
```

## Verify

```bash
helm version --short
```

## Uninstall

```bash
rm -f ~/.local/bin/helm
```

---
[Back to the index](README.md)
