::修改: y

::call framework  startpre     skiptoolchk(可选)
::                adbpre       [文件名 all]
::                theme        主题名
::                conf         配置文件名         变量名        变量值
::                logviewer    end
::                loadcsvconf  csv文件路径        [要加载的项]  [orig full](输出变量名格式)
::                chkdiskspace [盘符 cur]         要比较的大小

::start framework logviewer start                %logfile%


@ECHO OFF
set args1=%1& set args2=%2& set args3=%3& set args4=%4& set args5=%5& set args6=%6& set args7=%7& set args8=%8& set args9=%9
goto %args1%




:CHKDISKSPACE
SETLOCAL
set logger=framework.bat-chkdiskspace
set letter=%args2%& set sizetocompare=%args3%
call log %logger% I Received-variables:letter:%letter%.sizetocompare:%sizetocompare%
if not "%letter%"=="cur" goto CHKDISKSPACE-1
set letter=
for %%a in ("%framework_workspace%") do set letter=%%~da
:CHKDISKSPACE-1
if "%letter%"=="" ECHOC {%c_e%}Drive letter missing or could not be retrieved{%c_i%}{\n}& call log %logger% F Drive-letter-missing-or-could-not-be-retrieved& goto FATAL
call log %logger% I Will-check-disk-%letter%
busybox.exe df -k 1>%tmpdir%\output.txt 2>&1 || type %tmpdir%\output.txt>>%logfile% && ECHOC {%c_e%}Failed to list disks{%c_i%}{\n}&& call log %logger% F Failed-to-list-disks&& goto FATAL
type %tmpdir%\output.txt>>%logfile%
set spaceleft_kb=
for /f "tokens=4 delims= " %%a in ('find "%letter%" "%tmpdir%\output.txt"') do set spaceleft_kb=%%a
if "%spaceleft_kb%"=="" ECHOC {%c_e%}Failed to read available disk space{%c_i%}{\n}& call log %logger% F Failed-to-read-available-disk-space& goto FATAL
call calc m spaceleft nodec %spaceleft_kb% 1024
call calc numcomp %spaceleft% %sizetocompare%
if "%calc__numcomp__result%"=="greater" (set enough=y) else (set enough=n)
call log %logger% I Enough-free-space:%enough%.Free-disk-space:%spaceleft%.Target-size:%sizetocompare%
ENDLOCAL & set framework__chkdiskspace__enough=%enough%& set framework__chkdiskspace__spaceleft=%spaceleft%
goto :eof


:LOADCSVCONF
SETLOCAL
set logger=framework.bat-loadcsvconf
set filepath=%args2%& set item=%args3%& set mode=%args4%
call log %logger% I Received-variables:filepath:%filepath%.item:%item%.mode:%mode%
if not exist %filepath% ECHOC {%c_e%}Cannot find %filepath%{%c_i%}{\n}& call log %logger% F Cannot-find-%filepath%& goto FATAL
if exist %tmpdir%\loadcsvconf.bat del %tmpdir%\loadcsvconf.bat 1>>%logfile% 2>&1
find "%item%" "%filepath%" 1>nul 2>nul || ECHOC {%c_e%}in %filepath% item not found in %item%{%c_i%}{\n}&& call log %logger% F in-%filepath%-item-not-found-in-%item%&& goto FATAL
set num=2
:LOADCSVCONF-1
if %num% GTR 31 ECHOC {%c_e%}Too many configuration entries, Exceeds the command's supported range. Report this issue to the developer{%c_i%}{\n}& call log %logger% F Too-many-configuration-entries:%num%-items.Exceeds-the-command-s-supported-range:31-items& goto FATAL
set name=
for /f "tokens=%num% delims=[]," %%a in ('type %filepath% ^| find "],["') do set name=%%a
if "%name%"=="" goto LOADCSVCONF-2
for /f "tokens=%num% delims=," %%a in ('type %filepath% ^| find "%item%"') do set value=%%a
if "%mode%"=="orig" echo.set %name%=%value%|find "set" 1>>%tmpdir%\loadcsvconf.bat
if not "%mode%"=="orig" echo.set framework__loadcsvconf__%name%=%value%|find "set" 1>>%tmpdir%\loadcsvconf.bat
set /a num+=1& goto LOADCSVCONF-1
:LOADCSVCONF-2
ENDLOCAL
call %tmpdir%\loadcsvconf.bat
goto :eof


