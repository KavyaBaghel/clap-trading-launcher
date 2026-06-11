@echo off
cd /d "%~dp0"

py --version >nul 2>&1
if errorlevel 1 (
  echo Python is not installed for Windows yet.
  echo.
  echo Install Python from https://www.python.org/downloads/windows/
  echo During install, enable "Add python.exe to PATH".
  echo Then run this file again.
  echo.
  pause
  exit /b 1
)

py -m pip install -r requirements.txt
pause
