# 18 - Prometheus

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Downloads Prometheus from its GitHub release (checksum verified) into `~/opt` and runs it as your own user on `127.0.0.1:9090`. No service or system user is created.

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
VER=""      # empty = latest, or e.g. VER=3.0.1
TAG="$(tag_of v "$VER" prometheus/prometheus)"; V="${TAG#v}"
A="prometheus-${V}.linux-${A_GO}.tar.gz"; B="https://github.com/prometheus/prometheus/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/sha256sums.txt" "$A"
tar -xzf "$T/$A" -C ~/opt
D=~/opt/prometheus-${V}.linux-${A_GO}
ln -sfn "$D/prometheus" ~/.local/bin/prometheus; ln -sfn "$D/promtool" ~/.local/bin/promtool
mkdir -p ~/prometheus/data
[ -e ~/prometheus/prometheus.yml ] || cp "$D/prometheus.yml" ~/prometheus/prometheus.yml
)
```

## Verify

```bash
prometheus --version | head -1
promtool check config ~/prometheus/prometheus.yml
```

## Start / stop

```bash
nohup prometheus --config.file=$HOME/prometheus/prometheus.yml --storage.tsdb.path=$HOME/prometheus/data --web.listen-address=127.0.0.1:9090 > ~/prometheus/prometheus.log 2>&1 &
sleep 5; curl -s http://127.0.0.1:9090/-/ready        # -> Prometheus Server is Ready.
pkill -x prometheus                                     # stop
```

## Uninstall

```bash
pkill -x prometheus; rm -rf ~/opt/prometheus-*; rm -f ~/.local/bin/{prometheus,promtool}        # keep ~/prometheus for config/data
```

## Notes

- It listens on localhost only (Prometheus has no authentication). From your PC use an SSH tunnel: `ssh -L 9090:127.0.0.1:9090 user@server`.

---
[Back to the index](README.md)
