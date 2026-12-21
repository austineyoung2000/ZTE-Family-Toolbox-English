::修改: y

::call write system        分区名               img路径
::           recovery      分区名               img路径
::           fastboot      分区名               img路径
::           fastbootd     分区名               img路径
::           fastbootboot  img路径
::           qcedl         分区名               img路径                      端口号(数字或auto)                                    引导文件路径(可选,不填不发送)
::           qcedlxml      端口号(数字或auto)    存储类型(指定或auto)          img所在文件夹                                         xml路径                         引导文件路径(可选,不填不发送)
::           qcedlsendfh   端口号(数字或auto)    引导文件路径                 [auto emmc ufs spinor skip](配置端口方式,可选,默认auto)
::           qcdiag        端口号(数字或auto)    qcn路径
::           twrpinst      zip路径
::           sideload      zip路径
::           adbpush       源文件路径           推送后文件名                  [common program](文件类型,可选,默认common)


@ECHO OFF
set args1=%1& set args2=%2& set args3=%3& set args4=%4& set args5=%5& set args6=%6& set args7=%7& set args8=%8& set args9=%9
goto %args1%



:QCEDLSENDFH
SETLOCAL
set logger=write.bat-qcedlsendfh
::接收变量
set port=%args2%& set filepath=%args3%& set configuremode=%args4%
call log %logger% I Received-variables:port:%port%.filepath:%filepath%.configuremode:%configuremode%
::检查引导文件是否存在
::
if exist %filepath%\qsahara_device_programmer.xml set filepath=%filepath%\qsahara_device_programmer.xml
::
if not exist %filepath% ECHOC {%c_e%}Cannot find %filepath%{%c_i%}{\n}& call log %logger% F Cannot-find-%filepath%& goto FATAL
::扩充完整路径
for %%a in ("%filepath%") do set filepath=%%~fa
::如果端口号为auto则自动检查端口
if "%port%"=="auto" call chkdev qcedl 1>nul
if "%port%"=="auto" set port=%chkdev__port__qcedl%
:QCEDLSENDFH-1
call log %logger% I Sending-programmer
::此处采用通用方案. 有需要可自行增加方案.
goto QCEDLSENDFH-COMMON
:QCEDLSENDFH-COMMON
devprgchk.exe %filepath% 1>%tmpdir%\output.txt 2>&1 & type %tmpdir%\output.txt>>%logfile% & set qscmd=& set devprgtype=
for /f "tokens=2 delims=/" %%a in ('type %tmpdir%\output.txt ^| find "qsaharaservercmd/"') do set "qscmd=%%a"
for /f "tokens=2 delims=/" %%a in ('type %tmpdir%\output.txt ^| find "devprgtype/"') do set "devprgtype=%%a"
if "%qscmd%"=="" ECHOC {%c_e%}Identify programmer file %filepath% Error{%c_i%}{\n}& call log %logger% F Identify-programmer-file-%filepath%-Error& goto FATAL
QSaharaServer.exe -p \\.\COM%port% %qscmd% 1>%tmpdir%\output.txt 2>&1 & type %tmpdir%\output.txt>>%logfile%
if "%devprgtype%"=="single" (set var=File transferred successfully) else (set var=Successfully uploaded all images)
find "%var%" "%tmpdir%\output.txt" 1>nul 2>nul && goto QCEDLSENDFH-DONE
find "[portstatus]firehose" "%tmpdir%\output.txt" 1>nul 2>nul && ECHOC {%c_we%}Port is already in firehose mode, Skip sending programmer...{%c_i%}{\n}&& call log %logger% I Port-is-already-in-firehose-mode.Skip-sending-programmer&& goto QCEDLSENDFH-DONE
goto QCEDLSENDFH-FAILED
:QCEDLSENDFH-FAILED
ECHOC {%c_e%}Failed to send programmer. Re-enter 9008. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Failed-to-send-programmer&& pause>nul && ECHO.Retrying... && goto QCEDLSENDFH-1
:QCEDLSENDFH-DONE
call log %logger% I Programmer-sent
if "%configuremode%"=="ufs"    call :qcedlsendfh-configure-run %configuremode%& goto QCEDLSENDFH-CONFIGURE-DONE
if "%configuremode%"=="emmc"   call :qcedlsendfh-configure-run %configuremode%& goto QCEDLSENDFH-CONFIGURE-DONE
if "%configuremode%"=="spinor" call :qcedlsendfh-configure-run %configuremode%& goto QCEDLSENDFH-CONFIGURE-DONE
if "%configuremode%"=="auto"   call :qcedlsendfh-configure-run ufs
if "%configuremode%"=="auto"   (if "%result%"=="y" goto QCEDLSENDFH-CONFIGURE-DONE)
if "%configuremode%"=="auto"   call :qcedlsendfh-configure-run emmc
if "%configuremode%"=="auto"   (if "%result%"=="y" goto QCEDLSENDFH-CONFIGURE-DONE)
if "%configuremode%"=="auto"   call :qcedlsendfh-configure-run spinor
if "%configuremode%"=="auto"   (
    if "%result%"=="n" ECHOC {%c_w%}%configuremode% mode port configuration failed. The device may not be normally readable or writable{%c_i%}{\n}& ECHO.continue... & call log %logger% W %configuremode%-mode-port-configuration-failed
    goto QCEDLSENDFH-CONFIGURE-DONE)
