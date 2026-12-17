# 23 - SonarQube

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

The SonarQube *server* needs a database and Java services and is not installed here. These commands install **SonarScanner CLI**, the client that sends analysis to your SonarQube/SonarCloud server. The scanner bundles its own Java.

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
VER=""      # empty = latest, or e.g. VER=6.2.1.4610
V="$(tag_of "" "$VER" SonarSource/sonar-scanner-cli)"
case "$A_GO" in amd64) P=x64 ;; arm64) P=aarch64 ;; esac
A="sonar-scanner-cli-${V}-linux-${P}.zip"; U="https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/$A"
fv "$U" "$T/$A" "$U.sha256" "$A" optional
unzip_to "$T/$A" ~/opt
ln -sfn ~/opt/sonar-scanner-${V}-linux-${P} ~/opt/sonar-scanner
chmod +x ~/opt/sonar-scanner/bin/* ~/opt/sonar-scanner/jre/bin/* 2>/dev/null || true
printf '#!/bin/sh\nexec "$HOME/opt/sonar-scanner/bin/sonar-scanner" "$@"\n' > "$T/sonar-scanner"
inst "$T/sonar-scanner"
)
```

## Verify

```bash
sonar-scanner --version | head -5
```

## Use it (token created in your SonarQube/SonarCloud account)

```bash
sonar-scanner -Dsonar.host.url=https://YOUR_SONAR_SERVER -Dsonar.token=YOUR_TOKEN -Dsonar.projectKey=YOUR_KEY
```

## Uninstall

```bash
rm -rf ~/opt/sonar-scanner*; rm -f ~/.local/bin/sonar-scanner
```

---
[Back to the index](README.md)
