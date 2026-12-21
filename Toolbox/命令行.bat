@ECHO OFF
mode con cols=71
COLOR 0F
TITLE BFF-Command line

cd /d %~dp0 1>nul 2>nul
if exist bin (cd bin) else (ECHO.Cannot find bin & goto FATAL)
if not exist tmp ECHO.Cannot find tmp & goto FATAL
set path=%cd%;%cd%\tool\Win;%path%
set framework_workspace=%cd%

::ECHO.¼ì²éECHOC...
if not exist %framework_workspace%\tool\Win\ECHOC.exe ECHO.Cannot find ECHOC.exe& goto FATAL
ECHOC | find "Usage" 1>nul 2>nul || ECHO.ECHOC.exe cannot run&& goto FATAL
::ECHO.¼ì²éstrtofile...
if not exist %framework_workspace%\tool\Win\strtofile.exe ECHOC {%c_e%}Cannot find strtofile.exe{%c_i%}{\n}& goto FATAL
if exist %framework_workspace%\tmp\bff-test.txt del %framework_workspace%\tmp\bff-test.txt 1>nul
echo.bff-test|strtofile.exe %framework_workspace%\tmp\bff-test.txt || ECHOC {%c_e%}strtofile.exe cannot run{%c_i%}{\n}&& goto FATAL
for /f %%a in (%framework_workspace%\tmp\bff-test.txt) do (if not "%%a"=="bff-test" ECHOC {%c_e%}strtofile.exe cannot run{%c_i%}{\n}& goto FATAL)
del %framework_workspace%\tmp\bff-test.txt 1>nul


:CMD
CLS
ECHOC {0E}=--------------------------------------------------------------------={0F}{\n}
ECHO.
ECHO.                              BFF-Command line
ECHO.
ECHOC {0E}=--------------------------------------------------------------------={0F}{\n}
ECHO.
ECHOC {0E} Configured ADB and Fastboot environment. Enter a command, Press Enter execute. Some preset commands are listed below.{0F}{\n}
ECHO.
ECHOC {0E} cc{0F}  Check ADB and Fastboot connection  {0E}kil{0F} End all ADB and Fastboot processes{0F}{\n}
ECHOC {0E} pre{0F} Prepare ADB Shell environment  {0E}cfg{0F} Load and display configuration{0F}{\n}
ECHOC {0E} mmc{0F} Open Device Manager         {0E}cls{0F} Clear screen{0F}{\n}
ECHO. 
:CMD-CONTINUE
ECHOC {0E}=--------------------------------------------------------------------={0F}{\n}
ECHOC {0E}[command]{0F} & call strtofile.exe %framework_workspace%\tmp\cmd.bat
for /f %%a in (%framework_workspace%\tmp\cmd.bat) do set cmd=%%a
if "%cmd%"=="" ECHOC {0C}                                                        [No command entered]{0F}{\n}& goto CMD-CONTINUE
if "%cmd%"=="cls" goto CMD
if "%cmd%"=="CLS" goto CMD
if "%cmd%"=="cc" (
    ECHO.Check ADB connection...& adb.exe devices | findstr /v "attached"
    ECHO.Check Fastboot connection...& fastboot.exe devices & goto CMD-CONTINUE)
if "%cmd%"=="mmc" (
    tasklist | find "mmc.exe" 1>nul 2>nul && ECHOC {0A}Device Manager is already running£¡{0F}{\n}&& goto CMD-CONTINUE
    start %windir%\system32\devmgmt.msc & goto CMD-CONTINUE)
if "%cmd%"=="kil" (
    tasklist | find "adb.exe" 1>nul 2>nul && taskkill /f /im adb.exe
    tasklist | find "fastboot.exe" 1>nul 2>nul && taskkill /f /im fastboot.exe
    goto CMD-CONTINUE)
if "%cmd%"=="pre" (
    ECHO.All tools will be pushed to the root directory and granted permissions
    ECHO.bootctl...& call :pushlinuxtool bootctl
    ECHO.busybox...& call :pushlinuxtool busybox
    ECHO.dmsetup...& call :pushlinuxtool dmsetup
    ECHO.blktool...& call :pushlinuxtool blktool
    ECHO.mke2fs...& call :pushlinuxtool mke2fs
    ECHO.mkfs.exfat...& call :pushlinuxtool mkfs.exfat
    ECHO.mkfs.fat...& call :pushlinuxtool mkfs.fat
    ECHO.mkntfs...& call :pushlinuxtool mkntfs
    ECHO.parted...& call :pushlinuxtool parted
	ECHO.sgdisk...& call :pushlinuxtool sgdisk
    goto CMD-CONTINUE)
if "%cmd%"=="cfg" (
    ECHOC {0F}Fixed configuration:{07}{\n}& @ECHO ON & prompt $_& call %framework_workspace%\conf\fixed|findstr "set" & prompt & @ECHO OFF
    ECHOC {0F}User configuration:{07}{\n}& @ECHO ON & prompt $_& call %framework_workspace%\conf\user|findstr "set" & prompt & @ECHO OFF
    goto CMD-CONTINUE)
call %framework_workspace%\tmp\cmd.bat || ECHOC {0C}                                                          [An error appears to have occurred]{0F}{\n}
goto CMD-CONTINUE


:pushlinuxtool
if not exist %framework_workspace%\tool\Android\%1 ECHOC {0C}Cannot find %framework_workspace%\tool\Android\%1{0F}{\n}& goto :eof
adb.exe push %framework_workspace%\tool\Android\%1 ./%1 1>nul || ECHOC {0C}Push %framework_workspace%\tool\Android\%1 to./%1 failed{0F}{\n}&& goto :eof
adb.exe shell chmod +x ./%1 1>nul || ECHOC {0C}Grant permissions to./%1 failed{0F}{\n}&& goto :eof
goto :eof


:NODEV
ECHOC {0C}                                                    [Device not(correct)connection]{0F}{\n}
goto CMD-CONTINUE






:FATAL
ECHO. & if exist tool\Win\ECHOC.exe (tool\Win\ECHOC {%c_e%}Sorry, the script encountered an error, cannot continue. Please check the log. {%c_h%}Press any key to exit...{%c_i%}{\n}& pause>nul & EXIT) else (ECHO.Sorry, the script encountered an error, cannot continue. Press any key to exit...& pause>nul & EXIT)
