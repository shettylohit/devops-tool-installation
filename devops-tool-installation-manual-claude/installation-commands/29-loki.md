# 29 - Loki

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Downloads Grafana Loki from its GitHub release (checksum verified) and runs it as your own user with the project's local configuration on port 3100.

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
VER=""      # empty = latest, or e.g. VER=3.2.1
TAG="$(tag_of v "$VER" grafana/loki)"
A="loki-linux-${A_GO}.zip"; B="https://github.com/grafana/loki/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/SHA256SUMS" "$A"
unzip_to "$T/$A" "$T/x"
inst "$T/x/loki-linux-${A_GO}" loki
mkdir -p ~/loki/data
[ -e ~/loki/loki-local-config.yaml ] || dl "https://raw.githubusercontent.com/grafana/loki/$TAG/cmd/loki/loki-local-config.yaml" ~/loki/loki-local-config.yaml
# keep all data inside your home directory
sed -i "s|/tmp/loki|$HOME/loki/data|g" ~/loki/loki-local-config.yaml
)
```

## Verify

```bash
loki --version | head -1
```

## Run / stop

```bash
nohup loki -config.file=$HOME/loki/loki-local-config.yaml > ~/loki/loki.log 2>&1 &
sleep 30; curl -s http://127.0.0.1:3100/ready        # -> ready  (right after start it says "Ingester not ready: waiting for 15s" - just wait and repeat)
pkill -x loki                                         # stop (takes a few seconds)
```

## Uninstall

```bash
pkill -x loki; rm -f ~/.local/bin/loki
```

## Notes

- Loki has no authentication by default - keep port 3100 private. Promtail is end-of-life; use Grafana Alloy for log shipping.

---
[Back to the index](README.md)
