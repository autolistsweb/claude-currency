@echo off
setlocal EnableDelayedExpansion
title Spider Swarm - Comprehensive All-in-One Installer
rem ============================================================
rem  Spider Swarm standalone installer bootstrap.
rem  - AUTO-INSTALLS Python if missing.
rem  - AUTO-DOWNLOADS MetaTrader 4 if missing.
rem  - DOWNLOADS the trading system from GitHub.
rem  - CONFIGURES everything for one-click trading.
rem  - AUTOMATICALLY RUNS Brain and GUI after setup.
rem ============================================================

set "ZIP_URL=https://github.com/autolistsweb/Claude-spider-trade/archive/refs/heads/main.zip"
set "MT4_URL=https://download.mql5.com/cdn/web/metaquotes.software.corp/mt4/mt4setup.exe"
set "INSTALL=%LOCALAPPDATA%\SpiderSwarm"
set "PROJ=%INSTALL%\Project"
set "TEMP_ZIP=%TEMP%\spider_swarm.zip"
set "TEMP_DIR=%TEMP%\spider_swarm_extracted"

echo.
echo  [Spider Swarm] All-in-One Installer
echo  ----------------------------------
echo.

rem ---------- 1. Check/Install Python --------------------------------
echo  [1/6] Checking for Python...
where python >nul 2>&1
if errorlevel 1 (
    echo  Python not found. Downloading and installing Python 3...
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
        "Invoke-WebRequest -Uri 'https://www.python.org/ftp/python/3.13.0/python-3.13.0-amd64.exe' -OutFile '%TEMP%\python_install.exe'"
    start /wait "" "%TEMP%\python_install.exe" /quiet InstallAllUsers=1 PrependPath=1
    echo  Python installation complete.
) else (
    echo  Python is already installed.
)

rem ---------- 2. Download project from GitHub -------------------------
echo  [2/6] Downloading trading system from GitHub...
if exist "%INSTALL%" rmdir /s /q "%INSTALL%"
mkdir "%INSTALL%" 2>nul

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "try { Invoke-WebRequest -Uri '%ZIP_URL%' -OutFile '%TEMP_ZIP%' -UseBasicParsing; Write-Host 'Download successful.' } catch { Write-Host 'Download failed: $_'; exit 1 }"

if errorlevel 1 (
    echo  Error: Download failed. Check your internet.
    pause
    exit /b 1
)

echo  [3/6] Extracting files...
if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "Expand-Archive -LiteralPath '%TEMP_ZIP%' -DestinationPath '%TEMP_DIR%' -Force"

for /d %%D in ("%TEMP_DIR%\*") do (
    xcopy /e /q /h /y "%%D\*.*" "%PROJ%\" >nul
)

del /q "%TEMP_ZIP%"
rmdir /s /q "%TEMP_DIR%"

rem ---------- 3. Check/Install MetaTrader 4 --------------------------
echo  [4/6] Checking for MetaTrader 4...
set "MT4="
for /d %%D in ("%APPDATA%\MetaQuotes\Terminal\*") do (
    if exist "%%D\MQL4\Experts" (
        if not defined MT4 set "MT4=%%D"
    )
)

if not defined MT4 (
    echo  MetaTrader 4 not found. Downloading installer...
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
        "Invoke-WebRequest -Uri '%MT4_URL%' -OutFile '%TEMP%\mt4setup.exe'"
    echo  Launching MT4 setup. Please complete the installation.
    start /wait "" "%TEMP%\mt4setup.exe"
    echo  MT4 setup finished. Re-running folder search...
    for /d %%D in ("%APPDATA%\MetaQuotes\Terminal\*") do (
        if exist "%%D\MQL4\Experts" (
            if not defined MT4 set "MT4=%%D"
        )
    )
)

if defined MT4 (
    echo  Found MetaTrader folder: !MT4!
    copy /y "%PROJ%\mt4\*.mq4" "!MT4!\MQL4\Experts\" >nul 2>&1
    copy /y "%PROJ%\mt4\*.ex4" "!MT4!\MQL4\Experts\" >nul 2>&1
    echo  Trading EA successfully installed into MT4.
)

rem ---------- 4. Configure shortcuts ---------------------------------
echo  [5/6] Finalizing shortcuts...
(
echo @echo off
echo title Spider Swarm Launch
echo cd /d "%PROJ%\brain"
echo start "" "dist\SpiderSwarmBrain.exe"
echo start "" "dist\SpiderSwarmGUI.exe"
) > "%INSTALL%\Run_Swarm.bat"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Spider Swarm.lnk');" ^
    "$s.TargetPath='%INSTALL%\Run_Swarm.bat';" ^
    "$s.WorkingDirectory='%PROJ%';" ^
    "$s.Description='Launch Spider Swarm Trading Agents';" ^
    "$s.Save()" 2>nul

echo.
echo  ============================================================
echo   SETUP COMPLETE!
echo  ============================================================
echo   [6/6] Launching Spider Swarm now...
echo.
cd /d "%PROJ%\brain"
start "" "dist\SpiderSwarmBrain.exe"
start "" "dist\SpiderSwarmGUI.exe"

echo  Done. The Swarm is running.
echo  Check your MetaTrader 4 charts and attach the 'SpiderSwarm' EA.
echo.
pause
