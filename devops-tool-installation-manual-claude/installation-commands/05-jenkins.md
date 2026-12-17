# 05 - Jenkins

**Administrator rights needed:** ⚠️ Partly - The user-level part works without administrator rights; system-wide parts (system services, ports below 1024, OS packages) need an administrator.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem. The commands *for an administrator* were not run.

Runs Jenkins as your own user from the official `jenkins.war` (the Jenkins project's portable distribution) on a port above 1024, with Java 21 from conda-forge. No service is created, so it is not started at boot.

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
mm_install java21 "openjdk=21"
mkdir -p ~/opt/jenkins ~/jenkins_home
U="https://get.jenkins.io/war-stable/latest"
fv "$U/jenkins.war" ~/opt/jenkins/jenkins.war "$U/jenkins.war.sha256" jenkins.war optional
)
```

## Verify

```bash
~/.local/share/micromamba/envs/java21/bin/java -version 2>&1 | head -1
~/.local/share/micromamba/envs/java21/bin/java -jar ~/opt/jenkins/jenkins.war --version
```

## Start / stop

```bash
# start in the background on port 8080 (change --httpPort if it is taken)
JENKINS_HOME=~/jenkins_home nohup ~/.local/share/micromamba/envs/java21/bin/java -jar ~/opt/jenkins/jenkins.war --httpPort=8080 > ~/jenkins_home/jenkins.log 2>&1 &
sleep 40; cat ~/jenkins_home/secrets/initialAdminPassword      # one-time unlock password; then open http://localhost:8080
# stop
pkill -f 'opt/jenkins/jenkins.war' 
```

## If an administrator can help

```bash
# With administrator help, the packaged service (official repo + systemd) is the better long-term setup:
bash install.sh --select 5 -y        # from this repository, run by an administrator
```

## Uninstall

```bash
pkill -f 'opt/jenkins/jenkins.war'; rm -rf ~/opt/jenkins; micromamba env remove -y -n java21     # keep ~/jenkins_home if you want your jobs
```

## Notes

- Jenkins runs only while your session/process lives. Use `tmux` (option 1) or `nohup` as shown to keep it running after you log out (if your company policy allows long-running user processes).

---
[Back to the index](README.md)
