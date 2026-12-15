#!/usr/bin/env bash
# Exports an unsigned APK for one app to apps/<slug>/build/<slug>-unsigned.apk.
# Needs Godot 4.6.3 with Android export templates. ANDROID_HOME must point at an SDK
# with build-tools (only apksigner and zipalign are used, for signing afterwards).
# A debug export needs a debug keystore, set with GODOT_ANDROID_KEYSTORE_DEBUG_PATH,
# _USER and _PASSWORD or in the editor settings.
# Usage: apps/tools/build_apk.sh <slug> [release|debug]
set -euo pipefail
cd "$(dirname "$0")/../$1"
GODOT=${GODOT:-godot}
MODE=${2:-release}
mkdir -p build
"$GODOT" --headless --path . --import > /dev/null 2>&1 || true
"$GODOT" --headless --path . --export-$MODE Android "build/$1-unsigned.apk"
test -s "build/$1-unsigned.apk"
