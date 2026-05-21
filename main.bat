@echo off
title Windows Update Repair
color 0A

echo Windows Update Repair
echo github.com/Roddensmich
echo.

net session >nul 2>&1
if not %errorlevel%==0 (
    echo Please run this as administrator.
    pause
    exit
)

echo Stopping update services...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
net stop cryptsvc >nul 2>&1
net stop msiserver >nul 2>&1

echo Clearing Windows Update cache...
if exist "%systemroot%\SoftwareDistribution" (
    ren "%systemroot%\SoftwareDistribution" SoftwareDistribution.old >nul 2>&1
)

if exist "%systemroot%\System32\catroot2" (
    ren "%systemroot%\System32\catroot2" catroot2.old >nul 2>&1
)

echo Cleaning temporary update files...
del /f /s /q "%temp%\*" >nul 2>&1

echo Resetting BITS service...
bitsadmin /reset /allusers >nul 2>&1

echo Repairing update components...
regsvr32 /s wuapi.dll
regsvr32 /s wuaueng.dll
regsvr32 /s wuaueng1.dll
regsvr32 /s wups.dll
regsvr32 /s wups2.dll
regsvr32 /s wuwebv.dll

echo Restarting services...
net start cryptsvc >nul 2>&1
net start bits >nul 2>&1
net start wuauserv >nul 2>&1
net start msiserver >nul 2>&1

echo Running update scan...
usoclient StartScan >nul 2>&1

echo.
echo Windows Update components repaired.
echo Restart recommended.
echo.

choice /m "Restart now"
if errorlevel 2 goto end

shutdown /r /t 5

:end
pause
