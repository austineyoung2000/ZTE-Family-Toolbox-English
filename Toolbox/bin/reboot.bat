::修改: n

::call reboot system     [system recovery fastboot fastbootd qcedl qcdiag   sprdboot poweroff] [chk rechk](可选)  如果rechk则填秒数(可选)
::            recovery   [system recovery fastboot fastbootd qcedl sideload sprdboot poweroff] [chk rechk](可选)  如果rechk则填秒数(可选)
::            fastboot   [system recovery fastboot fastbootd qcedl poweroff]                   [chk rechk](可选)  如果rechk则填秒数(可选)
::            fastbootd  [system fastboot fastbootd]                                           [chk rechk](可选)  如果rechk则填秒数(可选)
::            qcedl      [system recovery fastbootd qcedl]                                     [chk rechk](可选)  如果rechk则填秒数(可选)



@ECHO OFF

set args1=%1& set args2=%2& set args3=%3& set args4=%4& set args5=%5& set args6=%6& set args7=%7& set args8=%8& set args9=%9
SETLOCAL
set logger=reboot.bat
set frommode=%args1%& set tomode=%args2%& set chkdev=%args3%& set rechkwait=%args4%
call log %logger% I Received-variables:frommode:%frommode%.tomode:%tomode%.chkdev:%chkdev%.rechkwait:%rechkwait%
find /I ":%frommode%-%tomode%" "%framework_workspace%\reboot.bat" 1>nul 2>nul || goto UNSUPPORT
call log %logger% I Will-from-%frommode%-Reboot-into-%tomode%
goto %frommode%-%tomode%

:SYSTEM-SYSTEM
goto COMMON-ADB-SYSTEM

:SYSTEM-RECOVERY
goto COMMON-ADB-RECOVERY

:SYSTEM-FASTBOOT
goto COMMON-ADB-FASTBOOT

:SYSTEM-FASTBOOTD
goto COMMON-ADB-FASTBOOTD

:SYSTEM-QCEDL
goto COMMON-ADB-QCEDL

:SYSTEM-QCDIAG
ECHOC {%c_we%}Requesting Root permissions. Pay attention to the device prompts. or in Root manually grant permission in the permission manager Shell...{%c_i%}{\n}& call log %logger% I Check-Root-permissions
echo.su>%tmpdir%\cmd.txt & echo.whoami>>%tmpdir%\cmd.txt
adb.exe shell < %tmpdir%\cmd.txt 1>%tmpdir%\output.txt 2>&1 || ECHOC {%c_e%}Failed to check user. {%c_h%}Press any key to retry...{%c_i%}{\n}&& type %tmpdir%\output.txt>>%logfile% && call log %logger% E User-check-failed&& pause>nul && ECHO.Retrying... && goto SYSTEM-QCDIAG
type %tmpdir%\output.txt>>%logfile%
for /f %%a in (%tmpdir%\output.txt) do (if not "%%a"=="root" ECHOC {%c_e%}Check Root permission failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Check-Root-permission-failed& pause>nul & ECHO.Retrying... & goto SYSTEM-QCDIAG)
call log %logger% I Enable-Qualcomm-modem-diagnostic-port
echo.su>%tmpdir%\cmd.txt & echo.setprop sys.usb.config diag,adb>>%tmpdir%\cmd.txt
adb.exe shell < %tmpdir%\cmd.txt 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:SYSTEM-SPRDBOOT
goto COMMON-ADB-SPRDBOOT

:SYSTEM-POWEROFF
goto COMMON-ADB-POWEROFF

:RECOVERY-SYSTEM
goto COMMON-ADB-SYSTEM

:RECOVERY-RECOVERY
goto COMMON-ADB-RECOVERY

:RECOVERY-FASTBOOT
goto COMMON-ADB-FASTBOOT

:RECOVERY-FASTBOOTD
goto COMMON-ADB-FASTBOOTD

:RECOVERY-QCEDL
goto COMMON-ADB-QCEDL

:RECOVERY-SIDELOAD
adb.exe shell twrp sideload 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:RECOVERY-SPRDBOOT
goto COMMON-ADB-SPRDBOOT

:RECOVERY-POWEROFF
goto COMMON-ADB-POWEROFF

:FASTBOOT-SYSTEM
goto COMMON-FASTBOOT-SYSTEM

:FASTBOOT-RECOVERY
::不同机型可以采用不同的方案,此处默认使用CMD法
goto FASTBOOT-RECOVERY-CMD
:FASTBOOT-RECOVERY-CMD
fastboot.exe oem reboot-recovery 1>>%logfile% 2>&1 && goto FINISH
goto FAILED
:FASTBOOT-RECOVERY-MISC
call write fastboot misc tool\Android\misc_torecovery.img
fastboot.exe reboot 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:FASTBOOT-FASTBOOT
goto COMMON-FASTBOOT-FASTBOOT

:FASTBOOT-FASTBOOTD
goto COMMON-FASTBOOT-FASTBOOTD

:FASTBOOT-QCEDL
::不同机型可以采用不同的方案,此处默认使用CMD法
goto FASTBOOT-QCEDL-CMD
:FASTBOOT-QCEDL-CMD
fastboot.exe oem edl 1>>%logfile% 2>&1 && goto FINISH
fastboot.exe oem enter-dload 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:FASTBOOT-POWEROFF
fastboot.exe oem poweroff 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:FASTBOOTD-SYSTEM
goto COMMON-FASTBOOT-SYSTEM

