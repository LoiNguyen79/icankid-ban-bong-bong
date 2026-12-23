@echo off
setlocal
chcp 65001 >nul
if not defined GODOT (
  where.exe godot.exe >nul 2>&1 && set "GODOT=godot.exe"
)
if not defined GODOT if exist "E:\CHatgpt\cờ cá ngựa\tools\Godot_v4.7.2-stable_win64.exe" set "GODOT=E:\CHatgpt\cờ cá ngựa\tools\Godot_v4.7.2-stable_win64.exe"
if not defined GODOT (
  echo Hay dat bien GODOT thanh duong dan den Godot 4.7.2 hoac them godot.exe vao PATH.
  exit /b 1
)
start "" "%GODOT%" --path "%~dp0game-bong-bong"
