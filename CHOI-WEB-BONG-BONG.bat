@echo off
cd /d "%~dp0build\web-bong-bong"
start "" http://127.0.0.1:8065/
python -m http.server 8065 --bind 127.0.0.1
