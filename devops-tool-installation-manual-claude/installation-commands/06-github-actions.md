# 06 - GitHub Actions

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Downloads the official self-hosted runner into `~/actions-runner` and verifies its SHA-256 (published by GitHub). The runner's own installer for OS libraries needs root and is skipped; most systems work without it.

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
VER=""      # empty = latest, or e.g. VER=2.321.0
TAG="$(tag_of v "$VER" actions/runner)"; V="${TAG#v}"
A="actions-runner-linux-${A_X64}-${V}.tar.gz"
H="$(dlt "https://github.com/actions/runner/releases/expanded_assets/$TAG" | grep -oE "digest for $A\"[^>]*value=\"sha256:[0-9a-f]{64}" | grep -oE '[0-9a-f]{64}$' | head -n 1)"
[ -n "$H" ] || { echo "Could not find GitHub's published checksum for $A"; exit 1; }
dl "https://github.com/actions/runner/releases/download/$TAG/$A" "$T/$A"
sha_ok "$T/$A" "$H"
mkdir -p ~/actions-runner && tar -xzf "$T/$A" -C ~/actions-runner
echo "$V" > ~/actions-runner/.installed-version
)
```

## Verify

```bash
cat ~/actions-runner/.installed-version; ls ~/actions-runner/config.sh
```

## Register and run (you need a token from GitHub: Settings > Actions > Runners > New self-hosted runner)

```bash
cd ~/actions-runner
export DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1      # avoids needing the libicu system library
./config.sh --url https://github.com/OWNER/REPO --token YOUR_TOKEN
./run.sh                                             # runs in the foreground; use tmux/nohup to keep it running
```

## Uninstall

```bash
cd ~/actions-runner && ./config.sh remove --token YOUR_REMOVAL_TOKEN; rm -rf ~/actions-runner
```

## Notes

- If `./config.sh` complains about missing libraries, an administrator can run `sudo ~/actions-runner/bin/installdependencies.sh` once.
- Self-hosted runners execute workflow code - use them only with repositories you trust.

---
[Back to the index](README.md)
