@echo off

:start

cls
title Config-AutoRun



echo [1] IpAddress(Ipconfig) and computername
echo ---
echo [2] Shutdown of Restart
echo ---
echo [3] Run file Installer
echo ---
echo [4] Run file Uninstaller console or padvish
echo ---
echo [5] Connection to share(6-70 and 6-7 and 104-14 and other)
echo ---
echo [6] (Add or Exit) to Domain
echo ---
echo [7] 
echo ---
echo [8] 
echo ---
echo [9] Exit

choice /c 123456789 /m "please select an option:"


if %ERRORLEVEL%==1 (
ipconfig
echo -------------------
echo ComputerName: %COMPUTERNAME%
pause
goto:start
)


if %ERRORLEVEL%==2 (
 set /p _Option="Select Option(restart=r or shutdown=s or Exit=e):" 
 call :Shutdown "!_Option!"
)


if %ERRORLEVEL%==3 call :Installer 
if %ERRORLEVEL%==4 call :Uninstaller

if %ERRORLEVEL%== 5 (
 set /p _Option-Share="Select Option-Share(192.168.6.70=a or 192.168.6.7=b or 192.168.2.100=c or Other=o or Exit=e ):" 

  call :ConnectShare "!_Option-Share!" 
)

if %ERRORLEVEL%==6 (

echo [1/6] Current computer configuration:
echo ------------------------------------------
systeminfo | findstr /B /C:"Host Name" /C:"Domain"
echo.

echo [2/6] Current DNS configuration:
echo ------------------------------------------
netsh int ip show dnsservers
echo.
pause
set /p _Option-Domain="Select Option-Share( set DNS=d or set Domain-name=n or add to Workgroup=w or Exit=e ):"

call :AddToDomain  "!_Option-Domain!" 
)


if %ERRORLEVEL%==9 (goto:eof)




rem -----------------------shutdown------------------------
:Shutdown
setlocal EnableDelayedExpansion
set "DRIVE=%1"
if %DRIVE%==e (
goto:start
)
rem echo %DRIVE%
pause
shutdown /"%DRIVE%" /t 0
endlocal
goto:start

rem --------------------Function installer-------------
:Installer 
setlocal 
rem setlocal
echo "Please place the build in this path >> C:\Users\Administrator\Desktop\"
pause
rem commend pwd in linux and in cmd is cd
cd C:\Users\Administrator\Desktop\
cd
set /P _BuildName=please enter BuildName:

rem ---install BuildName padvish or console----

rem start C:\Users\Administrator\Desktop\"%_BuildName%"

%_BuildName%
pause

rem -------execute PadvishManagementServer----
start "" "C:\Program Files (x86)\AmnPardaz\Server\AmnPardazManagementConsole.exe" 
start "" "C:\Program Files (x86)\Padvish AV\PadvishUI"
start "" "C:\Program Files\Padvish AV\PadvishUI"
goto:start
endlocal




rem --------------------Function Uninstaller-------------

:Uninstaller
set /p _PATH="Enter a number of AmnPardaz\Server or Padvish AV:"
echo C:\Program Files (x86)\%_PATH%\Uninstaller.exe
if exist "C:\Program Files (x86)\%_PATH%\Uninstaller.exe" (
start "C:\Program Files (x86)\%_PATH%\Uninstaller.exe"

rem /S == Silent Mode or hazf kon bedoon namayesh soal restart

echo in dastoor dar PowerShell ke be sorat admin baz shode ast ejra shavad
echo Remove-Item -LiteralPath "C:\Program Files (x86)\%_PATH%" -Recurse -Force

)

if exist "C:\Program Files\%_PATH%\Uninstaller.exe" (
start "C:\Program Files\%_PATH%\Uninstaller.exe"

rem /S == Silent Mode or hazf kon bedoon namayesh soal restart

echo in dastoor dar PowerShell ke be sorat admin baz shode ast ejra shavad
echo Remove-Item -LiteralPath "C:\Program Files\%_PATH%" -Recurse -Force
)

echo A system restart is required to remove the remaining folders
pause
rem shutdown /r /t 10
goto:start


rem --------------------Function Connection to share -------------

:ConnectShare
setlocal EnableDelayedExpansion

set SHARE=%~1



