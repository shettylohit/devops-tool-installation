# 31 - Postman

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64).

The Postman desktop app is graphical and not suitable for a headless server. The no-root alternative that works everywhere is **Newman**, Postman's open-source collection runner (installed with Node.js from conda-forge and npm into your home directory). If your network allows it, Postman's own CLI is shown as a second option.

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
mm_install node-env nodejs
mm_link node-env node npm npx
npm config set prefix "$HOME/.local"
npm install -g newman
)
```

## Verify

```bash
node --version; newman --version
```

## Run a collection

```bash
newman run my-collection.json -e my-environment.json
```

## Optional: Postman CLI (check Postman's current docs if this URL changes)

```bash
( set -euo pipefail; T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
  if [ "$A_GO" = amd64 ]; then P=linux64; else P=linux_arm64; fi
  dl "https://dl-cli.pstmn.io/download/latest/$P" "$T/postman-cli.tar.gz"
  mkdir -p "$T/x" && tar -xzf "$T/postman-cli.tar.gz" -C "$T/x" && ls "$T/x"
  # copy the extracted executable (named postman-cli or postman) into ~/.local/bin:
  f="$(find "$T/x" -type f -perm -u+x | head -n 1)"; inst "$f" postman )
```

## Uninstall

```bash
npm uninstall -g newman; rm -f ~/.local/bin/{node,npm,npx}; micromamba env remove -y -n node-env
```

## Notes

- Postman's own CLI installer script writes to `/usr/local/bin`, which needs root, so it is not used here. The Postman CLI archive layout is not verified by this project; Newman is.

---
[Back to the index](README.md)
