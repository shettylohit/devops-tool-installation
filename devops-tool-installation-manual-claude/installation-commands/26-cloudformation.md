# 26 - CloudFormation

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

CloudFormation is driven by the AWS CLI (run **15-aws-cli.md** first). This installs `cfn-lint`, AWS's template linter, with `uv` as an isolated tool.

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
VER=""      # empty = latest, or e.g. VER=1.20.0
if [ -n "$VER" ]; then uv tool install "cfn-lint==$VER"; else uv tool install cfn-lint; fi
)
```

## Verify

```bash
cfn-lint --version
command -v aws >/dev/null && aws --version || echo "(AWS CLI not installed yet - see 15-aws-cli.md)"
```

## Use it

```bash
cfn-lint template.yaml
aws cloudformation validate-template --template-body file://template.yaml
```

## Uninstall

```bash
uv tool uninstall cfn-lint
```

## Notes

- `uv tool` places the command in `~/.local/bin`.

---
[Back to the index](README.md)