if %SHARE%==a (
net use "\\192.168.6.70\share"  /user:Administrator 123!@#abc
start "" "\\192.168.6.70\share"
)

if %SHARE%==b (

net use "\\192.168.6.7\test team"  /user:dadkhah D@Dkhah1373 
start "" "\\192.168.6.7\test team"

rem net use "\\192.168.6.7\test team"  /user:dadkhah D@Dkhah1373
rem start ""  "\\192.168.6.7\test team"
)

if %SHARE%==c (

net use "\\172.24.104.14\Build"  /user:dadkhah@amnpardaz.ir DAD@963832019
start ""  "\\172.24.104.14\Build"
)

if %SHARE%==o (
 set /p SHARE_PATH_OTHER=" Please Enter only  the fourth octet of the IP address(ex:192.168.105.??):"
echo  Processing...
net use  "\\192.168.105.%SHARE_PATH_OTHER%\c$\Users\administrator\Desktop"  /user:administrator 123!@#abc 
start ""  "\\192.168.105.%SHARE_PATH_OTHER%\c$\Users\administrator\Desktop"
)
if %SHARE%==e (
goto:start
)

echo Connection successful!
pause
goto:start

rem ------------------

:AddToDomain
setlocal EnableExtensions EnableDelayedExpansion

if %Domain%==e (
goto:start
)


set Domain=%~1
ncpa.cpl
set /p ADAPTER="Please Enter adapter:"


if %Domain%==d (
set /p Ip-Dns="Please Enter IP DNS:"


:: =========================
:: Change DNS
:: =========================
echo [3/6] Configuring DNS on adapter: %ADAPTER%
echo ------------------------------------------

powershell -Command "Get-NetAdapter | Where-Object {$_.Status -eq 'Up'} | ForEach-Object {Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('%Ip-Dns%', '8.8.4.4')}"
echo DNS configuration after change:
echo ------------------------------------------
netsh dnsclient show dnsservers name='%ADAPTER%'
echo.

pause
goto :start

)

if %Domain%==n (

set /p Domain-Name="Please Enter Domain Name:"


:: =========================
:: Join Domain
:: =========================
SET DOMAIN=%Domain-Name%
echo [4/6] Joining computer to domain:%Domain-Name%
echo ------------------------------------------
echo Domain account:
echo.
echo You will be prompted for the domain password.
echo.
echo %_Domain-Name%
rem powershell -Command "Add-Computer -DomainName "%_Domain-Name%" -Credential (Get-Credential)"

powershell.exe -NoProfile -Command "$c=Get-Credential; Add-Computer -DomainName '%Domain-Name%' -Credential $c"
pause
echo.
echo [5/6] Domain join completed successfully.
echo ------------------------------------------

:: =========================
:: Show new status
:: =========================
echo [6/6] Current configuration after domain join:
echo ------------------------------------------
systeminfo | findstr /B /C:"Host Name" /C:"Domain"
echo.

wmic computersystem get Name,Domain,PartOfDomain /value 2>nul

echo.
echo ==========================================
echo Result:
echo The computer was joined to domain %DOMAIN%.
echo A restart is required for the change to take effect.
echo ==========================================
echo.
pause
goto:start
)

if %Domain%==w (



echo [2/6] Current DNS configuration:
echo ------------------------------------------
netsh int ip show dnsservers
echo.

:: =========================
:: Change DNS
:: =========================
echo [2/6] Configuring DNS on adapter: %ADAPTER%
echo ------------------------------------------

powershell -Command "Set-DnsClientServerAddress -InterfaceAlias '%ADAPTER%' -ResetServerAddresses"
echo DNS for '%ADAPTER%' set to Automatic!

echo [3/6] Current DNS configuration:
echo ------------------------------------------
netsh int ip show dnsservers
echo.

pause


:: =========================
:: Join workgroup
:: =========================
SET DOMAIN=test.hgh
echo [4/6] Joining computer to domain: %DOMAIN%
echo ------------------------------------------
echo Domain account:
echo.
echo You will be prompted for the domain password.
echo.
echo Changing computer to Workgroup
powershell -Command "Add-Computer -WorkGroupName 'workgroup'"
echo Please restart your computer to apply changes.
pause
goto:start
)
goto:start
