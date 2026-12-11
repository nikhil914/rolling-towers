#!/usr/bin/env bash
# Builds the signed Play Store bundle at build/app.aab.
#
# Needs: godot on PATH (4.6.3), Android export templates and the Android build
# template installed (Project > Install Android Build Template), and these set
# in your shell:
#   GODOT_ANDROID_KEYSTORE_RELEASE_PATH
#   GODOT_ANDROID_KEYSTORE_RELEASE_USER
#   GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
#
# The version name comes from application/config/version in project.godot.
# The version code is derived from it: 1.2.3 becomes 10203.
set -euo pipefail

cd "$(dirname "$0")/.."

for var in GODOT_ANDROID_KEYSTORE_RELEASE_PATH GODOT_ANDROID_KEYSTORE_RELEASE_USER GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD; do
  if [ -z "${!var:-}" ]; then
    echo "Set $var before building." >&2
    exit 1
  fi
done

# A release export fails when only some debug keystore variables are set.
for var in GODOT_ANDROID_KEYSTORE_DEBUG_PATH GODOT_ANDROID_KEYSTORE_DEBUG_USER GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD; do
  if [ -n "${!var:-}" ]; then
    echo "Unset $var for release builds." >&2
    exit 1
  fi
done

if grep -q 'package/unique_name="com.example' export_presets.cfg; then
  echo "Set package/unique_name in export_presets.cfg first." >&2
  exit 1
fi

version=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)
IFS=. read -r major minor patch <<< "$version"
code=$((major * 10000 + minor * 100 + patch))
sed -i.bak "s/^version\/code=.*/version\/code=$code/" export_presets.cfg && rm -f export_presets.cfg.bak
echo "Version $version (code $code)"

godot --headless --path . --import
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit -gexit

mkdir -p build
godot --headless --path . --export-release "Android" build/app.aab
echo "Built build/app.aab"
