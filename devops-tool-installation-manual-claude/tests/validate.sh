#!/usr/bin/env bash
# =============================================================================
# tests/validate.sh - Safe self-test of the repository. Installs NOTHING.
#
#   ./tests/validate.sh
#
# Checks: all 50 scripts exist and match the registry, bash -n on every shell
# file, executable bits, --help / --list / --check, input validation, duplicate
# handling, and that only the selected tools run (using stub scripts in a
# temporary copy of the repository), plus README <-> registry consistency.
# =============================================================================
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0; FAIL=0
ok()   { PASS=$((PASS + 1)); printf '  [PASS] %s\n' "$1"; }
bad()  { FAIL=$((FAIL + 1)); printf '  [FAIL] %s\n' "$1"; }
check() { # description, command...
  local d="$1"; shift
  if "$@" >/dev/null 2>&1; then ok "$d"; else bad "$d"; fi
}

# shellcheck source=lib/tools.sh
REPO_ROOT="$ROOT"; . "$ROOT/lib/tools.sh"

echo "1. Scripts and registry"
[[ "$TOOL_COUNT" -eq 50 ]] && ok "registry lists 50 tools" || bad "registry lists $TOOL_COUNT tools"
for (( n = 1; n <= TOOL_COUNT; n++ )); do
  f="$(tool_script_path "$n")"
  if [[ ! -f "$f" ]]; then bad "#$n script missing: $f"; continue; fi
  num="$(sed -n 's/^TOOL_NUM=\([0-9]*\).*/\1/p' "$f" | sed -n '1p')"
  name="$(sed -n 's/^TOOL_NAME="\(.*\)"$/\1/p' "$f" | sed -n '1p')"
  if [[ "$num" == "$n" && "$name" == "${TOOL_NAME_OF[$n]}" ]]; then :; else bad "#$n mismatch: script says '$num/$name', registry says '${TOOL_NAME_OF[$n]}'"; fi
done
(( FAIL == 0 )) && ok "all 50 scripts exist and TOOL_NUM/TOOL_NAME match the registry"
count="$(find "$ROOT/scripts" -maxdepth 1 -name '[0-9][0-9]-*.sh' | wc -l)"
[[ "$count" -eq 50 ]] && ok "scripts/ contains exactly 50 numbered scripts" || bad "scripts/ contains $count scripts"

