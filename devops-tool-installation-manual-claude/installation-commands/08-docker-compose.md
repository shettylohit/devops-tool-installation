# 08 - Docker Compose

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs Docker Compose v2 as a CLI plugin in your home directory (checksum verified). It needs a Docker daemon you can reach to actually run containers.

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
TAG="$(tag_of v "$VER" docker/compose)"
B="https://github.com/docker/compose/releases/download/$TAG"; A="docker-compose-linux-$A_UNAME"
fv "$B/$A" "$T/$A" "$B/$A.sha256" "$A"
mkdir -p ~/.docker/cli-plugins
install -m 0755 "$T/$A" ~/.docker/cli-plugins/docker-compose
ln -sfn ~/.docker/cli-plugins/docker-compose ~/.local/bin/docker-compose
)
```

## Verify

```bash
docker-compose version
command -v docker >/dev/null && docker compose version || echo "(the 'docker' CLI is not installed - that is fine; 'docker compose' needs option 7)"
```

## Uninstall

```bash
rm -f ~/.docker/cli-plugins/docker-compose ~/.local/bin/docker-compose
```

---
[Back to the index](README.md)
