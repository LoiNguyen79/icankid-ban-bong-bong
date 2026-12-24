@echo off
setlocal
chcp 65001 >nul
set "ROOT=%~dp0"
if not defined PYTHON for %%P in ("%ROOT%tools\packs\.venv\Scripts\python.exe" py python python3) do (
  if not defined PYTHON (
    "%%~P" -c "import openpyxl" >nul 2>&1 && set "PYTHON=%%~P"
  )
)
if not defined PYTHON (
  echo Can Python 3 voi openpyxl. Cai bang: py -m pip install openpyxl
  echo Co the dat bien PYTHON thanh duong dan den python.exe.
  exit /b 1
)
"%PYTHON%" "%ROOT%tools\packs-bong-bong\excel_to_packs.py" "%ROOT%tools\packs-bong-bong\mau-tu-vung-bong-bong.xlsx" "%ROOT%web-bong-bong\ngan-hang-tu.json"
if errorlevel 1 (
  echo Co loi khi doc file Excel! Vui long kiem tra lai cac dong bao loi o tren.
  pause
  exit /b 1
)
if exist "%ROOT%build\web-bong-bong" (
  copy /Y "%ROOT%web-bong-bong\ngan-hang-tu.json" "%ROOT%build\web-bong-bong\ngan-hang-tu.json" >nul || exit /b 1
)
echo Da cap nhat xong file ngan-hang-tu.json! Hay F5 trinh duyet de choi voi bo tu moi.
pause