:LOGVIEWER
if "%args2%"=="end" taskkill /f /im busybox-bfflogviewer.exe 1>nul 2>nul & goto :eof
@ECHO OFF
COLOR 0F
TITLE BFF-Live log monitoring [This window only monitors the log, not used by the script]
ECHO.
ECHO.Current log file: %logfile%
ECHO.
call tool\Win\resizecmdwindow.exe -l 0 -r 70 -t 0 -b 20 -w 500 -h 800
tool\Win\busybox-bfflogviewer.exe tail -f %args3%
EXIT


:CONF
SETLOCAL
set logger=framework.bat-conf
call log %logger% I Will-write-to-conf\%args2%-Write-%args3%.Value-%args4%
::if not exist conf\%args2% ECHOC {%c_e%}找不到conf\%args2%{%c_i%}{\n}& call log %logger% F 找不到conf\%args2%& goto FATAL
if not exist conf\%args2% echo.>conf\%args2%
find "set %args3%=" "conf\%args2%" 1>nul 2>nul || echo.set %args3%=%args4%|findstr "set" 1>>conf\%args2%&& goto CONF-DONE
type conf\%args2% | find "set " | find /v "set %args3%=" 1>%tmpdir%\output.txt
echo.set %args3%=%args4%|findstr "set" 1>>%tmpdir%\output.txt
move /Y %tmpdir%\output.txt conf\%args2% 1>nul || ECHOC {%c_e%}Move %tmpdir%\output.txt to conf\%args2% failed{%c_i%}{\n}&& call log %logger% F Move-%tmpdir%\output.txt-to-conf\%args2%-failed&& goto FATAL
:CONF-DONE
ENDLOCAL
goto :eof


:THEME
set c_i=0F& set c_w=0E& set c_e=0C& set c_s=0A& set c_h=0D
if "%args2%"=="" set args2=%framework_theme%
if "%args2%"=="default" set c_i=0F& set c_w=0E& set c_e=0C& set c_s=0A& set c_h=0D& set c_a=0E& set c_we=07
if "%args2%"=="douyinhacker" set c_i=0A& set c_w=0E& set c_e=0C& set c_s=0F& set c_h=0D& set c_a=0E& set c_we=07
if "%args2%"=="ubuntu" set c_i=5F& set c_w=5E& set c_e=5C& set c_s=5A& set c_h=59& set c_a=5E& set c_we=5F
if "%args2%"=="classic" set c_i=3F& set c_w=3E& set c_e=3C& set c_s=3A& set c_h=3D& set c_a=3E& set c_we=3F
if "%args2%"=="gold" set c_i=8E& set c_w=E0& set c_e=CF& set c_s=A0& set c_h=6F& set c_a=8E& set c_we=8E
if "%args2%"=="dos" set c_i=1F& set c_w=1E& set c_e=1C& set c_s=A0& set c_h=80& set c_a=1E& set c_we=1F
if "%args2%"=="ChineseNewYear" set c_i=CF& set c_w=6F& set c_e=0F& set c_s=C0& set c_h=7C& set c_a=6F& set c_we=CF
goto :eof


