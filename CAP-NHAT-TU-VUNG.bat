@echo off
setlocal
chcp 65001 >nul
set "ROOT=%~dp0"
if not defined PYTHON for %%P in ("%ROOT%tools\packs\.venv\Scripts\python.exe" py python python3) do (
  if not defined PYTHON (
    "%%~P" -c "import openpyxl, PIL" >nul 2>&1 && set "PYTHON=%%~P"
  )
)
if not defined PYTHON (
  echo Can Python 3 voi openpyxl va pillow. Cai bang: py -m pip install openpyxl pillow
  echo Co the dat bien PYTHON thanh duong dan den python.exe.
  exit /b 1
)
"%PYTHON%" "%ROOT%tools\packs-bong-bong\bo_tu.py" doc
if errorlevel 1 (
  echo Sua cac dong bao o tren trong bo-tu-bong-bong\bo-tu-ban-bong-bong.xlsx, luu, dong Excel roi chay lai.
  pause
  exit /b 1
)
if exist "%ROOT%build\web-bong-bong" (
  copy /Y "%ROOT%web-bong-bong\ngan-hang-tu.json" "%ROOT%build\web-bong-bong\ngan-hang-tu.json" >nul || exit /b 1
  if exist "%ROOT%web-bong-bong\images" xcopy /E /I /Y /Q "%ROOT%web-bong-bong\images" "%ROOT%build\web-bong-bong\images" >nul
)
echo Xong! Chay CHOI-WEB-BONG-BONG.bat hoac F5 trinh duyet de choi thu.
pause
