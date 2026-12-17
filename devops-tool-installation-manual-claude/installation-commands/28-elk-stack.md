# 28 - ELK Stack

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Downloads the official Elasticsearch, Logstash and Kibana tarballs from `artifacts.elastic.co` into `~/opt` (SHA-512 verified) and shows how to run them as your own user. Needs about 4 GB RAM or more.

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
VER=""      # empty = latest, or e.g. VER=9.1.2
TAG="$(tag_of v "$VER" elastic/elasticsearch)"; V="${TAG#v}"
for p in elasticsearch kibana logstash; do
  A="$p-$V-linux-$A_UNAME.tar.gz"; U="https://artifacts.elastic.co/downloads/$p"
  dl "$U/$A" "$T/$A"; dl "$U/$A.sha512" "$T/$A.sha512"
  ( cd "$T" && sha512sum -c "$A.sha512" )
  tar -xzf "$T/$A" -C ~/opt
  ln -sfn ~/opt/$p-$V ~/opt/$p
done
)
```

## Verify

```bash
~/opt/elasticsearch/bin/elasticsearch --version
~/opt/kibana/bin/kibana --version
~/opt/logstash/bin/logstash --version
```

## Run Elasticsearch (development settings, single node)

```bash
# the 'elastic' password is printed ONCE on first start - copy it from the terminal output
nohup ~/opt/elasticsearch/bin/elasticsearch -E node.store.allow_mmap=false -E discovery.type=single-node > ~/opt/elasticsearch/es.log 2>&1 &
sleep 60; grep -i -m1 "password" ~/opt/elasticsearch/es.log || true
```

## Run Kibana

```bash
~/opt/elasticsearch/bin/elasticsearch-create-enrollment-token -s kibana     # copy the token
nohup ~/opt/kibana/bin/kibana > ~/opt/kibana/kibana.log 2>&1 &
# open http://localhost:5601 and paste the token
```

## Uninstall

```bash
pkill -f elasticsearch; pkill -f kibana; pkill -f logstash; rm -rf ~/opt/elasticsearch* ~/opt/kibana* ~/opt/logstash*
```

## Notes

- `node.store.allow_mmap=false` is used because only an administrator can raise `vm.max_map_count`; it is fine for development, not for production.
- Elastic's download host provides a `.sha512` next to every file; the commands stop if it does not match.

---
[Back to the index](README.md)