::if "%configuremode%"=="skip" ()
ECHOC {%c_w%}Port configuration skipped. Device read or write operations may be abnormal{%c_i%}{\n}& call log %logger% W Skip-port-configuration& goto QCEDLSENDFH-CONFIGURE-DONE
:QCEDLSENDFH-CONFIGURE-DONE
ENDLOCAL
goto :eof
::call :qcedlsendfh-configure-run [ufs emmc spinor]
:qcedlsendfh-configure-run
set targetstoragetype=%1
set result=n
set n=0
echo.^<?xml version="1.0" ?^>^<data^>^<configure MemoryName="%targetstoragetype%" Verbose="0" AlwaysValidate="0" MaxDigestTableSizeInBytes="8192" ZlpAwareHost="1" SkipStorageInit="0" /^>^</data^>>%tmpdir%\cmd.xml
::
if "%edlconfigureplan%"=="zte" call log %logger% I Add-ZTE-parameters& busybox.exe sed -i "s/configure /configure Oem=\"ZTE\" /g" %tmpdir%\cmd.xml
::
:qcedlsendfh-configure-run-1
set /a num+=1
ECHOC {%c_we%}Try configuring port-%targetstoragetype%...{%c_i%}{\n}& call log %logger% I Configure-port-%targetstoragetype%-number-%num%-times
fh_loader.exe --port=\\.\COM%port% --memoryname=%targetstoragetype% --configure=%tmpdir%\cmd.xml --search_path=%tmpdir% --mainoutputdir=%tmpdir% --noprompt 1>>%logfile% 2>&1
if "%errorlevel%"=="0" (find "Got the ACK for the <configure>" "%tmpdir%\port_trace.txt" 1>nul 2>nul && set result=y&& goto :eof)
type %tmpdir%\port_trace.txt>>%logfile% & echo.>>%logfile%
if "%num%"=="5" (call log %logger% E Configure-port-%targetstoragetype%-failed.Too-many-retries& goto qcedlsendfh-configure-run-failed)
find "Host wants to send a Hash table 8192 larger than supported 0" "%tmpdir%\port_trace.txt" 1>nul 2>nul && call log %logger% I Remove-MaxDigestTableSizeInBytes-parameters && busybox.exe sed -i "s/MaxDigestTableSizeInBytes=\"[0-9]\+\" //g" %tmpdir%\cmd.xml && goto qcedlsendfh-configure-run-1
set resetplsize=n
find "Host's payload to target size is too large"                   "%tmpdir%\port_trace.txt" 1>nul 2>nul || set resetplsize=y
find "WARN: NAK: MaxPayloadSizeToTargetInBytes sent by host "       "%tmpdir%\port_trace.txt" | find "larger than supported " 1>nul 2>nul || set resetplsize=y
if "%resetplsize%"=="y" call log %logger% I Use-value-reported-by-device-MaxPayloadSizeToTargetInBytes-parameters & set MaxPayloadSizeToTargetInBytes_deviceresponse=
if "%resetplsize%"=="y" (
    for /f "tokens=5 delims= " %%a in ('type %tmpdir%\port_trace.txt ^| find " INFO: fh.attrs.MaxPayloadSizeToTargetInBytesSupported = "') do set MaxPayloadSizeToTargetInBytes_deviceresponse=%%a)
if "%resetplsize%"=="y" (
    if "%MaxPayloadSizeToTargetInBytes_deviceresponse%"=="" call log %logger% E Get-value-returned-by-device-MaxPayloadSizeToTargetInBytes-parameter-failed& goto qcedlsendfh-configure-run-failed
    busybox.exe sed -i "s/configure /configure MaxPayloadSizeToTargetInBytes=\"%MaxPayloadSizeToTargetInBytes_deviceresponse%\" /g" %tmpdir%\cmd.xml
    goto qcedlsendfh-configure-run-1)
call log %logger% E Configure-port-%targetstoragetype%-failed.Unknown-error& goto qcedlsendfh-configure-run-failed
:qcedlsendfh-configure-run-failed
if not "%configuremode%"=="auto" ECHOC {%c_w%}%configuremode% mode port configuration failed. The device may not be normally readable or writable{%c_i%}{\n}& ECHO.continue... & call log %logger% W %configuremode%-mode-port-configuration-failed
set result=n& goto :eof


:QCDIAG
SETLOCAL
set logger=write.bat-qcdiag
::接收变量
set port=%args2%& set filepath=%args3%
call log %logger% I Received-variables:port:%port%.filepath:%filepath%
:QCDIAG-1
::检查qcn是否存在
if not exist %filepath% ECHOC {%c_e%}Cannot find %filepath%{%c_i%}{\n}& call log %logger% F Cannot-find-%filepath%& goto FATAL
::如果端口号为auto则自动检查端口
if "%port%"=="auto" call chkdev qcdiag 1>nul
if "%port%"=="auto" set port=%chkdev__port__qcdiag%
::开始写入qcn
call log %logger% I Start-writing-QCN:%filepath%
QCNTool.exe -w -p %port% -f %filepath% 1>%tmpdir%\output.txt 2>&1
::注意: 原始输出中包含设备IMEI, 如不希望将原始输出保存到日志, 请将下面一行type命令注释掉
type %tmpdir%\output.txt>>%logfile%
find "Writing Data File to phone... OK" "%tmpdir%\output.txt" 1>nul 2>nul || ECHOC {%c_e%}Write QCN:%filepath% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Write-QCN:%filepath%-failed&& pause>nul && ECHO.Retrying... && goto QCDIAG-1
call log %logger% I Write-QCN:%filepath%-Complete
ENDLOCAL
goto :eof


