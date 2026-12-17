# 24 - Nexus/JFrog

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Sonatype Nexus and JFrog Artifactory are servers and are not installed here. These commands install the **JFrog CLI (`jf`)**, the official client for Artifactory. Nexus has no official standalone CLI - use your build tools (`mvn`, `npm`, `pip`, `docker`) against your Nexus URL.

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
VER=""      # empty = latest, or e.g. VER=2.71.0
TAG="$(tag_of v "$VER" jfrog/jfrog-cli)"; V="${TAG#v}"
U="https://releases.jfrog.io/artifactory/jfrog-cli/v2-jf/$V/jfrog-cli-linux-${A_GO}/jf"
fv "$U" "$T/jf" "$U.sha256" jf optional
inst "$T/jf"
ln -sfn ~/.local/bin/jf ~/.local/bin/jfrog
)
```

## Verify

```bash
jf --version
```

## Connect to your server (type your own credentials when asked)

```bash
jf config add
```

## Uninstall

```bash
rm -f ~/.local/bin/jf ~/.local/bin/jfrog
```

---
[Back to the index](README.md)
