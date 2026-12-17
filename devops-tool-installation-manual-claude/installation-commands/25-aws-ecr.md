# 25 - AWS ECR

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Needs the AWS CLI (run the block from **15-aws-cli.md** first). This adds the Amazon ECR Docker credential helper so Docker can log in to ECR automatically. Your `~/.docker/config.json` is not modified; the snippet to add is shown.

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
VER=""      # empty = latest
TAG="$(tag_of v "$VER" awslabs/amazon-ecr-credential-helper)"; V="${TAG#v}"
B="https://amazon-ecr-credential-helper-releases.s3.us-east-2.amazonaws.com/$V/linux-${A_GO}"
fv "$B/docker-credential-ecr-login" "$T/docker-credential-ecr-login" "$B/docker-credential-ecr-login.sha256" docker-credential-ecr-login optional
inst "$T/docker-credential-ecr-login"
)
```

## Verify

```bash
docker-credential-ecr-login version
command -v aws >/dev/null && aws --version || echo "(AWS CLI not installed yet - see 15-aws-cli.md)"
```

## Log in to ECR (works without the helper)

```bash
aws ecr get-login-password --region REGION | docker login --username AWS --password-stdin ACCOUNT_ID.dkr.ecr.REGION.amazonaws.com
```

## Or let Docker use the helper (add to ~/.docker/config.json yourself)

```bash
{ "credHelpers": { "ACCOUNT_ID.dkr.ecr.REGION.amazonaws.com": "ecr-login" } }
```

## Uninstall

```bash
rm -f ~/.local/bin/docker-credential-ecr-login
```

---
[Back to the index](README.md)