:ADBPUSH
SETLOCAL
set logger=write.bat-adbpush
::接收变量
set filepath=%args2%& set pushname_full=%args3%& set mode=%args4%
call log %logger% I Received-variables:filepath:%filepath%.pushname_full:%pushname_full%.mode:%mode%
:ADBPUSH-1
::检查是否存在
if not exist %filepath% ECHOC {%c_e%}Cannot find %filepath%{%c_i%}{\n}& call log %logger% F Cannot-find-%filepath%& goto FATAL
::获取文件名(不包括扩展名)
for %%a in ("%pushname_full%") do set pushname=%%~na
::获取文件扩展名
for %%a in ("%pushname_full%") do set var=%%~xa
if not "%var%"=="" (set pushname_ext=%var:~1,999%) else (set pushname_ext=)
::检查设备模式
call chkdev all 1>nul
if not "%chkdev__mode%"=="system" (if not "%chkdev__mode%"=="recovery" ECHOC {%c_e%}Incorrect device mode. {%c_i%}Enter the system or Recovery mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Incorrect-device-mode& pause>nul & ECHO.Retrying... & goto ADBPUSH-1)
::推送模式
if "%mode:~0,7%"=="program" goto ADBPUSH-PROGRAM-%chkdev__mode%
goto ADBPUSH-COMMON
::推送程序模式-系统
:ADBPUSH-PROGRAM-SYSTEM
set pushfolder=./data/local/tmp
adb.exe push %filepath% ./sdcard/bff.tmp 1>%tmpdir%\output.txt 2>&1 || type %tmpdir%\output.txt>>%logfile% && ECHOC {%c_e%}Push %filepath% to./sdcard/bff.tmp failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Push-%filepath%-to./sdcard/bff.tmp-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-PROGRAM-%chkdev__mode%
type %tmpdir%\output.txt>>%logfile%
find " 1 file pushed, 0 skipped." "%tmpdir%\output.txt" 1>nul 2>nul || ECHOC {%c_e%}Push %filepath% to./sdcard/bff.tmp failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Push-%filepath%-to./sdcard/bff.tmp-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-PROGRAM-%chkdev__mode%
adb.exe shell mv -f ./sdcard/bff.tmp %pushfolder%/%pushname_full% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Move./sdcard/bff.tmp to %pushfolder%/%pushname_full% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Move./sdcard/bff.tmp-to-%pushfolder%/%pushname_full%-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-PROGRAM-%chkdev__mode%
adb.exe shell chmod 777 %pushfolder%/%pushname_full% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Grant permissions to %pushfolder%/%pushname_full% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Grant-permissions-to-%pushfolder%/%pushname_full%-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-PROGRAM-%chkdev__mode%
goto ADBPUSH-DONE
::推送程序模式-Recovery
:ADBPUSH-PROGRAM-RECOVERY
set pushfolder=.
adb.exe push %filepath% %pushfolder%/bff.tmp 1>%tmpdir%\output.txt 2>&1 || type %tmpdir%\output.txt>>%logfile% && ECHOC {%c_e%}Push %filepath% to %pushfolder%/bff.tmp failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Push-%filepath%-to-%pushfolder%/bff.tmp-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-PROGRAM-%chkdev__mode%
type %tmpdir%\output.txt>>%logfile%
find " 1 file pushed, 0 skipped." "%tmpdir%\output.txt" 1>nul 2>nul || ECHOC {%c_e%}Push %filepath% to %pushfolder%/bff.tmp failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Push-%filepath%-to-%pushfolder%/bff.tmp-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-PROGRAM-%chkdev__mode%
adb.exe shell mv -f %pushfolder%/bff.tmp %pushfolder%/%pushname_full% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Move %pushfolder%/bff.tmp to %pushfolder%/%pushname_full% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Move-%pushfolder%/bff.tmp-to-%pushfolder%/%pushname_full%-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-PROGRAM-%chkdev__mode%
adb.exe shell chmod 777 %pushfolder%/%pushname_full% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Grant permissions to %pushfolder%/%pushname_full% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Grant-permissions-to-%pushfolder%/%pushname_full%-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-PROGRAM-%chkdev__mode%
goto ADBPUSH-DONE
::通用推送模式
:ADBPUSH-COMMON
set pushfolder=./sdcard
    ::计算文件大小(b)
set filesize=
for /f "tokens=2 delims= " %%a in ('busybox.exe stat -t %filepath%') do set filesize=%%a
if "%filesize%"=="" ECHC {%c_e%}Get %filepath% size failed{%c_i%}{\n}& call log %logger% F Get-%filepath%-size-failed& goto FATAL
    ::获取剩余空间信息(b)
