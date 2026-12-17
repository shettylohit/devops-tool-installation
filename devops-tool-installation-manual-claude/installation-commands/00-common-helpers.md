# 00 - Common helpers (paste once per terminal)

Every tool file in this folder uses a few small shell functions (`dl`, `fv`, `inst`, `tag_of`, ...). Paste the block below **once** into your `bash` terminal before using any tool file. It defines functions only: nothing is installed, nothing is written outside your home directory, and **no root or sudo is used**.

What the functions do:

| Function | Purpose |
|---|---|
| `dl URL FILE` | HTTPS-only download with retries |
| `fv URL FILE CHECKSUM_URL NAME` | download **and verify the vendor's SHA-256** (stops on mismatch) |
| `inst FILE [NAME]` | put a program into `~/.local/bin` |
| `tag_of PREFIX VERSION OWNER/REPO` | version tag to download (latest when `VERSION` is empty) |
| `unzip_to ZIP DIR` | unzip even when `unzip` is not installed |
| `mm_install ENV PKG...` / `mm_link ENV PROG...` | packages from conda-forge via `micromamba`, without root |
| `uv_setup` | installs `uv` (Python tooling) without root |

```bash
# ===== COMMON HELPERS - paste this whole block ONCE per terminal session (no root needed) =====
export PATH="$HOME/.local/bin:$PATH"
mkdir -p "$HOME/.local/bin" "$HOME/opt"

# CPU architecture names used by different vendors
case "$(uname -m)" in
  x86_64|amd64)  A_GO=amd64; A_UNAME=x86_64;  A_X64=x64   ;;
  aarch64|arm64) A_GO=arm64; A_UNAME=aarch64; A_X64=arm64 ;;
  *) echo "Unsupported CPU: $(uname -m)" ;;
esac
export A_GO A_UNAME A_X64

# dl URL FILE  - HTTPS-only download.   dlt URL - print a small remote text file.
dl()  { curl -fsSL --proto '=https' --tlsv1.2 --retry 3 --connect-timeout 20 -o "$2" "$1"; }
dlt() { curl -fsSL --proto '=https' --tlsv1.2 --retry 3 --connect-timeout 20 "$1"; }

# gh_latest OWNER/REPO - newest release tag (no GitHub API, so no rate limit)
gh_latest() { curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest" | sed 's|.*/||'; }
# tag_of PREFIX VERSION OWNER/REPO - tag for VERSION (adds PREFIX), or the latest tag when VERSION is empty
tag_of() { if [ -n "$2" ]; then printf '%s%s' "$1" "${2#v}"; else gh_latest "$3"; fi; }

# SHA-256 helpers
sha_ok() { [ "$(sha256sum "$1" | cut -d' ' -f1)" = "$2" ] && echo "checksum OK: $(basename "$1")" || { echo "CHECKSUM MISMATCH: $1" >&2; return 1; }; }
hash_from() { # hash_from CHECKSUM_FILE NAME -> the SHA-256 listed for NAME (or the only hash in a one-line file)
  local h
  h="$(awk -v n="$2" '{ for (i=2;i<=NF;i++){ f=$i; sub(/^\*/,"",f); sub(/^\.\//,"",f); if (f==n) { print tolower($1); exit } } }' "$1")"
  if [ -z "$h" ] && [ "$(grep -c . "$1")" = 1 ]; then h="$(awk '{print tolower($1); exit}' "$1")"; fi
  printf '%s' "$h"
}
# fv URL OUTFILE CHECKSUM_URL|- [NAME_IN_CHECKSUM_FILE] [optional]  - download AND verify the checksum
fv() {
  local url="$1" out="$2" sums="$3" name="${4:-$(basename "$2")}" mode="${5:-required}" s h
  dl "$url" "$out" || { echo "Download failed: $url" >&2; return 1; }
  if [ "$sums" = "-" ]; then echo "NOTE: the vendor publishes no checksum for this file; relying on HTTPS only." >&2; return 0; fi
  s="$(mktemp)"
  if ! dl "$sums" "$s" 2>/dev/null; then
    rm -f "$s"
    if [ "$mode" = optional ]; then echo "NOTE: checksum file not available ($sums); relying on HTTPS only." >&2; return 0; fi
    echo "Could not download the checksum file: $sums" >&2; return 1
  fi
  h="$(hash_from "$s" "$name")"; rm -f "$s"
  if [ -z "$h" ]; then
    if [ "$mode" = optional ]; then echo "NOTE: no checksum entry for $name; relying on HTTPS only." >&2; return 0; fi
    echo "No checksum entry for $name" >&2; return 1
  fi
  sha_ok "$out" "$h"
}

# inst FILE [NAME] - put an executable into ~/.local/bin
inst() { install -D -m 0755 "$1" "$HOME/.local/bin/${2:-$(basename "$1")}" && echo "installed: $HOME/.local/bin/${2:-$(basename "$1")}"; }
# unzip_to ZIP DIR - works even when 'unzip' is not installed
unzip_to() {
  mkdir -p "$2"
  if command -v unzip >/dev/null 2>&1; then unzip -q -o "$1" -d "$2"
  elif command -v bsdtar >/dev/null 2>&1; then bsdtar -xf "$1" -C "$2"
  elif command -v python3 >/dev/null 2>&1; then python3 -m zipfile -e "$1" "$2"
  else echo "Need unzip, bsdtar or python3 to extract .zip files" >&2; return 1; fi
}
# need CMD... - check that required commands exist
need() { local m=0 c; for c in "$@"; do command -v "$c" >/dev/null 2>&1 || { echo "Missing required command: $c" >&2; m=1; }; done; return $m; }

# uv ships its own certificate list; on company networks that inspect TLS it must use the system certificates instead
export UV_NATIVE_TLS=1 UV_SYSTEM_CERTS=1

# Node.js/npm also ignore the system certificate store by default; point them at it (Debian/Ubuntu or RHEL-family path)
export NODE_USE_SYSTEM_CA=1
if   [ -r /etc/ssl/certs/ca-certificates.crt ]; then export NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt
elif [ -r /etc/pki/tls/certs/ca-bundle.crt ];   then export NODE_EXTRA_CA_CERTS=/etc/pki/tls/certs/ca-bundle.crt; fi

# --- uv: Python/pip tooling without root (official astral-sh release, checksum verified) ---
uv_setup() {
  command -v uv >/dev/null 2>&1 && return 0
  local t="uv-${A_UNAME}-unknown-linux-gnu.tar.gz" u="https://github.com/astral-sh/uv/releases/latest/download" d
  d="$(mktemp -d)"
  fv "$u/$t" "$d/$t" "$u/$t.sha256" "$t" || { rm -rf "$d"; return 1; }
  tar -xzf "$d/$t" -C "$d" && install -m 0755 -t "$HOME/.local/bin" "$d"/uv-*/uv "$d"/uv-*/uvx
  rm -rf "$d"
}

# --- micromamba: conda-forge packages (git, nginx, java, ...) without root ---
export MAMBA_ROOT_PREFIX="$HOME/.local/share/micromamba"
mm_setup() {
  [ -x "$HOME/.local/bin/micromamba" ] && return 0
  local f="micromamba-linux-64" u="https://github.com/mamba-org/micromamba-releases/releases/latest/download" d
  [ "$A_GO" = arm64 ] && f="micromamba-linux-aarch64"
  d="$(mktemp -d)"
  fv "$u/$f" "$d/$f" "$u/$f.sha256" "$f" && install -m 0755 "$d/$f" "$HOME/.local/bin/micromamba"
  local rc=$?; rm -rf "$d"; return $rc
}
mm_install() { # mm_install ENV PACKAGE...
  local env="$1"; shift
  mm_setup || return 1
  if [ -d "$MAMBA_ROOT_PREFIX/envs/$env" ]; then micromamba install -y -q -n "$env" -c conda-forge --override-channels "$@"
  else micromamba create -y -q -n "$env" -c conda-forge --override-channels "$@"; fi
}
mm_link() { # mm_link ENV PROGRAM... - make programs of an environment available in ~/.local/bin
  local env="$1" b; shift
  for b in "$@"; do
    [ -x "$MAMBA_ROOT_PREFIX/envs/$env/bin/$b" ] && ln -sfn "$MAMBA_ROOT_PREFIX/envs/$env/bin/$b" "$HOME/.local/bin/$b" && echo "linked: $b" || echo "not found in environment: $b" >&2
  done
}

need curl tar gzip sha256sum && echo "Helpers loaded. Binaries will be installed into $HOME/.local/bin"
# ===== END OF COMMON HELPERS =====
```

## Make `~/.local/bin` permanent (optional)

Without this, repeat the first line of the helpers in every new terminal. This edits only **your own** `~/.bashrc`:

```bash
# Make ~/.local/bin permanent for future terminals (edits only YOUR ~/.bashrc)
grep -qs '\.local/bin' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
```

## Check that it worked

```bash
type dl fv inst tag_of unzip_to >/dev/null && echo "helpers are loaded"; echo "$PATH" | tr ":" "\n" | head -3
```

---
[Back to the index](README.md)
