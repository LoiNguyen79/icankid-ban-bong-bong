#!/bin/sh
GODOT="${GODOT:-E:/CHatgpt/cờ cá ngựa/tools/Godot_v4.7.2-stable_win64_console.exe}"
cd "$(dirname "$0")" || exit 1
"$GODOT" --headless --path game-bong-bong --import >/dev/null 2>&1
"$GODOT" --headless --path game-bong-bong res://tests/runner.tscn
