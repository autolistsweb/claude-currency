@echo off
setlocal EnableDelayedExpansion
title Spider Swarm - Standalone Installer
rem ============================================================
rem  Spider Swarm Installer - FIXED VERSION
rem ============================================================

set "INSTALL=%LOCALAPPDATA%\SpiderSwarm"
mkdir "%INSTALL%" 2>nul
echo  Installing to: %INSTALL%

rem ---------- 1. Create Launcher --------------------------------
echo  Creating Launcher: %INSTALL%\Run_Swarm.bat
(
echo @echo off
echo title Spider Swarm Launch
echo cd /d "%INSTALL%\brain"
echo echo Launching Brain and GUI...
echo start "" "%INSTALL%\brain\SpiderSwarmBrain.exe"
echo start "" "%INSTALL%\brain\SpiderSwarmGUI.exe"
echo pause
) > "%INSTALL%\Run_Swarm.bat"

rem ---------- 2. Create Desktop Icon ----------------------------
echo  Creating desktop shortcut...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Spider Swarm.lnk');" ^
    "$s.TargetPath='%INSTALL%\Run_Swarm.bat';" ^
    "$s.WorkingDirectory='%INSTALL%\brain';" ^
    "$s.Description='Launch Spider Swarm Trading Agents';" ^
    "$s.Save()"

echo.
echo  Setup Updated.
echo  Please check your Desktop for the 'Spider Swarm' icon.
echo  If it's still missing, run this script again.
pause
