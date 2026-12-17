# 12 - Terraform

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Downloads Terraform from HashiCorp's release server (`releases.hashicorp.com`), verifies the SHA-256 from HashiCorp's `SHA256SUMS` file and installs it into `~/.local/bin`.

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
VER=""      # empty = latest, or e.g. VER=1.9.8
TAG="$(tag_of v "$VER" hashicorp/terraform)"; V="${TAG#v}"
B="https://releases.hashicorp.com/terraform/$V"; A="terraform_${V}_linux_${A_GO}.zip"
fv "$B/$A" "$T/$A" "$B/terraform_${V}_SHA256SUMS" "$A"
unzip_to "$T/$A" "$T/x"
inst "$T/x/terraform"
)
```

## Verify

```bash
terraform version
```

## Uninstall

```bash
rm -f ~/.local/bin/terraform
```

---
[Back to the index](README.md)