call framework adbpre busybox
set busyboxpath=%write__adbpush__filepath%
adb.exe shell %busyboxpath% df -B 1 2>&1 | find /v "Permission denied" 1>%tmpdir%\output.txt 2>&1
type %tmpdir%\output.txt>>%logfile%
find "Filesystem" "%tmpdir%\output.txt" 1>nul 2>nul || type %tmpdir%\output.txt>>%logfile% && ECHOC {%c_e%}Failed to retrieve free space. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Failed-to-retrieve-free-space&& pause>nul && ECHO.Retrying... && goto ADBPUSH-COMMON
type %tmpdir%\output.txt | busybox.exe tr "\r" "\n" | busybox.exe sed "s/$/\r/g" 1>%tmpdir%\output2.txt 2>&1 || ECHOC {%c_e%}Convert %tmpdir%\output.txt failed to process line endings. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Convert-%tmpdir%\output.txt-failed-to-process-line-endings&& pause>nul && ECHO.Retrying... && goto ADBPUSH-COMMON
del %tmpdir%\output.txt 1>>%logfile% 2>&1
for /f "tokens=4,6 delims= " %%a in ('type %tmpdir%\output2.txt') do echo.[%%a][%%b]>>%tmpdir%\output.txt
        ::df自动换行的特殊处理
for /f "tokens=3,5 delims= " %%a in ('type %tmpdir%\output2.txt') do echo.[%%a][%%b]>>%tmpdir%\output.txt
    ::比较剩余空间, 获得pushfolder
if "%chkdev__mode%"=="system" (goto ADBPUSH-COMMON-CHKSPACE-SYSTEM) else (goto ADBPUSH-COMMON-CHKSPACE-RECOVERY)
        ::开机状态(sdcard和data任意一个可用均代表sdcard可用)
:ADBPUSH-COMMON-CHKSPACE-SYSTEM
call :adbpush-common-chkspace sdcard
if "%result%"=="y" set pushfolder=./sdcard& goto ADBPUSH-COMMON-PUSH
call :adbpush-common-chkspace data
if "%result%"=="y" set pushfolder=./sdcard& goto ADBPUSH-COMMON-PUSH
ECHOC {%c_e%}No available device push path or insufficient space. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E No-available-device-push-path-or-insufficient-space& pause>nul & ECHO.Retrying... & goto ADBPUSH-COMMON
        ::其他状态
:ADBPUSH-COMMON-CHKSPACE-RECOVERY
call :adbpush-common-chkspace tmp
if "%result%"=="y" set pushfolder=./tmp& goto ADBPUSH-COMMON-PUSH
call :adbpush-common-chkspace data
if "%result%"=="y" set pushfolder=./data& goto ADBPUSH-COMMON-PUSH
call :adbpush-common-chkspace sdcard
if "%result%"=="y" set pushfolder=./sdcard& goto ADBPUSH-COMMON-PUSH
ECHOC {%c_e%}No available device push path or insufficient space. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E No-available-device-push-path-or-insufficient-space& pause>nul & ECHO.Retrying... & goto ADBPUSH-COMMON
        ::call :adbpush-common-chkspace 关键词(如sdcard)
:adbpush-common-chkspace
set keyword=%1
set var=
for /f "tokens=1 delims=[] " %%a in ('type %tmpdir%\output.txt ^| find "[/%keyword%]"') do set var=%%a
            ::失败
if "%var%"=="" set result=n& goto :eof
            ::如果存在bff.tmp和目标同名文件则排除其大小
set var2=
for /f "tokens=2 delims= " %%a in ('adb.exe shell %busyboxpath% stat -t ./%keyword%/bff.tmp 2^>^&1 ^| find /v "No such file or directory" ^| find "bff.tmp"') do set var2=%%a
if not "%var2%"=="" call calc s var nodec %var% %var2%
set var2=
for /f "tokens=2 delims= " %%a in ('adb.exe shell %busyboxpath% stat -t ./%keyword%/%pushname_full% 2^>^&1 ^| find /v "No such file or directory" ^| find "%pushname_full%"') do set var2=%%a
if not "%var2%"=="" call calc s var nodec %var% %var2%
            ::排除完毕
if not "%var%"=="" call calc numcomp %var% %filesize%
if not "%var%"=="" (if "%calc__numcomp__result%"=="greater" set result=y& goto :eof)
            ::失败
set result=n& goto :eof
:ADBPUSH-COMMON-PUSH
    ::推送文件
adb.exe push %filepath% %pushfolder%/bff.tmp 1>%tmpdir%\output.txt 2>&1 || type %tmpdir%\output.txt>>%logfile% && ECHOC {%c_e%}Push %filepath% to %pushfolder%/bff.tmp failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Push-%filepath%-to-%pushfolder%/bff.tmp-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-COMMON
type %tmpdir%\output.txt>>%logfile%
find " 1 file pushed, 0 skipped." "%tmpdir%\output.txt" 1>nul 2>nul || ECHOC {%c_e%}Push %filepath% to %pushfolder%/bff.tmp failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Push-%filepath%-to-%pushfolder%/bff.tmp-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-COMMON
adb.exe shell mv -f %pushfolder%/bff.tmp %pushfolder%/%pushname_full% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Move %pushfolder%/bff.tmp to %pushfolder%/%pushname_full% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Move-%pushfolder%/bff.tmp-to-%pushfolder%/%pushname_full%-failed&& pause>nul && ECHO.Retrying... && goto ADBPUSH-COMMON
    ::检查大小是否相等
