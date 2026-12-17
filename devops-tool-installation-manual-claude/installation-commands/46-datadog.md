# 46 - Datadog

**Administrator rights needed:** ❌ Yes - This cannot be done without administrator rights. Below are what you *can* do, and the exact commands to give to an administrator.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64). The commands *for an administrator* were not run.

The Datadog **Agent** is installed as a system service and needs administrator rights; there is no supported user-space install. An administrator can use Datadog's official installer (below) with your API key. What *you* can install without root is `datadog-ci`, the CLI for CI visibility and synthetic tests.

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
mm_install node-env nodejs
mm_link node-env node npm npx
npm config set prefix "$HOME/.local"
npm install -g @datadog/datadog-ci
)
```

## Verify

```bash
datadog-ci version
```

## Agent - commands for an administrator (replace the key; it is never stored by this repository)

```bash
DD_API_KEY=YOUR_API_KEY DD_SITE="datadoghq.com" bash -c "$(curl -L https://install.datadoghq.com/scripts/install_script_agent7.sh)"
# or, from this repository, as an administrator:  DD_API_KEY=YOUR_API_KEY bash install.sh --select 46 -y
```

## Uninstall

```bash
npm uninstall -g @datadog/datadog-ci
```

## Notes

- Do not paste your API key into shared documents or chat; type it directly into the terminal.

---
[Back to the index](README.md)
