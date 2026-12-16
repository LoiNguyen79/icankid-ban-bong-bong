#!/bin/sh
# Xuất bản web vào build/web. Chơi thử: bấm đúp CHOI-WEB.bat.
GODOT="${GODOT:-E:/CHatgpt/cờ cá ngựa/tools/Godot_v4.7.2-stable_win64_console.exe}"
cd "$(dirname "$0")" || exit 1
mkdir -p build/web
"$GODOT" --headless --path game --export-release Web ../build/web/game.html && cp web/index.html build/web/index.html && ls -la build/web
