# 22 - GitLab CI/CD

**Administrator rights needed:** ✅ No - Everything runs in your home directory.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Downloads the GitLab Runner binary and runs it as your own user (a user-mode runner; no system service). It is not registered: you need a runner token from your GitLab project/group.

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
A="gitlab-runner-linux-${A_GO}"; U="https://gitlab-runner-downloads.s3.amazonaws.com/latest"
fv "$U/binaries/$A" "$T/$A" "$U/release.sha256" "binaries/$A" optional
inst "$T/$A" gitlab-runner
)
```

## Verify

```bash
gitlab-runner --version | head -3
```

## Register (with YOUR token) and run in user mode

```bash
mkdir -p ~/.gitlab-runner ~/gitlab-builds
gitlab-runner register --config ~/.gitlab-runner/config.toml --non-interactive \
  --url https://gitlab.com --token YOUR_RUNNER_AUTH_TOKEN --executor shell --builds-dir ~/gitlab-builds
nohup gitlab-runner run --config ~/.gitlab-runner/config.toml > ~/.gitlab-runner/runner.log 2>&1 &
```

## Uninstall

```bash
pkill -f 'gitlab-runner run'; rm -f ~/.local/bin/gitlab-runner
```

## Notes

- The checksum file is looked up on GitLab's download bucket; if it is not found the commands tell you and rely on HTTPS only.
- Runners execute CI job code - attach them only to projects you trust.

---
[Back to the index](README.md)
