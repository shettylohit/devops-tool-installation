# 03 - Python

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs `uv` (the official Astral tool, checksum verified) and a current Python 3 in your home directory. No administrator rights, no system Python changes.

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
uv python install 3.13 --default --preview-features python-install-default
)
```

## Verify

```bash
uv --version
python3 --version || ~/.local/bin/python3.13 --version
uv python list --only-installed
```

## Use it

```bash
uv venv ~/venvs/demo && source ~/venvs/demo/bin/activate     # isolated environment
uv pip install requests                                    # pip-compatible, fast
```

## Uninstall

```bash
uv python uninstall 3.13; rm -f ~/.local/bin/uv ~/.local/bin/uvx
```

## Notes

- If `python3` still shows the system version, run `hash -r` or open a new terminal (`~/.local/bin` must come first in `PATH`).
- Other versions: `uv python install 3.12`.

---
[Back to the index](README.md)