:FASTBOOTD-FASTBOOT
goto COMMON-FASTBOOT-FASTBOOT

:FASTBOOTD-FASTBOOTD
goto COMMON-FASTBOOT-FASTBOOTD

:QCEDL-SYSTEM
call chkdev qcedl 1>nul
echo.^<?xml version="1.0" ?^>^<data^>^<power DelayInSeconds="0" value="reset" /^>^</data^>>%tmpdir%\tmp.xml
fh_loader.exe --port=\\.\COM%chkdev__port% --memoryname=ufs    --sendxml=%tmpdir%\tmp.xml --mainoutputdir=%tmpdir% --skip_configure --noprompt 1>>%logfile% 2>&1 && goto FINISH
fh_loader.exe --port=\\.\COM%chkdev__port% --memoryname=emmc   --sendxml=%tmpdir%\tmp.xml --mainoutputdir=%tmpdir% --skip_configure --noprompt 1>>%logfile% 2>&1 && goto FINISH
fh_loader.exe --port=\\.\COM%chkdev__port% --memoryname=spinor --sendxml=%tmpdir%\tmp.xml --mainoutputdir=%tmpdir% --skip_configure --noprompt 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:QCEDL-RECOVERY
call chkdev qcedl 1>nul
call write qcedl misc tool\Android\misc_torecovery.img %chkdev__port%
call reboot qcedl system
goto FINISH

:QCEDL-FASTBOOTD
call chkdev qcedl 1>nul
call write qcedl misc tool\Android\misc_tofastbootd.img %chkdev__port%
call reboot qcedl system
goto FINISH

:QCEDL-QCEDL
call chkdev qcedl 1>nul
echo.^<?xml version="1.0" ?^>^<data^>^<power value="reset_to_edl" /^>^</data^>>%tmpdir%\tmp.xml
fh_loader.exe --port=\\.\COM%chkdev__port% --memoryname=ufs    --sendxml=%tmpdir%\tmp.xml --mainoutputdir=%tmpdir% --skip_configure --noprompt 1>>%logfile% 2>&1 && goto FINISH
fh_loader.exe --port=\\.\COM%chkdev__port% --memoryname=emmc   --sendxml=%tmpdir%\tmp.xml --mainoutputdir=%tmpdir% --skip_configure --noprompt 1>>%logfile% 2>&1 && goto FINISH
fh_loader.exe --port=\\.\COM%chkdev__port% --memoryname=spinor --sendxml=%tmpdir%\tmp.xml --mainoutputdir=%tmpdir% --skip_configure --noprompt 1>>%logfile% 2>&1 && goto FINISH
goto FAILED






:COMMON-ADB-SYSTEM
adb.exe reboot 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:COMMON-ADB-RECOVERY
adb.exe reboot recovery 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:COMMON-ADB-FASTBOOT
adb.exe reboot bootloader 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:COMMON-ADB-FASTBOOTD
adb.exe reboot fastboot 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:COMMON-ADB-QCEDL
adb.exe reboot edl 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:COMMON-ADB-SPRDBOOT
adb.exe reboot reboot autodloader 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:COMMON-ADB-POWEROFF
adb.exe reboot -p 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:COMMON-FASTBOOT-SYSTEM
fastboot.exe reboot 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:COMMON-FASTBOOT-FASTBOOT
fastboot.exe reboot bootloader 1>>%logfile% 2>&1 && goto FINISH
goto FAILED

:COMMON-FASTBOOT-FASTBOOTD
fastboot.exe reboot fastboot 1>>%logfile% 2>&1 && goto FINISH
goto FAILED



:FAILED
ECHOC {%c_e%}Enter %tomode% mode failed{%c_i%}{\n}& call log %logger% E Enter-%tomode%-mode-failed
ECHO.1.Try again   2.I entered,can continue
call input choice [1][2]
if "%choice%"=="1" ECHO.Retrying... & goto %frommode%-%tomode%
if "%choice%"=="2" goto FINISH
:UNSUPPORT
ECHOC {%c_e%}Automatic transition from %frommode% Reboot into %tomode%. {%c_h%}Enter manually %tomode%, Press any key to continue when finished...{%c_i%}{\n}& call log %logger% E Automatic-transition-from-%frommode%-Reboot-into-%tomode%.Prompt-manual-reboot& pause>nul & ECHO.continue...
goto FINISH
:FINISH
call log %logger% I Reboot-complete.Check-connection-if-requested
ENDLOCAL & set args1=%chkdev%& set args2=%tomode%& set args3=%rechkwait%
if not "%args2%"=="poweroff" (
    if "%args1%"=="chk" call chkdev %args2%
    if "%args1%"=="rechk" call chkdev %args2% rechk %args3%)
goto :eof






:FATAL
ECHO. & if exist tool\Win\ECHOC.exe (tool\Win\ECHOC {%c_e%}Sorry, the script encountered an error, cannot continue. Please check the log. {%c_h%}Press any key to exit...{%c_i%}{\n}& pause>nul & EXIT) else (ECHO.Sorry, the script encountered an error, cannot continue. Press any key to exit...& pause>nul & EXIT)
