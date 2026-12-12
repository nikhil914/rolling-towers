#!/usr/bin/env bash
# Usage: apps/tools/shot.sh <slug> <out.png> <level> [x,y|waitN ...]
set -euo pipefail
cd "$(dirname "$0")/.."
app=$1; shift
cp tools/shot.gd "$app/_shot.gd"
printf '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://_shot.gd" id="1"]\n\n[node name="Shot" type="Node"]\nscript = ExtResource("1")\n' > "$app/_shot.tscn"
out=$(realpath -m "$1"); shift
timeout 120 xvfb-run -a -s "-screen 0 1080x1920x24" godot --path "$app" --rendering-driver opengl3 --resolution 540x960 res://_shot.tscn -- "$out" "$@" 2>&1 | grep -E "ERROR|WARN" | grep -v -E "V-Sync|audio drivers|status < 0" || true
rm -f "$app"/_shot.*
