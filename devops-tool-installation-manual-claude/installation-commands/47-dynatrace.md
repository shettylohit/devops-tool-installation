# 47 - Dynatrace

**Administrator rights needed:** ⚠️ Partly - The user-level part works without administrator rights; system-wide parts (system services, ports below 1024, OS packages) need an administrator.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

Installs the **Monaco** CLI (Dynatrace configuration as code), checksum verified, without root. **OneAgent** (the host agent) is a system installer that needs administrator rights and your environment URL and a PaaS token; the steps for an administrator are below.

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
VER=""      # empty = latest, or e.g. VER=2.32.0
TAG="$(tag_of v "$VER" Dynatrace/dynatrace-configuration-as-code)"
A="monaco-linux-${A_GO}"; B="https://github.com/Dynatrace/dynatrace-configuration-as-code/releases/download/$TAG"
fv "$B/$A" "$T/$A" "$B/$A.sha256" "$A"
inst "$T/$A" monaco
)
```

## Verify

```bash
monaco version
```

## OneAgent - commands for an administrator (use your own URL and token)

```bash
ENV_URL="https://YOUR_ENV_ID.live.dynatrace.com"; TOKEN="YOUR_PAAS_TOKEN"
T="$(mktemp -d)"; cd "$T"
curl -fsSL -H "Authorization: Api-Token $TOKEN" -o Dynatrace-OneAgent.sh "$ENV_URL/api/v1/deployment/installer/agent/unix/default/latest?arch=x86"     # arch=arm on ARM servers
curl -fsSL -o dt-root.cert.pem https://ca.dynatrace.com/dt-root.cert.pem
( echo 'Content-Type: multipart/signed; protocol="application/x-pkcs7-signature"; micalg="sha-256"; boundary="--SIGNED-INSTALLER"'; echo; echo; echo '----SIGNED-INSTALLER'; cat Dynatrace-OneAgent.sh ) | openssl cms -verify -CAfile dt-root.cert.pem > /dev/null && echo "signature OK"
sudo /bin/sh Dynatrace-OneAgent.sh
```

## Uninstall

```bash
rm -f ~/.local/bin/monaco
```

## Notes

- The OneAgent installer's signature is verified with Dynatrace's root certificate before it is run (Dynatrace's documented procedure).

---
[Back to the index](README.md)
