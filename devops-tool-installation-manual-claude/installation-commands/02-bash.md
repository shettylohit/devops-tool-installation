# 02 - Bash

**Administrator rights needed:** ⚠️ Partly - The user-level part works without administrator rights; system-wide parts (system services, ports below 1024, OS packages) need an administrator.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Bash is already part of your system. These commands add a newer Bash plus bash-completion in your home directory. You cannot change your *login* shell without an administrator, but you can start the newer Bash yourself.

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
mm_install shell bash bash-completion
mm_link shell bash
)
```

## Verify

```bash
bash --version | head -1            # system Bash (or the newer one, if ~/.local/bin comes first)
~/.local/bin/bash --version | head -1
```

## Start the newer Bash

```bash
exec ~/.local/bin/bash -l      # replaces the current shell with the newer Bash for this session
```

## Uninstall

```bash
rm -f ~/.local/bin/bash; micromamba env remove -y -n shell
```

## Notes

- To use it automatically, add `[ -x ~/.local/bin/bash ] && [ -z "$BASH_NEWER" ] && BASH_NEWER=1 exec ~/.local/bin/bash -l` to the end of `~/.profile` (optional, edits only your own file).

---
[Back to the index](README.md)
