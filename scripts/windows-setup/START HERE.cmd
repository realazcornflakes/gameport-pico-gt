@echo off
setlocal
if not exist "%~dp0files\setup.ps1" (
  echo Right-click the downloaded ZIP, choose Extract All, and open START HERE in the extracted folder.
  pause
  exit /b 1
)
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0files\setup.ps1"
set "result=%errorlevel%"
pause
exit /b %result%
