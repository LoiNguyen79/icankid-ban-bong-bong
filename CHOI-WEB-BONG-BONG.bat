@echo off
setlocal
set "WEB_DIR=%~dp0web-bong-bong"
if exist "%~dp0build\web-bong-bong\index.html" if exist "%~dp0build\web-bong-bong\game.pck" if exist "%~dp0build\web-bong-bong\game.wasm" set "WEB_DIR=%~dp0build\web-bong-bong"
cd /d "%WEB_DIR%" || exit /b 1
if not defined PYTHON for %%P in ("%~dp0tools\packs\.venv\Scripts\python.exe" py python python3) do (
  if not defined PYTHON (
    "%%~P" -c "import http.server" >nul 2>&1 && set "PYTHON=%%~P"
  )
)
if not defined PYTHON (
  echo Hay cai Python 3 hoac dat bien PYTHON thanh duong dan den python.exe.
  exit /b 1
)
start "" http://127.0.0.1:8065/
"%PYTHON%" -m http.server 8065 --bind 127.0.0.1
