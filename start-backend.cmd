@echo off
setlocal
cd /d "%~dp0"
where pwsh.exe >nul 2>nul
if errorlevel 1 (
    powershell.exe -NoProfile -NoExit -ExecutionPolicy RemoteSigned -File "%~dp0backend\start-local.ps1"
) else (
    pwsh.exe -NoProfile -NoExit -ExecutionPolicy RemoteSigned -File "%~dp0backend\start-local.ps1"
)
endlocal
