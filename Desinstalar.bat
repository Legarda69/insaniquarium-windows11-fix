@echo off
title Insaniquarium - Desinstalar / Uninstall
if not exist "%~dp0insaniquarium-fix.ps1" (
  echo Primero extrae el ZIP completo: clic derecho sobre el ZIP, "Extraer todo".
  echo Extract the whole ZIP first: right-click the ZIP, "Extract All".
  pause
  exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0insaniquarium-fix.ps1" -Desinstalar
echo.
pause