:STARTPRE
if exist tool\logo.txt type tool\logo.txt
ECHO.Preparing to start...
::设置path-补充可能确缺少的系统环境路径...
set path=%path%||ECHO.system environment variable Path The variables contain an incorrect path. Correct the issue and retry&& goto FATAL
set path=%path%;%windir%\Sysnative
::ECHO.检查find, findstr, copy, move, ren, del命令...
echo.test>bff_test1.tmp
find "test" "bff_test1.tmp"         1>nul || ECHO.execute find command failed. There is a problem with the system command-line environment, or required system components are missing&& goto FATAL
findstr "test" "bff_test1.tmp"      1>nul || ECHO.execute findstr command failed. There is a problem with the system command-line environment, or required system components are missing&& goto FATAL
copy /Y bff_test1.tmp bff_test2.tmp 1>nul || ECHO.execute copy command failed. There is a problem with the system command-line environment, or required system components are missing&& goto FATAL
move /Y bff_test1.tmp bff_test2.tmp 1>nul || ECHO.execute move command failed. There is a problem with the system command-line environment, or required system components are missing&& goto FATAL
ren bff_test2.tmp bff_test1.tmp     1>nul || ECHO.execute ren command failed. There is a problem with the system command-line environment, or required system components are missing&& goto FATAL
del /F /Q bff_test1.tmp             1>nul || ECHO.execute del command failed. There is a problem with the system command-line environment, or required system components are missing&& goto FATAL
::ECHO.获取Windows版本号...
for /f "tokens=4 delims=[] " %%a in ('ver ^| find " "') do set winver=%%a
::ECHO.检查和保存工作目录路径...
for /f "tokens=2 delims=() " %%a in ('echo." %cd% "') do (if not "%%a"=="%cd%" ECHO.The toolbox path must not contain spaces or ASCII parentheses& goto FATAL)
set framework_workspace=%cd%
::ECHO.设置path-加入工具箱环境路径...
set path=%framework_workspace%;%framework_workspace%\tool\Win;%path%
::ECHO.检查ECHOC...
ECHOC | find "Usage" 1>nul 2>nul || ECHO.ECHOC.exe cannot run&& goto FATAL
::ECHO.检查gettime...
if not exist tool\Win\gettime.exe ECHOC {%c_e%}Cannot find gettime.exe{%c_i%}{\n}& goto FATAL
gettime.exe | find "." 1>nul 2>nul || ECHOC {%c_e%}gettime.exe cannot run{%c_i%}{\n}&& goto FATAL
::ECHO.准备tmp目录
if not exist tmp md tmp 1>nul || ECHOC {%c_e%}Create tmp folder creation failed{%c_i%}{\n}&& goto FATAL
if not "%framework_multitmpdir%"=="y" set framework_multitmpdir=n& set tmpdir=%framework_workspace%\tmp
if "%framework_multitmpdir%"=="y" (for /f %%a in ('gettime.exe ^| find "."') do set tmpdir=%framework_workspace%\tmp\%%a)
if not exist %tmpdir% md %tmpdir% 1>nul || ECHOC {%c_e%}Create %tmpdir% folder creation failed{%c_i%}{\n}&& goto FATAL
::ECHO.准备日志系统...
if not exist log.bat ECHOC {%c_e%}Cannot find log.bat{%c_i%}{\n}& goto FATAL
if "%framework_log%"=="n" set logfile=nul& set logger=CLOSED
if "%framework_log%"=="n" SETLOCAL & goto STARTPRE-2
if not exist log md log 1>nul || ECHOC {%c_e%}Create log folder creation failed{%c_i%}{\n}&& goto FATAL
for /f %%a in ('gettime.exe ^| find "."') do set logfile=%framework_workspace%\log\%%a.log
set logger=UNKNOWN
SETLOCAL
set logger=framework.bat-startpre
call log %logger% I System-information:%processor_architecture%.%winver%.Working-directory:%framework_workspace%
::ECHO.清理日志...
if "%framework_lognum%"=="" set framework_lognum=6
for /f %%a in ('dir /B log ^| find /C ".log"') do (if %%a LEQ %framework_lognum% goto STARTPRE-2)
for /f "tokens=1 delims=[]" %%a in ('dir /B log ^| find /N ".log"') do set /a var=%%a-%framework_lognum%
:STARTPRE-1
dir /B log | find /N ".log" | find "[%var%]" 1>nul 2>nul || goto STARTPRE-2
for /f "tokens=2 delims=[]" %%a in ('dir /B log ^| find /N ".log" ^| find "[%var%]"') do del log\%%a 1>nul
set /a var+=-1& goto STARTPRE-1
:STARTPRE-2
if "%args2%"=="skiptoolchk" call log %logger% I Skip-checking-tools& goto STARTPRE-DONE
::ECHO.检查calc.bat...
if not exist calc.bat ECHOC {%c_e%}Cannot find calc.bat{%c_i%}{\n}& call log %logger% F Cannot-find-calc.bat& goto FATAL
::ECHO.检查chkdev.bat...
if not exist chkdev.bat ECHOC {%c_e%}Cannot find chkdev.bat{%c_i%}{\n}& call log %logger% F Cannot-find-chkdev.bat& goto FATAL
::ECHO.检查clean.bat...
if not exist clean.bat ECHOC {%c_e%}Cannot find clean.bat{%c_i%}{\n}& call log %logger% F Cannot-find-clean.bat& goto FATAL
::ECHO.检查dl.bat...
if not exist dl.bat ECHOC {%c_e%}Cannot find dl.bat{%c_i%}{\n}& call log %logger% F Cannot-find-dl.bat& goto FATAL
::ECHO.检查imgkit.bat...
if not exist imgkit.bat ECHOC {%c_e%}Cannot find imgkit.bat{%c_i%}{\n}& call log %logger% F Cannot-find-imgkit.bat& goto FATAL
::ECHO.检查info.bat...
if not exist info.bat ECHOC {%c_e%}Cannot find info.bat{%c_i%}{\n}& call log %logger% F Cannot-find-info.bat& goto FATAL
::ECHO.检查input.bat...
if not exist input.bat ECHOC {%c_e%}Cannot find input.bat{%c_i%}{\n}& call log %logger% F Cannot-find-input.bat& goto FATAL
::ECHO.检查open.bat...
if not exist open.bat ECHOC {%c_e%}Cannot find open.bat{%c_i%}{\n}& call log %logger% F Cannot-find-open.bat& goto FATAL
::ECHO.检查partable.bat...
if not exist partable.bat ECHOC {%c_e%}Cannot find partable.bat{%c_i%}{\n}& call log %logger% F Cannot-find-partable.bat& goto FATAL
::ECHO.检查random.bat...
if not exist random.bat ECHOC {%c_e%}Cannot find random.bat{%c_i%}{\n}& call log %logger% F Cannot-find-random.bat& goto FATAL
::ECHO.检查read.bat...
if not exist read.bat ECHOC {%c_e%}Cannot find read.bat{%c_i%}{\n}& call log %logger% F Cannot-find-read.bat& goto FATAL
::ECHO.检查reboot.bat...
if not exist reboot.bat ECHOC {%c_e%}Cannot find reboot.bat{%c_i%}{\n}& call log %logger% F Cannot-find-reboot.bat& goto FATAL
::ECHO.检查scrcpy.bat...
if not exist scrcpy.bat ECHOC {%c_e%}Cannot find scrcpy.bat{%c_i%}{\n}& call log %logger% F Cannot-find-scrcpy.bat& goto FATAL
::ECHO.检查sel.bat...
if not exist sel.bat ECHOC {%c_e%}Cannot find sel.bat{%c_i%}{\n}& call log %logger% F Cannot-find-sel.bat& goto FATAL
::ECHO.检查slot.bat...
if not exist slot.bat ECHOC {%c_e%}Cannot find slot.bat{%c_i%}{\n}& call log %logger% F Cannot-find-slot.bat& goto FATAL
::ECHO.检查write.bat...
if not exist write.bat ECHOC {%c_e%}Cannot find write.bat{%c_i%}{\n}& call log %logger% F Cannot-find-write.bat& goto FATAL
::ECHO.检查Notepad3...
::if not exist tool\Win\Notepad3\Notepad3.exe ECHOC {%c_e%}找不到Notepad3.exe{%c_i%}{\n}& call log %logger% F 找不到Notepad3.exe& goto FATAL
::ECHO.检查scrcpy...
::if not exist tool\Win\scrcpy\scrcpy.exe ECHOC {%c_e%}找不到scrcpy.exe{%c_i%}{\n}& call log %logger% F 找不到scrcpy.exe& goto FATAL
::tool\Win\scrcpy\scrcpy.exe -h | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}scrcpy.exe无法运行{%c_i%}{\n}&& call log %logger% F scrcpy.exe无法运行&& goto FATAL
::ECHO.检查Vieas...
::if not exist tool\Win\Vieas\Vieas.exe ECHOC {%c_e%}找不到Vieas.exe{%c_i%}{\n}& call log %logger% F 找不到Vieas.exe& goto FATAL
::ECHO.检查7z...
::if not exist tool\Win\7z.dll ECHOC {%c_e%}找不到7z.dll{%c_i%}{\n}& call log %logger% F 找不到7z.dll& goto FATAL
::if not exist tool\Win\7z.exe ECHOC {%c_e%}找不到7z.exe{%c_i%}{\n}& call log %logger% F 找不到7z.exe& goto FATAL
::7z.exe | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}7z.exe无法运行{%c_i%}{\n}&& call log %logger% F 7z.exe无法运行&& goto FATAL
::ECHO.检查adb...
if not exist tool\Win\adb.exe ECHOC {%c_e%}Cannot find adb.exe{%c_i%}{\n}& call log %logger% F Cannot-find-adb.exe& goto FATAL
if not exist tool\Win\AdbWinApi.dll ECHOC {%c_e%}Cannot find AdbWinApi.dll{%c_i%}{\n}& call log %logger% F Cannot-find-AdbWinApi.dll& goto FATAL
if not exist tool\Win\AdbWinUsbApi.dll ECHOC {%c_e%}Cannot find AdbWinUsbApi.dll{%c_i%}{\n}& call log %logger% F Cannot-find-AdbWinUsbApi.dll& goto FATAL
adb.exe start-server>nul
adb.exe devices | find "List of devices attached" 1>nul 2>nul || ECHOC {%c_e%}adb.exe cannot run{%c_i%}{\n}&& call log %logger% F adb.exe-cannot-run&& goto FATAL
::ECHO.检查aria2c...
::if not exist tool\Win\aria2c.exe ECHOC {%c_e%}找不到aria2c.exe{%c_i%}{\n}& call log %logger% F 找不到aria2c.exe& goto FATAL
::aria2c.exe -h | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}aria2c.exe无法运行{%c_i%}{\n}&& call log %logger% F aria2c.exe无法运行&& goto FATAL
::ECHO.检查busybox...
if not exist tool\Win\busybox.exe ECHOC {%c_e%}Cannot find busybox.exe{%c_i%}{\n}& call log %logger% F Cannot-find-busybox.exe& goto FATAL
busybox.exe | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}busybox.exe cannot run{%c_i%}{\n}&& call log %logger% F busybox.exe-cannot-run&& goto FATAL
::ECHO.检查busybox-bfflogviewer...
::if not exist tool\Win\busybox-bfflogviewer.exe ECHOC {%c_e%}找不到busybox-bfflogviewer.exe{%c_i%}{\n}& call log %logger% F 找不到busybox-bfflogviewer.exe& goto FATAL
::busybox-bfflogviewer.exe | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}busybox-bfflogviewer.exe无法运行{%c_i%}{\n}&& call log %logger% F busybox-bfflogviewer.exe无法运行&& goto FATAL
::ECHO.检查calc...
if not exist tool\Win\calc.exe ECHOC {%c_e%}Cannot find calc.exe{%c_i%}{\n}& call log %logger% F Cannot-find-calc.exe& goto FATAL
for /f %%a in ('calc.exe 2199023255552 m 999 6') do (if not "%%a"=="2196824232296448.000000" ECHOC {%c_e%}calc.exe cannot run{%c_i%}{\n}& call log %logger% F calc.exe-cannot-run& goto FATAL)
::ECHO.检查curl...
::if not exist tool\Win\curl.exe ECHOC {%c_e%}找不到curl.exe{%c_i%}{\n}& call log %logger% F 找不到curl.exe& goto FATAL
::curl.exe --help | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}curl.exe无法运行{%c_i%}{\n}&& call log %logger% F curl.exe无法运行&& goto FATAL
::ECHO.检查devcon...
if not exist tool\Win\devcon.exe ECHOC {%c_e%}Cannot find devcon.exe{%c_i%}{\n}& call log %logger% F Cannot-find-devcon.exe& goto FATAL
devcon.exe help | find "Device" 1>nul 2>nul || ECHOC {%c_e%}devcon.exe cannot run{%c_i%}{\n}&& call log %logger% F devcon.exe-cannot-run&& goto FATAL
::ECHO.检查fastboot...
if not exist tool\Win\fastboot.exe ECHOC {%c_e%}Cannot find fastboot.exe{%c_i%}{\n}& call log %logger% F Cannot-find-fastboot.exe& goto FATAL
fastboot.exe -h 2>&1 | find "usage" 1>nul 2>nul || ECHOC {%c_e%}fastboot.exe cannot run{%c_i%}{\n}&& call log %logger% F fastboot.exe-cannot-run&& goto FATAL
::ECHO.检查fh_loader...
if not exist tool\Win\fh_loader.exe ECHOC {%c_e%}Cannot find fh_loader.exe{%c_i%}{\n}& call log %logger% F Cannot-find-fh_loader.exe& goto FATAL
fh_loader.exe -6 2>&1 | find "Base" 1>nul 2>nul || ECHOC {%c_e%}fh_loader.exe cannot run{%c_i%}{\n}&& call log %logger% F fh_loader.exe-cannot-run&& goto FATAL
::ECHO.检查filedialog...
if not exist tool\Win\filedialog.exe ECHOC {%c_e%}Cannot find filedialog.exe{%c_i%}{\n}& call log %logger% F Cannot-find-filedialog.exe& goto FATAL
filedialog.exe 2>&1 | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}filedialog.exe cannot run{%c_i%}{\n}&& call log %logger% F filedialog.exe-cannot-run&& goto FATAL
::ECHO.检查gpttool...
if not exist tool\Win\gpttool.exe ECHOC {%c_e%}Cannot find gpttool.exe{%c_i%}{\n}& call log %logger% F Cannot-find-gpttool.exe& goto FATAL
gpttool.exe -h 2>&1 | find "gpttool" 1>nul 2>nul || ECHOC {%c_e%}gpttool.exe cannot run{%c_i%}{\n}&& call log %logger% F gpttool.exe-cannot-run&& goto FATAL
::ECHO.检查HexTool...
::if not exist tool\Win\HexTool.exe ECHOC {%c_e%}找不到HexTool.exe{%c_i%}{\n}& call log %logger% F 找不到HexTool.exe& goto FATAL
::HexTool.exe | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}HexTool.exe无法运行{%c_i%}{\n}&& call log %logger% F HexTool.exe无法运行&& goto FATAL
::ECHO.检查libcurl.def...
::if not exist tool\Win\libcurl.def ECHOC {%c_e%}找不到libcurl.def{%c_i%}{\n}& call log %logger% F 找不到libcurl.def& goto FATAL
::ECHO.检查libcurl.dll...
::if not exist tool\Win\libcurl.dll ECHOC {%c_e%}找不到libcurl.dll{%c_i%}{\n}& call log %logger% F 找不到libcurl.dll& goto FATAL
::ECHO.检查magiskboot...
if not exist tool\Win\magiskboot.exe ECHOC {%c_e%}Cannot find magiskboot.exe{%c_i%}{\n}& call log %logger% F Cannot-find-magiskboot.exe& goto FATAL
magiskboot.exe 2>&1 | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}magiskboot.exe cannot run{%c_i%}{\n}&& call log %logger% F magiskboot.exe-cannot-run&& goto FATAL
::ECHO.检查numcomp...
if not exist tool\Win\numcomp.exe ECHOC {%c_e%}Cannot find numcomp.exe{%c_i%}{\n}& call log %logger% F Cannot-find-numcomp.exe& goto FATAL
numcomp.exe 999 888 | find "greater" 1>nul 2>nul || ECHOC {%c_e%}numcomp.exe cannot run{%c_i%}{\n}&& call log %logger% F numcomp.exe-cannot-run&& goto FATAL
::ECHO.检查qcedlxmlhelper...
if not exist tool\Win\qcedlxmlhelper.exe ECHOC {%c_e%}Cannot find qcedlxmlhelper.exe{%c_i%}{\n}& call log %logger% F Cannot-find-qcedlxmlhelper.exe& goto FATAL
qcedlxmlhelper.exe 2>&1 | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}qcedlxmlhelper.exe cannot run{%c_i%}{\n}&& call log %logger% F qcedlxmlhelper.exe-cannot-run&& goto FATAL
::ECHO.检查QCNTool...
::if not exist tool\Win\QCNTool.exe ECHOC {%c_e%}找不到QCNTool.exe{%c_i%}{\n}& call log %logger% F 找不到QCNTool.exe& goto FATAL
::QCNTool.exe -h | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}QCNTool.exe无法运行{%c_i%}{\n}&& call log %logger% F QCNTool.exe无法运行&& goto FATAL
::ECHO.检查QMSL_MSVC10R.dll...
::if not exist tool\Win\QMSL_MSVC10R.dll ECHOC {%c_e%}找不到QMSL_MSVC10R.dll{%c_i%}{\n}& call log %logger% F 找不到QMSL_MSVC10R.dll& goto FATAL
::ECHO.检查QSaharaServer...
if not exist tool\Win\QSaharaServer.exe ECHOC {%c_e%}Cannot find QSaharaServer.exe{%c_i%}{\n}& call log %logger% F Cannot-find-QSaharaServer.exe& goto FATAL
QSaharaServer.exe | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}QSaharaServer.exe cannot run{%c_i%}{\n}&& call log %logger% F QSaharaServer.exe-cannot-run&& goto FATAL
::ECHO.检查resizecmdwindow...
::if not exist tool\Win\resizecmdwindow.exe ECHOC {%c_e%}找不到resizecmdwindow.exe{%c_i%}{\n}& call log %logger% F 找不到resizecmdwindow.exe& goto FATAL
::resizecmdwindow.exe | find "usage" 1>nul 2>nul || ECHOC {%c_e%}resizecmdwindow.exe无法运行{%c_i%}{\n}&& call log %logger% F resizecmdwindow.exe无法运行&& goto FATAL
::ECHO.检查simg_dump...
if not exist tool\Win\simg_dump.exe ECHOC {%c_e%}Cannot find simg_dump.exe{%c_i%}{\n}& call log %logger% F Cannot-find-simg_dump.exe& goto FATAL
simg_dump.exe 2>&1 | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}simg_dump.exe cannot run{%c_i%}{\n}&& call log %logger% F simg_dump.exe-cannot-run&& goto FATAL
::ECHO.检查strtofile...
if not exist tool\Win\strtofile.exe ECHOC {%c_e%}Cannot find strtofile.exe{%c_i%}{\n}& call log %logger% F Cannot-find-strtofile.exe& goto FATAL
if exist %tmpdir%\bff-test.txt del %tmpdir%\bff-test.txt 1>nul
echo.bff-test|strtofile.exe %tmpdir%\bff-test.txt || ECHOC {%c_e%}strtofile.exe cannot run{%c_i%}{\n}&& call log %logger% F strtofile.exe-cannot-run&& goto FATAL
for /f %%a in (%tmpdir%\bff-test.txt) do (if not "%%a"=="bff-test" ECHOC {%c_e%}strtofile.exe cannot run{%c_i%}{\n}& call log %logger% F strtofile.exe-cannot-run& goto FATAL)
del %tmpdir%\bff-test.txt 1>nul
::ECHO.检查TAwExploitPatcher...
if not exist tool\Win\TAwExploitPatcher.exe ECHOC {%c_e%}Cannot find TAwExploitPatcher.exe{%c_i%}{\n}& call log %logger% F Cannot-find-TAwExploitPatcher.exe& goto FATAL
TAwExploitPatcher.exe 2>&1 | find "Usage" 1>nul 2>nul || ECHOC {%c_e%}TAwExploitPatcher.exe cannot run{%c_i%}{\n}&& call log %logger% F TAwExploitPatcher.exe-cannot-run&& goto FATAL
::ECHO.检查bootctl...
if not exist tool\Android\bootctl ECHOC {%c_e%}Cannot find bootctl{%c_i%}{\n}& call log %logger% F Cannot-find-bootctl& goto FATAL
::ECHO.检查busybox...
if not exist tool\Android\busybox ECHOC {%c_e%}Cannot find busybox{%c_i%}{\n}& call log %logger% F Cannot-find-busybox& goto FATAL
::ECHO.检查mke2fs...
if not exist tool\Android\mke2fs ECHOC {%c_e%}Cannot find mke2fs{%c_i%}{\n}& call log %logger% F Cannot-find-mke2fs& goto FATAL
::ECHO.检查mkfs.exfat...
if not exist tool\Android\mkfs.exfat ECHOC {%c_e%}Cannot find mkfs.exfat{%c_i%}{\n}& call log %logger% F Cannot-find-mkfs.exfat& goto FATAL
::ECHO.检查mkfs.fat...
if not exist tool\Android\mkfs.fat ECHOC {%c_e%}Cannot find mkfs.fat{%c_i%}{\n}& call log %logger% F Cannot-find-mkfs.fat& goto FATAL
::ECHO.检查mkntfs...
if not exist tool\Android\mkntfs ECHOC {%c_e%}Cannot find mkntfs{%c_i%}{\n}& call log %logger% F Cannot-find-mkntfs& goto FATAL
::ECHO.检查qualcomm_config.py...
if not exist tool\Other\qualcomm_config.py ECHOC {%c_e%}Cannot find qualcomm_config.py{%c_i%}{\n}& call log %logger% F Cannot-find-qualcomm_config.py& goto FATAL
:STARTPRE-DONE
call log %logger% I Startup-preparation-complete
ENDLOCAL
goto :eof


:ADBPRE
call log framework.bat-adbpre I Received-variables:args2:%args2%
if "%args2%"=="" set args2=all
if "%args2%"=="all" (
    call write adbpush tool\Android\bootctl bootctl program
    call write adbpush tool\Android\busybox busybox program
    call write adbpush tool\Android\mke2fs mke2fs program
    call write adbpush tool\Android\mkfs.exfat mkfs.exfat program
    call write adbpush tool\Android\mkfs.fat mkfs.fat program
    call write adbpush tool\Android\mkntfs mkntfs program
    )
if not "%args2%"=="all" call write adbpush tool\Android\%args2% %args2% program
goto :eof





:FATAL
ECHO. & if exist tool\Win\ECHOC.exe (tool\Win\ECHOC {%c_e%}Sorry, the script encountered an error, cannot continue. Please check the log. {%c_h%}Press any key to exit...{%c_i%}{\n}& pause>nul & EXIT) else (ECHO.Sorry, the script encountered an error, cannot continue. Press any key to exit...& pause>nul & EXIT)
