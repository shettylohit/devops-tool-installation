# 30 - Vault

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Downloads Vault from HashiCorp's release server, verifies it with HashiCorp's `SHA256SUMS` and installs it into `~/.local/bin`. Nothing is started.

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
VER=""      # empty = latest, or e.g. VER=1.18.1
TAG="$(tag_of v "$VER" hashicorp/vault)"; V="${TAG#v}"
B="https://releases.hashicorp.com/vault/$V"; A="vault_${V}_linux_${A_GO}.zip"
fv "$B/$A" "$T/$A" "$B/vault_${V}_SHA256SUMS" "$A"
unzip_to "$T/$A" "$T/x"
inst "$T/x/vault"
)
```

## Verify

```bash
vault version
```

## Throw-away local test only (in memory, insecure)

```bash
vault server -dev
```

## Uninstall

```bash
rm -f ~/.local/bin/vault
```

## Notes

- For real use you need a configuration file (storage and TLS) and must initialise and unseal Vault yourself.

---
[Back to the index](README.md)
