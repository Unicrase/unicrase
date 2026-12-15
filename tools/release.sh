#!/usr/bin/env bash
# Build, validate and publish the current branch's release payload.
set -euo pipefail
cd "$(dirname "$0")/.."
VER="${1:?usage: tools/release.sh VERSION NOTE}"
NOTE="${2:?usage: tools/release.sh VERSION NOTE}"
BRANCH="$(git branch --show-current)"
[[ -n "$BRANCH" && "$BRANCH" != "HEAD" ]] || { echo "Cannot publish from detached HEAD" >&2; exit 2; }
[[ "$VER" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Invalid version" >&2; exit 2; }

python3 tools/update_release.py "$VER" "$NOTE" "$BRANCH"
./tools/check_all.sh
git add -A
git commit -m "$VER: $NOTE"
git push origin "$BRANCH"
SHA="$(git rev-parse HEAD)"
RAW="https://raw.githubusercontent.com/Unicrase/unicrase/$SHA/loadstring.lua"
printf '\nPublished commit: %s\nPayload: %s\nLoadstring: loadstring(game:HttpGet("%s"))()\n' "$SHA" "$RAW" "$RAW"