set var=unknown
for /f "tokens=2 delims= " %%a in ('adb.exe shell %busyboxpath% stat -t %pushfolder%/%pushname_full% 2^>^&1 ^| find /v "No such file or directory" ^| find "%pushname_full%"') do set var=%%a
if not "%var%"=="%filesize%" ECHOC {%c_e%}Push %filepath% to %pushfolder%/%pushname_full% failed. Original file size %filesize% and file size after push %var% does not match. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Push-%filepath%-to-%pushfolder%/%pushname_full%-failed.Original-file-size-%filesize%-and-file-size-after-push-%var%-does-not-match&& pause>nul && ECHO.Retrying... && goto ADBPUSH-COMMON
goto ADBPUSH-DONE
:ADBPUSH-DONE
call log %logger% I adb-Push-complete.File-path:%pushfolder%/%pushname_full%.Full-filename:%pushname_full%.Filename:%pushname%.File-extension:%pushname_ext%.Containing-directory:%pushfolder%
ENDLOCAL & set write__adbpush__filepath=%pushfolder%/%pushname_full%& set write__adbpush__filename_full=%pushname_full%& set write__adbpush__filename=%pushname%& set write__adbpush__folder=%pushfolder%& set write__adbpush__ext=%pushname_ext%
goto :eof


:SIDELOAD
SETLOCAL
set logger=write.bat-sideload
::接收变量
set zippath=%args2%
call log %logger% I Received-variables:zippath:%zippath%
:SIDELOAD-1
::检查是否存在
if not exist %zippath% ECHOC {%c_e%}Cannot find %zippath%{%c_i%}{\n}& call log %logger% F Cannot-find-%zippath%& goto FATAL
::安装
call reboot recovery sideload rechk 3
call log %logger% I Install-%zippath%
adb.exe sideload %zippath% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Install %zippath% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Install-%zippath%-failed&& pause>nul && ECHO.Retrying... && goto SIDELOAD-1
ENDLOCAL
goto :eof


:TWRPINST
SETLOCAL
set logger=write.bat-twrpinst
::接收变量
set zippath=%args2%
call log %logger% I Received-variables:zippath:%zippath%
:TWRPINST-1
::检查是否存在
if not exist %zippath% ECHOC {%c_e%}Cannot find %zippath%{%c_i%}{\n}& call log %logger% F Cannot-find-%zippath%& goto FATAL
::推送
call log %logger% I Push-%zippath%
call write adbpush %zippath% bff.zip common
::adb.exe push %zippath% ./tmp/bff.zip 1>>%logfile% 2>&1 || ECHOC {%c_e%}推送%zippath%失败. {%c_h%}按任意键重试...{%c_i%}{\n}&& call log %logger% E 推送%zippath%失败&& pause>nul && ECHO.重试... && goto TWRPINST-1
::安装
call log %logger% I Install-%write__adbpush__filepath%
adb.exe shell twrp install %write__adbpush__filepath% 1>%tmpdir%\output.txt 2>&1 || type %tmpdir%\output.txt>>%logfile% && call log %logger% E Install-%zippath%-failed&& ECHOC {%c_e%}Install %zippath% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& pause>nul && ECHO.Retrying... && goto TWRPINST-1
type %tmpdir%\output.txt>>%logfile%
find "zip" "%tmpdir%\output.txt" 1>nul 2>nul || ECHOC {%c_e%}Install %zippath% failed, TWRP did not execute the command. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Install-%zippath%-failed,TWRP-did-not-execute-the-command&& pause>nul && ECHO.Retrying... && goto TWRPINST-1
adb.exe shell rm %write__adbpush__filepath% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Delete %write__adbpush__filepath% failed{%c_i%}{\n}&& call log %logger% E Delete-%write__adbpush__filepath%-failed
ENDLOCAL
goto :eof


:QCEDLXML
SETLOCAL
set logger=write.bat-qcedlxml
::接收变量
set port=%args2%& set memory=%args3%& set searchpath=%args4%& set xml=%args5%& set fh=%args6%
call log %logger% I Received-variables:port:%port%.memory:%memory%.searchpath:%searchpath%.xml:%xml%.fh:%fh%
:QCEDLXML-1
::检查searchpath是否存在
if not exist %searchpath% ECHOC {%c_e%}Cannot find %searchpath%{%c_i%}{\n}& call log %logger% F Cannot-find-%searchpath%& goto FATAL
::逐个处理xml
call log %logger% I Start-processing-xml
    ::清空%tmpdir%\qcedlxml
if exist %tmpdir%\qcedlxml rd /s /q %tmpdir%\qcedlxml 1>>%logfile% 2>&1
md %tmpdir%\qcedlxml 1>>%logfile% 2>&1
    ::开始循环
set xml_new=& set num=1
:QCEDLXML-PROCESSXML
set var=
for /f "tokens=%num% delims=/" %%a in ('echo.%xml%') do set var=%%a
if "%var%"=="" (
    if "%xml_new%"=="" ECHOC {%c_e%}Missing xml parameters{%c_i%}{\n}& call log %logger% F Missing-xml-parameters& goto FATAL
    set xml=%xml_new%& goto QCEDLXML-FLASH-START)
if exist %searchpath%\%var% set var=%searchpath%\%var%& goto QCEDLXML-PROCESSXML-1
if exist %var% goto QCEDLXML-PROCESSXML-1
ECHOC {%c_e%}Cannot find %var%{%c_i%}{\n}& call log %logger% F Cannot-find-%var%& goto FATAL
:QCEDLXML-PROCESSXML-1
    ::复制xml到%tmpdir%\qcedlxml\%num%.xml 由于此处copy命令经常失败, 可能是电脑环境原因, 故改用busybox.exe
