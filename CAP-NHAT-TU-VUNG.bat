@echo off
chcp 65001 >nul
set ROOT=%~dp0
"%ROOT%tools\packs\.venv\Scripts\python.exe" "%ROOT%tools\packs-bong-bong\excel_to_packs.py" "%ROOT%tools\packs-bong-bong\mau-tu-vung-bong-bong.xlsx" "%ROOT%web-bong-bong\ngan-hang-tu.json"
if %errorlevel% neq 0 (
  echo Co loi khi doc file Excel! Vui long kiem tra lai cac dong bao loi o tren.
  pause
  exit /b 1
)
if exist "%ROOT%build\web-bong-bong" (
  copy /Y "%ROOT%web-bong-bong\ngan-hang-tu.json" "%ROOT%build\web-bong-bong\ngan-hang-tu.json" >nul
)
echo Da cap nhat xong file ngan-hang-tu.json! Hay F5 trinh duyet de choi voi bo tu moi.
pause
