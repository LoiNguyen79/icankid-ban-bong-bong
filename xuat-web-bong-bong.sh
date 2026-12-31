#!/bin/sh
set -eu
local_godot="E:/CHatgpt/cờ cá ngựa/tools/Godot_v4.7.2-stable_win64_console.exe"
if [ -z "${GODOT:-}" ] && [ -f "$local_godot" ]; then
  GODOT="$local_godot"
fi
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")" || exit 1
mkdir -p build/web-bong-bong
"$GODOT" --headless --path game-bong-bong --import
"$GODOT" --headless --path game-bong-bong --export-release Web ../build/web-bong-bong/game.html \
  && cp web-bong-bong/index.html build/web-bong-bong/index.html \
  && cp web-bong-bong/ngan-hang-tu.json build/web-bong-bong/ngan-hang-tu.json \
  && { [ ! -d web-bong-bong/images ] || cp -r web-bong-bong/images build/web-bong-bong/; } \
  && ls -la build/web-bong-bong
