#!/bin/sh
# Xuất bản Android chơi thử (ký bằng khóa debug) vào build/android. Thêm "cai" để cài lên máy đang cắm.
GODOT="${GODOT:-E:/CHatgpt/cờ cá ngựa/tools/Godot_v4.7.2-stable_win64_console.exe}"
ADB="${ADB:-E:/DevTools/android-sdk/platform-tools/adb.exe}"
APK=build/android/thuyen-bay.apk
cd "$(dirname "$0")" || exit 1
mkdir -p build/android
rm -f "$APK"
"$GODOT" --headless --path game --export-debug Android "../$APK"
[ -f "$APK" ] || { echo "Xuất APK thất bại"; exit 1; }
ls -la "$APK"
if [ "$1" = cai ]; then "$ADB" install -r "$APK"; fi
