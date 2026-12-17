# Troubleshooting

**First step, always:** open the newest log in `logs/` (`ls -t logs | head -1`). Every command and its output is recorded there (secrets masked).

| Symptom | Likely cause | What to do |
|---|---|---|
| `NOT SUPPORTED: ... is not on the supported list` | unlisted distribution or too old a version | see [supported-operating-systems.md](supported-operating-systems.md); `ALLOW_UNSUPPORTED_OS=1 ./install.sh` tries anyway |
| `sudo authentication failed` / `sudo: command not found` | user cannot use sudo | run as a sudo-capable user, or as root |
| `Download failed: https://...` | no internet / proxy / DNS / a vendor changed a URL | `curl -I <url>`; check the security group's outbound rules; open an issue with the log |
| `CHECKSUM MISMATCH` | corrupt download or tampering | nothing was installed; retry once. If it repeats, do not override - investigate the network path |
| `Could not download the checksum file` | vendor moved/removed the checksum | retry later or set the version explicitly (`TOOL_VERSION=x.y.z`). `ALLOW_UNVERIFIED=1` skips this check (not recommended) |
| `Could not determine the latest ... version` | GitHub unreachable or rate-limited | set the tool's version variable, e.g. `HELM_VERSION=3.16.3` |
| `apt ... Could not get lock` | another package manager is running (often `unattended-upgrades` right after boot) | wait a minute and retry |
| `The repository ... is not signed` / key errors | vendor changed its signing key or your OS release is not yet published | check the vendor docs; the repo file is `/etc/apt/sources.list.d/<name>.list` or `/etc/yum.repos.d/<name>.repo` |
| `./install.sh: Permission denied` | executable bit lost (GitHub upload / ZIP) or the folder is owned by root | `bash install.sh`, or `chmod +x install.sh`; if the folder is root-owned: `sudo chown -R "$USER:$USER" <folder>` |
| `NO_PUBKEY ...` / `The repository ... is not signed` in an apt step | the vendor rotated its signing key, or has no packages for your OS release yet | the installer removes the broken repo again so other tools are unaffected; check the vendor's current install page and report the key URL in an issue. (Jenkins rotated its key in Dec 2025 - this version uses the 2026 key.) |
| Many tools fail in a row with `apt-get update` (exit 100) | one broken repository in `/etc/apt/sources.list.d/` poisons every later `apt-get update` | look at the first `E:` line in the log, remove that `.list` file (`sudo rm /etc/apt/sources.list.d/<name>.list`) and re-run the failed tools |
| `docker: permission denied` right after installing Docker | group membership applies at next login | log out/in, or `newgrp docker` |
| `command not found` for a freshly installed tool | `PATH` not refreshed | open a new shell, or `hash -r`; most tools go to `/usr/local/bin` |
| A service is installed but "not started" | systemd not running (container) or deliberately not started (Vault, ELK, Falco, Kafka) | follow the "Next steps" printed at the end of that tool's run |
| Elasticsearch fails to start | not enough RAM (<4 GB) | use a larger instance; check `journalctl -u elasticsearch` |
| `Python 3.x or newer is required` | OS repositories have no new enough Python | use a newer OS release (e.g. Ubuntu 22.04+, Amazon Linux 2023) |
| Tool shows `SKIPPED (prerequisite missing)` | e.g. `DD_API_KEY` not set for Datadog | provide the variable and run again |
| Everything shows "already installed" but you want a reinstall | detection found it | `./install.sh --force --select N` |

## Handy commands

```bash
./install.sh --check            # what is installed?
./install.sh --check 7,8,10     # only these
./install.sh --select 7 --dry-run   # what would run, without doing it
bash scripts/07-docker.sh --help    # options/variables for one tool
./tests/validate.sh             # self-test of the repository (installs nothing)
```

## Where things are changed

Backups of any config file the scripts replace are saved to `/var/backups/devops-tool-installation/`. Repository definitions are in `/etc/apt/sources.list.d/` (+ keys in `/etc/apt/keyrings/`) or `/etc/yum.repos.d/`.
