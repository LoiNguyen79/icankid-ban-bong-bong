#!/bin/sh
GODOT="${GODOT:-E:/CHatgpt/cờ cá ngựa/tools/Godot_v4.7.2-stable_win64_console.exe}"
cd "$(dirname "$0")" || exit 1
mkdir -p build/web-bong-bong
"$GODOT" --headless --path game-bong-bong --import >/dev/null 2>&1
"$GODOT" --headless --path game-bong-bong --export-release Web ../build/web-bong-bong/game.html \
  && cp web-bong-bong/index.html build/web-bong-bong/index.html \
  && cp web-bong-bong/ngan-hang-tu.json build/web-bong-bong/ngan-hang-tu.json \
  && ls -la build/web-bong-bong
