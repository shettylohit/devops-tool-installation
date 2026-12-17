# 15 - AWS CLI

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Installs AWS CLI v2 for your user only (`~/.local/aws-cli`, command in `~/.local/bin`) with AWS's own installer. No root needed.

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
dl "https://awscli.amazonaws.com/awscli-exe-linux-${A_UNAME}.zip" "$T/awscliv2.zip"
unzip_to "$T/awscliv2.zip" "$T"
"$T/aws/install" -i ~/.local/aws-cli -b ~/.local/bin --update
)
```

## Verify

```bash
aws --version
```

## Credentials

```bash
aws configure          # or use SSO: aws configure sso
```

## Uninstall

```bash
rm -rf ~/.local/aws-cli; rm -f ~/.local/bin/aws ~/.local/bin/aws_completer
```

## Notes

- AWS publishes no checksum for the zip (only an optional GPG signature); the file is downloaded over HTTPS from awscli.amazonaws.com.

---
[Back to the index](README.md)
