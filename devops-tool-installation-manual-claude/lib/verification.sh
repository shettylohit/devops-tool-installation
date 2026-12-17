#!/usr/bin/env bash
# =============================================================================
# lib/verification.sh - Version output and checksum verification helpers.
#
# SOURCED by lib/common.sh.
# =============================================================================

[[ -n "${_VERIFY_LOADED:-}" ]] && return 0
_VERIFY_LOADED=1

# first_line - print only the first line read from stdin.
# It drains the rest of the input on purpose: with "set -o pipefail" a pipe
# such as "cmd | head -1" can make "cmd" die with SIGPIPE and look like a
# failure. Reading everything avoids that.
first_line() {
  local l=""
  IFS= read -r l || true
  cat >/dev/null
  printf '%s' "$l"
}

# sha256_of FILE - print the SHA-256 digest of a file.
sha256_of() { sha256sum "$1" | awk '{print $1}'; }

# sha512_of FILE - print the SHA-512 digest of a file.
sha512_of() { sha512sum "$1" | awk '{print $1}'; }

# verify_sha256 FILE EXPECTED_HASH - fail loudly if the digest does not match.
verify_sha256() {
  local file="$1" expected actual
  expected="$(printf '%s' "$2" | tr 'A-F' 'a-f')"
  actual="$(sha256_of "$file")"
  if [[ "$actual" == "$expected" ]]; then
    log_ok "SHA-256 checksum verified for $(basename "$file")"
  else
    log_error "CHECKSUM MISMATCH for $(basename "$file")"
    log_error "  expected: $expected"
    log_error "  actual:   $actual"
    log_error "The download is corrupt or has been tampered with. Nothing was installed."
    return 1
  fi
}

# verify_sha512 FILE EXPECTED_HASH - same as above for SHA-512.
verify_sha512() {
  local file="$1" expected actual
  expected="$(printf '%s' "$2" | tr 'A-F' 'a-f')"
  actual="$(sha512_of "$file")"
  if [[ "$actual" == "$expected" ]]; then
    log_ok "SHA-512 checksum verified for $(basename "$file")"
  else
    log_error "CHECKSUM MISMATCH for $(basename "$file")"
    log_error "  expected: $expected"
    log_error "  actual:   $actual"
    return 1
  fi
}

# extract_hash CHECKSUM_FILE FILENAME - find the SHA-256 for FILENAME.
# Understands the common formats:
#   "<hash>  <file>"   "<hash> *<file>"   "SHA256 (<file>) = <hash>"
# and a file that contains nothing but a single hash.
extract_hash() {
  local sums="$1" name="$2" h
  h="$(awk -v n="$name" '
    {
      found = 0
      for (i = 1; i <= NF; i++) {
        f = $i; sub(/^\*/, "", f); sub(/^\.\//, "", f)
        if (f == n || f == "(" n ")") found = 1
      }
      if (found) {
        for (i = 1; i <= NF; i++)
          if (length($i) == 64 && $i ~ /^[A-Fa-f0-9]+$/) { print tolower($i); exit }
      }
    }' "$sums")"
  if [[ -z "$h" ]] && [[ "$(grep -c . "$sums" || true)" -eq 1 ]]; then
    h="$(awk '{ for (i = 1; i <= NF; i++) if (length($i) == 64 && $i ~ /^[A-Fa-f0-9]+$/) { print tolower($i); exit } }' "$sums")"
  fi
  [[ -n "$h" ]] || return 1
  printf '%s' "$h"
}

# extract_hash_sha512 CHECKSUM_FILE - SHA-512 from either "<hash>  <file>" or
# the older multi-line Apache layout "<file>: AAAA BBBB ...".
extract_hash_sha512() {
  local h
  h="$(awk '{ for (i = 1; i <= NF; i++) if (length($i) == 128 && $i ~ /^[A-Fa-f0-9]+$/) { print tolower($i); exit } }' "$1")"
  if [[ -z "$h" ]]; then
    h="$(sed -E 's/^[^:]*://' "$1" | tr -d ' \n\r' | tr 'A-F' 'a-f')"
  fi
  [[ "${#h}" -eq 128 ]] || return 1
  printf '%s' "$h"
}

# version_ge A B - succeed if version A >= version B (uses sort -V).
version_ge() {
  [[ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | sed -n '1p')" == "$2" ]]
}
