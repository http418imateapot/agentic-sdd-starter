@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0validate-sdd.ps1" %*
exit /b %ERRORLEVEL%
