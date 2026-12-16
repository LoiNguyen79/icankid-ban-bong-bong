@echo off
cd /d "%~dp0build\web"
start "" http://localhost:8060/
python -m http.server 8060 --bind 127.0.0.1