::copy /Y %var% %tmpdir%\qcedlxml\%num%.xml 1>>%logfile% 2>&1 || ECHOC {%c_e%}复制%var%到%tmpdir%\qcedlxml\%num%.xml失败. {%c_h%}按任意键重试...{%c_i%}{\n}&& call log %logger% E 复制%var%到%tmpdir%\qcedlxml\%num%.xml失败&& pause>nul && ECHO.重试... && goto QCEDLXML-PROCESSXML-1
busybox.exe cp -f %var% %tmpdir%\qcedlxml\%num%.xml 1>>%logfile% 2>&1 || ECHOC {%c_e%}Copy %var% to %tmpdir%\qcedlxml\%num%.xml failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Copy-%var%-to-%tmpdir%\qcedlxml\%num%.xml-failed&& pause>nul && ECHO.Retrying... && goto QCEDLXML-PROCESSXML-1
    ::尝试格式化xml. 格式化失败则说明非rawprogram, 跳过后续处理, 直接使用原xml
qcedlxmlhelper.exe -f %tmpdir%\qcedlxml\%num%.xml -m formatxml -o %tmpdir%\qcedlxml\%num%.xml 1>>%logfile% 2>&1 || goto QCEDLXML-PROCESSXML-NEXT
    ::处理xml-自定义
call :qcedlxml-xmlcustomprocessing %tmpdir%\qcedlxml\%num%.xml
:QCEDLXML-PROCESSXML-NEXT
    ::只有存在xml才发送
if exist %tmpdir%\qcedlxml\%num%.xml set xml_new=%xml_new%,%tmpdir%\qcedlxml\%num%.xml
set /a num+=1& goto QCEDLXML-PROCESSXML
    ::结束循环
:QCEDLXML-FLASH-START
::开始刷机
    ::如果端口号为auto则自动检查端口
if "%port%"=="auto" call chkdev qcedl 1>nul
if "%port%"=="auto" set port=%chkdev__port__qcedl%
    ::发送引导
if not "%fh%"=="" call write qcedlsendfh %port% %fh% %memory%
    ::如果存储类型为auto则自动识别
if "%memory%"=="auto" (
    call log %logger% I Automatically-detect-storage-type
    call info qcedl %port%)
if "%memory%"=="auto" (
    set memory=%info__qcedl__memtype%
    call log %logger% I Detected-storage-type-%info__qcedl__memtype%)
::检查端口状态
::QSaharaServer.exe -p \\.\COM%port% -d | find "[portstatus]firehose" 1>nul 2>nul || ECHOC {%c_e%}端口不在firehose模式. 请发送引导并配置端口后再试. {%c_h%}按任意键重试...{%c_i%}{\n}&& call log %logger% E 端口不在firehose模式&& pause>nul && ECHO.重试... && goto QCEDLXML-FLASH-START
:QCEDLXML-FLASH-COMMON
::if "%xml%"=="" call log %logger% I xml参数为空.跳过刷入& goto QCEDLXML-FLASH-SPARSE
call log %logger% I Start-9008-Flash
call :qcedlxml-flash-run %searchpath%
if "%result%"=="n" ECHOC {%c_e%}9008 Flash failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E 9008-Flash-failed& pause>nul & ECHO.Retrying... & goto QCEDLXML-FLASH-COMMON
:QCEDLXML-DONE
if exist %tmpdir%\qcedlxml rd /s /q %tmpdir%\qcedlxml 1>>%logfile% 2>&1
call log %logger% I 9008-All-flashing-complete
ENDLOCAL
goto :eof
::9008刷入
:qcedlxml-flash-run
set result=y
call log %logger% I Currently-9008-Flash.search_path-and-sendxml-Parameters-follow:
echo.%1 >>%logfile%
echo.%xml% >>%logfile%
fh_loader.exe --port=\\.\COM%port% --memoryname=%memory% --search_path=%1 --sendxml=%xml% --mainoutputdir=%tmpdir% --skip_configure --showpercentagecomplete --noprompt 1>>%logfile% 2>&1 || call log %logger% E 9008-Flash-failed&& set result=n&& goto :eof
::--testvipimpact   --zlpawarehost=1
:qcedlxml-flash-run-chkfilenotfound
find " Couldn't find the file " "%tmpdir%\port_trace.txt" 1>nul 2>nul || goto qcedlxml-flash-run-chkbadsparsefile
ECHOC {%c_w%}File not found: & call log %logger% W Following-files-not-found.Skip-flash:
setlocal enabledelayedexpansion
for /f "tokens=*" %%a in ('find " Couldn't find the file " "%tmpdir%\port_trace.txt"') do (
    set "line=%%a"
    for /f "tokens=3 delims='" %%b in ("!line!") do (
		ECHOC {%c_w%}%%b & echo.%%b >>%logfile%))
endlocal
ECHOC {%c_w%}.Flashing skipped...{%c_i%}{\n}
:qcedlxml-flash-run-chkbadsparsefile
find " Failed to parse sparse file. Skip flashing: " "%tmpdir%\port_trace.txt" 1>nul 2>nul || goto qcedlxml-flash-run-chkfilesizezero
ECHOC {%c_w%}sparse Image parsing failed: & call log %logger% W sparse-Image-parsing-failed.Skip-flash:
setlocal enabledelayedexpansion
for /f "tokens=*" %%a in ('find " Failed to parse sparse file. Skip flashing: " "%tmpdir%\port_trace.txt"') do (
    set "line=%%a"
    for /f "tokens=11 delims= " %%b in ("!line!") do (
		ECHOC {%c_w%}%%b & echo.%%b >>%logfile%))
