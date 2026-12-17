# 48 - Crossplane

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Installs the `crossplane` CLI with Crossplane's official install script, run in a temporary directory as your own user. The CLI binary is then copied into `~/.local/bin`. Crossplane itself is installed into a cluster with Helm, not here.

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
VER=""      # empty = latest stable, or e.g. VER=1.18.0
dl https://raw.githubusercontent.com/crossplane/crossplane/main/install.sh "$T/install.sh"
cd "$T"
if [ -n "$VER" ]; then XP_CHANNEL=stable XP_VERSION="v${VER#v}" sh ./install.sh; else XP_CHANNEL=stable sh ./install.sh; fi
inst "$T/crossplane"
)
```

## Verify

```bash
crossplane --version || crossplane version --client
```

## Uninstall

```bash
rm -f ~/.local/bin/crossplane
```

## Notes

- Crossplane's installer offers no checksum for this path; the download is protected by HTTPS only.

---
[Back to the index](README.md)
