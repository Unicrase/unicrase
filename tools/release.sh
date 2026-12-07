#!/usr/bin/env bash
# Build, validate and publish the current branch's release payload.
# Usage: ./tools/release.sh 4.9.1 "release summary"
set -euo pipefail
cd "$(dirname "$0")/.."

VER="${1:?usage: tools/release.sh VERSION NOTE}"
NOTE="${2:?usage: tools/release.sh VERSION NOTE}"
BRANCH="$(git branch --show-current)"
if [[ -z "$BRANCH" || "$BRANCH" == "HEAD" ]]; then
  echo "Cannot publish from a detached HEAD" >&2
  exit 2
fi
if ! [[ "$VER" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Version must be numeric semantic form, e.g. 4.9.1" >&2
  exit 2
fi

python3 tools/update_release.py "$VER" "$NOTE" "$BRANCH"
./tools/check_all.sh

git add Enkaisy_Combined_UI_v4_2.lua Enkaisy_v"$VER".lua FPS_Unlocker_Mobile_v2_2.lua \
  build/Enkaisy_Combined_UI_v4_2.lua loadstring.lua loader.lua tools tests .github/workflows/checks.yml requirements-dev.txt
git commit -m "$VER: $NOTE"
git push origin "$BRANCH"
SHA="$(git rev-parse HEAD)"
RAW="https://raw.githubusercontent.com/Unicrase/unicrase/$SHA/loadstring.lua"
printf '\nPublished commit: %s\nPayload: %s\nLoadstring: loadstring(game:HttpGet("%s"))()\n' "$SHA" "$RAW" "$RAW"
