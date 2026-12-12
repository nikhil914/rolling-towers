#!/usr/bin/env bash
# Exports an unsigned release APK for one app to apps/<slug>/build/<slug>-unsigned.apk.
# Needs Godot 4.6.3 with Android export templates. ANDROID_HOME must point at an SDK
# with build-tools (only apksigner and zipalign are used, for signing afterwards).
# Usage: apps/tools/build_apk.sh <slug>
set -euo pipefail
cd "$(dirname "$0")/../$1"
GODOT=${GODOT:-godot}
mkdir -p build
"$GODOT" --headless --path . --import > /dev/null 2>&1 || true
"$GODOT" --headless --path . --export-release Android "build/$1-unsigned.apk"
test -s "build/$1-unsigned.apk"
