# 27 - OpenTelemetry

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Downloads the OpenTelemetry Collector (contrib) tarball from the official GitHub release (checksum verified) and runs it as your own user with a small starter configuration.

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
VER=""      # empty = latest, or e.g. VER=0.115.0
TAG="$(tag_of v "$VER" open-telemetry/opentelemetry-collector-releases)"; V="${TAG#v}"
A="otelcol-contrib_${V}_linux_${A_GO}.tar.gz"; B="https://github.com/open-telemetry/opentelemetry-collector-releases/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/$A.sha256" "$A"
tar -xzf "$T/$A" -C "$T" otelcol-contrib
inst "$T/otelcol-contrib"
mkdir -p ~/otelcol
if [ ! -e ~/otelcol/config.yaml ]; then
cat > ~/otelcol/config.yaml <<'EOF'
receivers:
  otlp:
    protocols:
      grpc: { endpoint: 127.0.0.1:4317 }
      http: { endpoint: 127.0.0.1:4318 }
exporters:
  debug: { verbosity: basic }
service:
  pipelines:
    traces:  { receivers: [otlp], exporters: [debug] }
    metrics: { receivers: [otlp], exporters: [debug] }
    logs:    { receivers: [otlp], exporters: [debug] }
EOF
fi
)
```

## Verify

```bash
otelcol-contrib --version
otelcol-contrib validate --config ~/otelcol/config.yaml && echo "config OK"
```

## Run / stop

```bash
nohup otelcol-contrib --config ~/otelcol/config.yaml > ~/otelcol/collector.log 2>&1 &
pkill -x otelcol-contrib
```

## Uninstall

```bash
pkill -x otelcol-contrib; rm -f ~/.local/bin/otelcol-contrib
```

## Notes

- The starter config listens on localhost only and just prints a summary. Replace the exporter with your backend.

---
[Back to the index](README.md)
