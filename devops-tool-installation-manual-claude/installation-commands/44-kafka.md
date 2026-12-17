# 44 - Kafka

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Downloads Apache Kafka from the Apache servers (SHA-512 verified) into `~/opt` with Java 21 from conda-forge, and shows how to start a single-node KRaft broker as your own user.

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
VER=""      # empty = latest on downloads.apache.org, or e.g. VER=4.0.0
mm_install java21 "openjdk=21"
if [ -z "$VER" ]; then VER="$(dlt https://downloads.apache.org/kafka/ | grep -Eo 'href="[0-9]+\.[0-9]+\.[0-9]+/"' | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | sort -V | tail -n 1)"; fi
A="kafka_2.13-${VER}.tgz"
B="https://downloads.apache.org/kafka/$VER"; dl "$B/$A.sha512" "$T/$A.sha512" 2>/dev/null || B="https://archive.apache.org/dist/kafka/$VER"
dl "$B/$A" "$T/$A"; dl "$B/$A.sha512" "$T/$A.sha512"
# the .sha512 file is either "<hash>  <file>" or the older wrapped "<file>: AAAA BBBB ..." layout
H="$(awk '{for(i=1;i<=NF;i++) if(length($i)==128 && $i ~ /^[0-9A-Fa-f]+$/){print tolower($i); exit}}' "$T/$A.sha512")"
[ -n "$H" ] || H="$(sed -E 's/^[^:]*://' "$T/$A.sha512" | tr -d ' \n\r' | tr 'A-F' 'a-f')"
[ "$(sha512sum "$T/$A" | cut -d' ' -f1)" = "$H" ] && echo "checksum OK: $A" || { echo "CHECKSUM MISMATCH: $A"; exit 1; }
tar -xzf "$T/$A" -C ~/opt
ln -sfn ~/opt/kafka_2.13-${VER} ~/opt/kafka
)
```

## Verify

```bash
export JAVA_HOME=~/.local/share/micromamba/envs/java21 PATH=~/.local/share/micromamba/envs/java21/bin:$PATH
~/opt/kafka/bin/kafka-topics.sh --version
```

## Start a single-node broker (KRaft) - follow https://kafka.apache.org/quickstart for your version

```bash
export PATH=~/.local/share/micromamba/envs/java21/bin:$PATH
cd ~/opt/kafka
ID="$(bin/kafka-storage.sh random-uuid)"
bin/kafka-storage.sh format --standalone -t "$ID" -c config/server.properties     # Kafka 4.x; for 3.x use config/kraft/server.properties and no --standalone
nohup bin/kafka-server-start.sh config/server.properties > ~/opt/kafka/kafka.log 2>&1 &
```

## Uninstall

```bash
pkill -f kafka.Kafka; rm -rf ~/opt/kafka ~/opt/kafka_2.13-*
```

## Notes

- The checksum check handles both layouts of Apache's `.sha512` files and stops on any mismatch.
- A default Kafka broker has no authentication or encryption - keep it on localhost.

---
[Back to the index](README.md)
