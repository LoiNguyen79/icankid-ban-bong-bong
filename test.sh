#!/bin/sh
# Chạy kiểm tra: ./test.sh [core learning progress packs gameplay]
GODOT="${GODOT:-E:/CHatgpt/cờ cá ngựa/tools/Godot_v4.7.2-stable_win64_console.exe}"
cd "$(dirname "$0")" || exit 1
"$GODOT" --headless --path game --import >/dev/null 2>&1
"$GODOT" --headless --path game res://tests/runner.tscn -- "$@"
