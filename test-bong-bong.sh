#!/bin/sh
set -eu
local_godot="E:/CHatgpt/cờ cá ngựa/tools/Godot_v4.7.2-stable_win64_console.exe"
if [ -z "${GODOT:-}" ] && [ -f "$local_godot" ]; then
  GODOT="$local_godot"
fi
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")" || exit 1
"$GODOT" --headless --path game-bong-bong --import
"$GODOT" --headless --path game-bong-bong res://tests/runner.tscn
