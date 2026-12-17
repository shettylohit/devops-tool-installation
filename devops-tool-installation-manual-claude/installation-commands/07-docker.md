# 07 - Docker

**Administrator rights needed:** ❌ Yes - This cannot be done without administrator rights. Below are what you *can* do, and the exact commands to give to an administrator.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem. The commands *for an administrator* were not run.

The Docker *daemon* needs administrator rights. Without them you have three options: (A) **rootless Docker** - works only if an administrator has already enabled `newuidmap`/`newgidmap` and `/etc/subuid` for your user; (B) just the **Docker CLI** to talk to a daemon on another machine; (C) hand the commands below to an administrator.

## Before you start

1. Use a `bash` terminal (type `bash` first if your shell is something else).
2. Paste the **[common helpers](00-common-helpers.md)** block once in that terminal (it only defines small functions; it installs nothing and needs no root).
3. Behind a company proxy? See *Proxy and certificates* in the [README](README.md).

## Install (no root)

Paste the whole block. It runs in a protected subshell: if a step fails it stops and your terminal stays open.

```bash
# --- Option A: rootless Docker (check the prerequisites first) ---
command -v newuidmap newgidmap && grep "^$USER:" /etc/subuid /etc/subgid && echo "prerequisites look OK" || echo "Prerequisites missing: ask an administrator for the 'uidmap' package and subuid/subgid entries for $USER"

( set -euo pipefail
  T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
  B="https://download.docker.com/linux/static/stable/$A_UNAME"
  V="$(dlt "$B/" | grep -Eo 'docker-[0-9]+\.[0-9]+\.[0-9]+\.tgz' | sort -V | tail -n 1 | sed 's/^docker-//; s/\.tgz$//')"
  echo "Docker $V"
  dl "$B/docker-$V.tgz" "$T/docker.tgz"; dl "$B/docker-rootless-extras-$V.tgz" "$T/extras.tgz"
  tar -xzf "$T/docker.tgz" -C "$T"; tar -xzf "$T/extras.tgz" -C "$T"
  mkdir -p ~/bin ~/.local/bin; cp "$T"/docker/* "$T"/docker-rootless-extras/* ~/bin/
  ln -sfn ~/bin/docker ~/.local/bin/docker
)
```

## Verify

```bash
~/bin/docker --version
```

## Option A: start the rootless daemon (needs the prerequisites above)

```bash
export PATH="$HOME/bin:$PATH" DOCKER_HOST="unix:///run/user/$(id -u)/docker.sock"
nohup ~/bin/dockerd-rootless.sh > ~/dockerd-rootless.log 2>&1 &
sleep 8; docker run --rm hello-world
```

## Option B: CLI only, talking to a remote Docker host

```bash
# the 'docker' client from Option A is enough; point it at a daemon you are allowed to use:
export DOCKER_HOST="ssh://user@remote-host"
docker ps
```

## Option C: commands for an administrator

```bash
# Debian / Ubuntu
sudo apt-get update && sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
. /etc/os-release
sudo curl -fsSL "https://download.docker.com/linux/$ID/gpg" -o /etc/apt/keyrings/docker.asc
echo "deb [signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/$ID $VERSION_CODENAME stable" | sudo tee /etc/apt/sources.list.d/docker.list
sudo apt-get update && sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
# RHEL / Rocky / Alma
sudo curl -fsSL https://download.docker.com/linux/centos/docker-ce.repo -o /etc/yum.repos.d/docker-ce.repo     # use .../linux/rhel/... on RHEL itself
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin && sudo systemctl enable --now docker
# Amazon Linux
sudo dnf install -y docker && sudo systemctl enable --now docker          # Amazon Linux 2: sudo yum install -y docker
# let a user run docker without sudo (this is root-equivalent!)
sudo usermod -aG docker USERNAME
```

## Uninstall

```bash
rm -f ~/.local/bin/docker; rm -rf ~/bin/docker* ~/bin/containerd* ~/bin/runc ~/bin/rootlesskit* ~/bin/vpnkit ~/bin/dind ~/bin/ctr ~/bin/slirp4netns
```

## Notes

- The static download page publishes no checksums; the download is protected by HTTPS only.
- Rootless Docker has limits (no privileged ports < 1024, some storage drivers). See docs.docker.com/engine/security/rootless/.

---
[Back to the index](README.md)
