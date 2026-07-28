@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0init-sdd.ps1" %*
exit /b %ERRORLEVEL%
