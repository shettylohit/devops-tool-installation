# 34 - Checkov

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs Checkov from PyPI as an isolated tool with `uv` (which also provides the Python it needs).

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
uv_setup
VER=""      # empty = latest, or e.g. VER=3.2.300
if [ -n "$VER" ]; then uv tool install "checkov==$VER"; else uv tool install checkov; fi
)
```

## Verify

```bash
cd /tmp && checkov --version
```

## Use it

```bash
checkov -d .
```

## Uninstall

```bash
uv tool uninstall checkov
```

## Notes

- Run Checkov from a directory you can write to: it creates a `.logs` folder in the current directory.

---
[Back to the index](README.md)
