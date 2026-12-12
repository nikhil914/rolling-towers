#!/usr/bin/env bash
# Runs the GUT suite and a 600-frame headless boot for each app.
# Usage: apps/tools/test.sh [slug ...]   (all apps when none given)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
apps=("$@")
[ ${#apps[@]} -eq 0 ] && apps=(hue_loop slip_out pantry_merge lucky_rolls bannerfall)
for app in "${apps[@]}"; do
  echo "== $app"
  mkdir -p "$app/addons"
  ln -sfn ../../../addons/gut "$app/addons/gut"
  "$GODOT" --headless --path "$app" --import > /dev/null 2>&1 || true
  "$GODOT" --headless --path "$app" -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit -gexit -glog=1
  boot=$("$GODOT" --headless --path "$app" --quit-after 600 2>&1)
  if grep -E "ERROR|WARNING|SCRIPT ERROR" <<< "$boot"; then
    echo "boot check failed for $app" >&2
    exit 1
  fi
  echo "boot ok"
done
