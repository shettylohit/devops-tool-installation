# 13 - Ansible

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs Ansible from PyPI into its own virtual environment under `~/.local/share/ansible` using `uv` (which also provides the Python it needs). No system Python or root required.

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
VENV=~/.local/share/ansible
uv venv "$VENV" --python 3.13
uv pip install --python "$VENV/bin/python" ansible          # or: ansible-core (smaller)
for f in "$VENV"/bin/ansible*; do ln -sfn "$f" ~/.local/bin/"$(basename "$f")"; done
)
```

## Verify

```bash
ansible --version | head -1
```

## Try it

```bash
ansible localhost -m ping
```

## Uninstall

```bash
rm -rf ~/.local/share/ansible; rm -f ~/.local/bin/ansible*
```

---
[Back to the index](README.md)