echo "2. Syntax and permissions"
synfail=0
for f in "$ROOT"/install.sh "$ROOT"/lib/*.sh "$ROOT"/scripts/*.sh "$ROOT"/tests/*.sh; do
  bash -n "$f" 2>/dev/null || { bad "bash -n failed: $f"; synfail=1; }
done
(( synfail == 0 )) && ok "bash -n passes for every shell file"
permfail=0
for f in "$ROOT"/install.sh "$ROOT"/scripts/*.sh "$ROOT"/tests/*.sh; do
  [[ -x "$f" ]] || { bad "not executable: $f"; permfail=1; }
done
(( permfail == 0 )) && ok "install.sh, scripts/*.sh and tests/*.sh are executable"
for f in "$ROOT"/scripts/*.sh; do
  grep -q '^tool_main "\$@"' "$f" && grep -q '^tool_install()' "$f" && grep -q '^tool_version()' "$f" || { bad "$(basename "$f") lacks tool_main/tool_install/tool_version"; permfail=1; }
done
(( permfail == 0 )) && ok "every script defines tool_version, tool_install and calls tool_main"
if grep -rEn 'not implemented|TODO|FIXME|placeholder' "$ROOT/scripts" >/dev/null 2>&1; then bad "placeholder text found in scripts"; else ok "no placeholder text in scripts"; fi

echo "3. install.sh options"
check "--help works" "$ROOT/install.sh" --help
check "--list works" "$ROOT/install.sh" --list
list_out="$("$ROOT/install.sh" --list)"
[[ "$(grep -cE '^ ?[0-9]+\. ' <<< "$list_out")" -eq 50 ]] && ok "--list prints 50 numbered entries" || bad "--list entry count wrong"
grep -q '^ 7\. Docker$' <<< "$list_out" && grep -q '^50\. Kubecost$' <<< "$list_out" && ok "numbering: 7=Docker, 50=Kubecost" || bad "numbering mismatch in --list"
check "--check 7,8 works" "$ROOT/install.sh" --check 7,8
if "$ROOT/install.sh" --select 0,51,abc -y -n >/dev/null 2>&1; then bad "invalid numbers were accepted"; else ok "invalid numbers are rejected (exit non-zero)"; fi
if "$ROOT/install.sh" --bogus >/dev/null 2>&1; then bad "unknown option accepted"; else ok "unknown option rejected"; fi

echo "4. Selection logic with stub scripts (nothing is installed)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp -r "$ROOT/install.sh" "$ROOT/lib" "$TMP/"; mkdir -p "$TMP/scripts" "$TMP/logs"
for (( n = 1; n <= TOOL_COUNT; n++ )); do
  stub="$TMP/scripts/$(printf '%02d' "$n")-${TOOL_SLUG[$n]}.sh"
  cat > "$stub" <<EOF
#!/usr/bin/env bash
case "\${1:-}" in
  --version-only) echo "stub-$n"; exit 0 ;;
esac
echo "STUB-RAN-$n"
exit 0
EOF
  chmod +x "$stub"
done
out="$("$TMP/install.sh" --select 7,8,15,10,16 -y 2>&1)"
ran="$(grep -o 'STUB-RAN-[0-9]*' <<< "$out" | tr '\n' ' ')"
[[ "$ran" == "STUB-RAN-7 STUB-RAN-8 STUB-RAN-15 STUB-RAN-10 STUB-RAN-16 " ]] && ok "7,8,15,10,16 runs exactly those five tools, in that order" || bad "unexpected run list: $ran"
out="$("$TMP/install.sh" --select 7 -y 2>&1)"
[[ "$(grep -c 'STUB-RAN' <<< "$out")" -eq 1 ]] && ok "'7' runs exactly one tool" || bad "'7' ran more than one tool"
out="$("$TMP/install.sh" --select '7, 7,8,07' -y 2>&1)"
[[ "$(grep -c 'STUB-RAN' <<< "$out")" -eq 2 ]] && grep -q 'Duplicate number' <<< "$out" && ok "duplicates ignored with a notice (7, 7,8,07 -> 7 and 8)" || bad "duplicate handling wrong"
out="$(printf '99\nabc\n\n7,8\nn\n' | "$TMP/install.sh" 2>&1)"
grep -q 'Invalid selection: 99' <<< "$out" && grep -q 'Invalid selection: abc' <<< "$out" && ok "interactive menu re-prompts after invalid input" || bad "interactive invalid input not handled"
grep -q 'Cancelled' <<< "$out" && ! grep -q 'STUB-RAN' <<< "$out" && ok "answering 'n' installs nothing" || bad "'n' did not cancel"
out="$(printf '7,8\ny\n' | "$TMP/install.sh" 2>&1)"
[[ "$(grep -c 'STUB-RAN' <<< "$out")" -eq 2 ]] && grep -q 'You selected 2 tool' <<< "$out" && ok "interactive 7,8 + y runs exactly two tools after showing the confirmation" || bad "interactive run wrong"
grep -q 'Your selection:' <<< "$out" && ok "menu shows the 'Your selection:' prompt" || bad "prompt missing"
out="$("$TMP/install.sh" --select 7,8 -y -n 2>&1)"
grep -q 'would run: bash scripts/07-docker.sh' <<< "$out" && ! grep -q 'STUB-RAN' <<< "$out" && ok "--dry-run runs nothing" || bad "--dry-run executed scripts"
# a failing tool must not stop the others
cat > "$TMP/scripts/07-docker.sh" <<'EOF'
#!/usr/bin/env bash
case "${1:-}" in --version-only) exit 1 ;; esac
echo "STUB-FAIL-7"; exit 1
EOF
out="$("$TMP/install.sh" --select 7,8 -y 2>&1)"; rc=$?
grep -q 'STUB-RAN-8' <<< "$out" && grep -q 'FAILED' <<< "$out" && [[ $rc -ne 0 ]] && ok "a failing tool is reported and the next tool still runs" || bad "failure handling wrong (rc=$rc)"

echo "5. README consistency"
if [[ -f "$ROOT/README.md" ]]; then
  miss=0
  for (( n = 1; n <= TOOL_COUNT; n++ )); do
    grep -qE "^\| ${n} \| ${TOOL_NAME_OF[$n]//\//\\/} \|" "$ROOT/README.md" || { bad "README row missing/wrong for #$n ${TOOL_NAME_OF[$n]}"; miss=1; }
  done
  (( miss == 0 )) && ok "README table matches the registry for all 50 tools"
else
  bad "README.md missing"
fi
for f in LICENSE .gitignore logs/.gitkeep docs/prerequisites.md docs/supported-operating-systems.md docs/troubleshooting.md; do
  [[ -f "$ROOT/$f" ]] && ok "$f present" || bad "$f missing"
done

echo "6. installation-commands (copy-paste folder)"
IC="$ROOT/installation-commands"
if [[ -d "$IC" ]]; then
  icfail=0
  for (( n = 1; n <= TOOL_COUNT; n++ )); do
    f="$IC/$(printf '%02d' "$n")-${TOOL_SLUG[$n]}.md"
    [[ -f "$f" ]] || { bad "missing $f"; icfail=1; continue; }
    grep -q "^# $(printf '%02d' "$n") - ${TOOL_NAME_OF[$n]}\$" "$f" || { bad "wrong title in $(basename "$f")"; icfail=1; }
  done
  (( icfail == 0 )) && ok "50 command files exist and match the registry numbers and names"
  [[ -f "$IC/00-common-helpers.md" && -f "$IC/README.md" ]] && ok "00-common-helpers.md and README.md present" || bad "helpers/README missing in installation-commands"
  # extract a fenced bash block that follows a given "## <heading>" line
  extract() { awk -v h="$2" '/^## /{sec=$0} index(sec,"## " h)==1 && /^```bash$/{inb=1;next} inb && /^```$/{inb=0} inb{print}' "$1"; }
  helpers="$(awk '/^```bash$/{inb=1;next} inb && /^```$/{exit} inb{print}' "$IC/00-common-helpers.md")"
  [[ -n "$helpers" ]] && bash -n <<< "$helpers" 2>/dev/null && ok "helpers block passes bash -n" || bad "helpers block syntax error"
  sudofail=0; synfail2=0
  for f in "$IC"/[0-9][0-9]-*.md; do
    [[ "$(basename "$f")" == 00-* ]] && continue
    blk="$(extract "$f" Install)"
    if grep -Eq '(^|[^A-Za-z])sudo([^A-Za-z]|$)' <<< "$blk"; then bad "sudo found in the no-root Install block of $(basename "$f")"; sudofail=1; fi
    for h in Install Verify; do
      b="$(extract "$f" "$h")"
      if [[ -n "$b" ]] && ! bash -n <<< "$helpers"$'\n'"$b" 2>/dev/null; then bad "$h block syntax error in $(basename "$f")"; synfail2=1; fi
    done
    [[ -n "$(extract "$f" Verify)" ]] || { bad "no Verify block in $(basename "$f")"; synfail2=1; }
  done
  (( sudofail == 0 )) && ok "no 'sudo' in any no-root Install block"
  (( synfail2 == 0 )) && ok "every Install and Verify block passes bash -n and every file has a Verify block"
else
  bad "installation-commands folder missing"
fi

echo
echo "Result: $PASS passed, $FAIL failed"
(( FAIL == 0 ))
