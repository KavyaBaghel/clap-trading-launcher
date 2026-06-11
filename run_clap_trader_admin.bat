@echo off
cd /d "%~dp0"

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~dp0run_clap_trader.bat' -WorkingDirectory '%~dp0' -Verb RunAs"
