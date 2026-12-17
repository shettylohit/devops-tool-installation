# 19 - Grafana

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Downloads Grafana OSS from Grafana's download server into `~/opt` (checksum verified when published) and runs it as your own user on port 3000.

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
VER=""      # empty = latest, or e.g. VER=12.3.0
TAG="$(tag_of v "$VER" grafana/grafana)"; V="${TAG#v}"
A="grafana-${V}.linux-${A_GO}.tar.gz"; B="https://dl.grafana.com/oss/release"
fv "$B/$A" "$T/$A" "$B/$A.sha256" "$A" optional
tar -xzf "$T/$A" -C ~/opt
ln -sfn ~/opt/grafana-${V} ~/opt/grafana
)
```

## Verify

```bash
~/opt/grafana/bin/grafana --version
```

## Start / stop

```bash
cd ~/opt/grafana && nohup ./bin/grafana server --homepath "$PWD" > ~/opt/grafana/grafana.log 2>&1 &
sleep 15; curl -s http://127.0.0.1:3000/api/health      # then open http://localhost:3000  (first login admin / admin - you must change it)
pkill -f 'bin/grafana' 
```

## Uninstall

```bash
pkill -f 'bin/grafana'; rm -rf ~/opt/grafana ~/opt/grafana-*
```

## Notes

- Data and settings are stored inside the Grafana folder (`~/opt/grafana/data`, `conf/custom.ini`).

---
[Back to the index](README.md)