endlocal
ECHOC {%c_w%}.Flashing skipped...{%c_i%}{\n}
:qcedlxml-flash-run-chkfilesizezero
find " Filesize is 0 bytes. " "%tmpdir%\port_trace.txt" 1>%tmpdir%\tmp.txt 2>nul || goto qcedlxml-flash-run-done
busybox.exe sed -i "s/!//g" %tmpdir%\tmp.txt
ECHOC {%c_w%}File size is 0: & call log %logger% W Following-file-size-is-0.Skip-flash:
setlocal enabledelayedexpansion
for /f "tokens=*" %%a in ('find " Filesize is 0 bytes. " "%tmpdir%\tmp.txt"') do (
    set "line=%%a"
    for /f "tokens=2 delims='" %%b in ("!line!") do (
		ECHOC {%c_w%}%%b & echo.%%b >>%logfile%))
endlocal
ECHOC {%c_w%}.Flashing skipped...{%c_i%}{\n}
:qcedlxml-flash-run-done
call log %logger% I 9008-Flashing-complete
goto :eof
::自定义处理xml
:qcedlxml-xmlcustomprocessing
::请在此处添加对rawprogram xml的自定义处理. 将要处理的xml路径的变量为%1. 注意: 处理后的xml要覆盖原文件.
goto :eof


:QCEDL
SETLOCAL
set logger=write.bat-qcedl
::接收变量
set parname=%args2%& set filepath=%args3%& set port=%args4%& set fh=%args5%
call log %logger% I Received-variables:parname:%parname%.filepath:%filepath%.port:%port%.fh:%fh%
::检查img是否存在, 获取文件名和所在文件夹路径
if not exist %filepath% ECHOC {%c_e%}Cannot find %filepath%{%c_i%}{\n}& call log %logger% F Cannot-find-%filepath%& goto FATAL
for %%a in ("%filepath%") do set filepath_fullname=%%~nxa
for %%a in ("%filepath%") do set var=%%~dpa
set filepath_folder=%var:~0,-1%
::检查img是否sparse
set sparse=false
simg_dump.exe -f %filepath% -m basicinfo 1>>%logfile% 2>&1 && set sparse=true
::如果端口号为auto或空则自动检查端口
if not "%port%"=="auto" (if not "%port%"=="" goto QCEDL-2)
call chkdev qcedl 1>nul
set port=%chkdev__port__qcedl%
:QCEDL-2
::发送引导
if not "%fh%"=="" call write qcedlsendfh %port% %fh% auto
::读取设备信息
call info qcedl %port%
if not "%info__qcedl__portstatus%"=="firehose" ECHOC {%c_e%}Port is not in firehose mode. Send the programmer and configure the port before retrying. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Port-is-not-in-firehose-mode& pause>nul & ECHO.Retrying... & goto QCEDL-2
::回读, 解析分区表文件
if exist %tmpdir%\ptanalyse rd /s /q %tmpdir%\ptanalyse 1>>%logfile% 2>&1
md %tmpdir%\ptanalyse 1>>%logfile% 2>&1
set num=0
:QCEDL-3
if "%num%"=="%info__qcedl__lunnum%" ECHOC {%c_e%}Cannot find partition %parname%{%c_e%}& call log %logger% F Cannot-find-partition-%parname%& goto FATAL
call log %logger% I Read-back-and-parse-partition-table-%num%
call partable readgpt qcedl %info__qcedl__memtype% %num% gptmain %tmpdir%\ptanalyse\gpt_main%num%.bin noprompt %port%
gpttool.exe -p %tmpdir%\ptanalyse\gpt_main%num%.bin -f print:default:#insl:sector:10 -o %tmpdir%\output.txt 1>>%logfile% 2>&1 || ECHOC {%c_e%}Parse partition table %num% failed{%c_e%}&& call log %logger% F Parse-partition-table-%num%-failed&& goto FATAL
set parsizesec=
for /f "tokens=4,5 delims= " %%a in ('type %tmpdir%\output.txt ^| find " %parname% "') do set parstartsec=%%a& set parsizesec=%%b
if "%parsizesec%"=="" set /a num+=1& goto QCEDL-3
::找到目标分区, 开始刷入
call log %logger% I Currently-9008-Flash-%filepath%.lun:%num%.Start-sector:%parstartsec%.Sector-count:%parsizesec%
::由于部分设备只能使用xml刷入, 故生成xml
echo.^<?xml version="1.0" ?^>^<data^>^<program filename="%filepath_fullname%" physical_partition_number="%num%" label="%parname%" start_sector="%parstartsec%" num_partition_sectors="%parsizesec%" SECTOR_SIZE_IN_BYTES="%info__qcedl__secsize%" sparse="%sparse%"/^>^</data^>>%tmpdir%\tmp.xml
call write qcedlxml %port% %info__qcedl__memtype% %filepath_folder% %tmpdir%\tmp.xml
call log %logger% I 9008-Flashing-complete
ENDLOCAL
goto :eof


:SYSTEM
SETLOCAL
set logger=write.bat-system
set target=system
goto ADBDD


:RECOVERY
SETLOCAL
set logger=write.bat-recovery
set target=recovery
goto ADBDD


