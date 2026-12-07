#!/usr/bin/env bash
# Required release gate. Missing compilers, runtimes, or test dependencies are failures, never skips.
set -euo pipefail
cd "$(dirname "$0")/.."
PYTHON="${PYTHON:-python3}"
SCRIPT="Enkaisy_Combined_UI_v4_2.lua"

printf '\n== Required behavior-test runtime ==\n'
"$PYTHON" -c 'import lupa' || { echo "FAIL: install requirements-dev.txt (lupa is mandatory)" >&2; exit 1; }

printf '\n== Compile every tracked Luau/Lua source ==\n'
mapfile -d '' LUA_FILES < <(find . -type f \( -name '*.lua' -o -name '*.luau' \) \
  ! -path './.git/*' ! -path './backups/*' -print0 | sort -z)
if ((${#LUA_FILES[@]} == 0)); then echo "FAIL: no Luau sources found" >&2; exit 1; fi
"$PYTHON" tools/luau_check.py "${LUA_FILES[@]}"

printf '\n== Declaration and size checks ==\n'
"$PYTHON" tools/declared_before_use.py "$SCRIPT"
"$PYTHON" tools/declared_before_use.py FPS_Unlocker_Mobile_v2_2.lua
"$PYTHON" tools/limit_locals.py "$SCRIPT" > /tmp/unicrase-locals.txt
if grep -qiE 'too many locals|exceeds.*local|превыш.*локал' /tmp/unicrase-locals.txt; then
  cat /tmp/unicrase-locals.txt
  echo "FAIL: local count limit" >&2
  exit 1
fi

printf '\n== Full unit and behavior suite ==\n'
"$PYTHON" -m unittest discover -s tests -p 'test_*.py' -q

printf '\n== Headless launch and UI/frame-loop emulation (not Roblox Runtime) ==\n'
EMU_NO_STRESS=1 "$PYTHON" tools/emulate.py "$SCRIPT" > /tmp/unicrase-emulate.log 2>&1 || {
  tail -n 60 /tmp/unicrase-emulate.log
  echo "FAIL: local emulation" >&2
  exit 1
}
grep -q 'STARTMAIN OK' /tmp/unicrase-emulate.log
grep -q 'кадровый цикл (всё включено): OK' /tmp/unicrase-emulate.log
echo "PASS: headless emulation; this is not Roblox Runtime testing"

printf '\n== Optional API dump ==\n'
if [[ -f .cache/Mini-API-Dump.json ]]; then
  "$PYTHON" tools/roblox_api_check.py "$SCRIPT"
else
  echo "NOT RUN: .cache/Mini-API-Dump.json unavailable; Roblox API-dump comparison is external to this checkout"
fi

printf '\n== Release version and byte parity ==\n'
BUILD="$(sed -n 's/.*GLB\.BUILD = "\([0-9.]*\)".*/\1/p' "$SCRIPT" | head -n 1)"
HEADER="$(sed -n '2s/^-- v\([0-9.]*\):.*/\1/p' "$SCRIPT")"
[[ -n "$BUILD" && "$BUILD" == "$HEADER" ]] || { echo "FAIL: version header/build mismatch" >&2; exit 1; }
echo "PASS: v$BUILD (full release and SHA-256 parity are asserted by the test suite)"

printf '\nALL REQUIRED CHECKS PASSED\n'