:ADBDD
::接收变量
set parname=%args2%& set imgpath=%args3%
call log %logger% I Received-variables:parname:%parname%.imgpath:%imgpath%
:ADBDD-1
::检查文件
if not exist %imgpath% ECHOC {%c_e%}Cannot find %imgpath%{%c_i%}{\n}& call log %logger% F Cannot-find-%imgpath%& goto FATAL
::系统下要检查Root
if "%target%"=="system" (
    call log %logger% I Start-checking-Root
    echo.su>%tmpdir%\cmd.txt& echo.exit>>%tmpdir%\cmd.txt& echo.exit>>%tmpdir%\cmd.txt
    adb.exe shell < %tmpdir%\cmd.txt 1>>%logfile% 2>&1 || ECHOC {%c_e%}Get Root failed. Check whether it has already been Shell Grant permissions to Root permissions. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Get-Root-failed&& pause>nul && ECHO.Retrying... && goto ADBDD-1)
::推送
call log %logger% I Start-pushing-%imgpath%
call write adbpush %imgpath% %parname%.img common
::adb.exe push %imgpath% %target%/%parname%.img 1>>%logfile% 2>&1 || ECHOC {%c_e%}推送%imgpath%到%target%/%parname%.img失败. {%c_h%}按任意键重试...{%c_i%}{\n}&& call log %logger% E 推送%imgpath%到%target%/%parname%.img失败&& pause>nul && ECHO.重试... && goto ADBDD-1
::获取分区路径
call info par %parname%
::刷入和清理
if "%target%"=="system" echo.su>%tmpdir%\cmd.txt& echo.dd if=%write__adbpush__filepath% of=%info__par__path% >>%tmpdir%\cmd.txt& echo.rm %write__adbpush__filepath%>>%tmpdir%\cmd.txt
if "%target%"=="recovery" echo.dd if=%write__adbpush__filepath% of=%info__par__path% >%tmpdir%\cmd.txt& echo.rm %write__adbpush__filepath%>>%tmpdir%\cmd.txt
echo.exit>>%tmpdir%\cmd.txt & echo.exit>>%tmpdir%\cmd.txt
call log %logger% I Start-flashing-%write__adbpush__filepath%-to-%info__par__path%
adb.exe shell < %tmpdir%\cmd.txt 1>>%logfile% 2>&1 || ECHOC {%c_e%}Flash %write__adbpush__filepath% to %info__par__path% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Flash-%write__adbpush__filepath%-to-%info__par__path%-failed&& pause>nul && ECHO.Retrying... && goto ADBDD-1
ENDLOCAL
goto :eof


:FASTBOOT
SETLOCAL
set logger=write.bat-fastboot
::接收变量
set parname=%args2%& set imgpath=%args3%
call log %logger% I Received-variables:parname:%parname%.imgpath:%imgpath%
:FASTBOOT-1
::检查文件
if not exist %imgpath% ECHOC {%c_e%}Cannot find %imgpath%{%c_i%}{\n}& call log %logger% F Cannot-find-%imgpath%& goto FATAL
::刷入
call log %logger% I Start-flashing-%imgpath%-to-%parname%
fastboot.exe flash %parname% %imgpath% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Flash %imgpath% to %parname% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Flash-%imgpath%-to-%parname%-failed&& pause>nul && ECHO.Retrying... && goto FASTBOOT-1
ENDLOCAL
goto :eof


:FASTBOOTD
SETLOCAL
set logger=write.bat-fastbootd
::接收变量
set parname=%args2%& set imgpath=%args3%
call log %logger% I Received-variables:parname:%parname%.imgpath:%imgpath%
:FASTBOOTD-1
::检查文件
if not exist %imgpath% ECHOC {%c_e%}Cannot find %imgpath%{%c_i%}{\n}& call log %logger% F Cannot-find-%imgpath%& goto FATAL
::刷入
call log %logger% I Start-flashing-%imgpath%-to-%parname%
fastboot.exe flash %parname% %imgpath% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Flash %imgpath% to %parname% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Flash-%imgpath%-to-%parname%-failed&& pause>nul && ECHO.Retrying... && goto FASTBOOTD-1
ENDLOCAL
goto :eof


:FASTBOOTBOOT
SETLOCAL
set logger=write.bat-fastbootboot
::接收变量
set imgpath=%args2%
call log %logger% I Received-variables:imgpath:%imgpath%
:FASTBOOTBOOT-1
::检查文件
if not exist %imgpath% ECHOC {%c_e%}Cannot find %imgpath%{%c_i%}{\n}& call log %logger% F Cannot-find-%imgpath%& goto FATAL
::临时启动
call log %logger% I Start-%imgpath%
fastboot.exe boot %imgpath% 1>>%logfile% 2>&1 && goto FASTBOOTBOOT-DONE
ECHOC {%c_e%}Start %imgpath% failed{%c_i%}{\n}& call log %logger% E Start-%imgpath%-failed
ECHO.1.Device did not enter the target mode, Retry temporary boot
ECHO.2.The script detected an error, Device entered the target mode, can continue
call input choice [1][2]
if "%choice%"=="2" goto FASTBOOTBOOT-DONE
call chkdev fastboot
ECHO.Retry temporary boot...
goto FASTBOOTBOOT-1
:FASTBOOTBOOT-DONE
ENDLOCAL
goto :eof








:FATAL
ECHO. & if exist tool\Win\ECHOC.exe (tool\Win\ECHOC {%c_e%}Sorry, the script encountered an error, cannot continue. Please check the log. {%c_h%}Press any key to exit...{%c_i%}{\n}& pause>nul & EXIT) else (ECHO.Sorry, the script encountered an error, cannot continue. Press any key to exit...& pause>nul & EXIT)

