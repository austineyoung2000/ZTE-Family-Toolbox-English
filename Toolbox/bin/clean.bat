::修改: n

::call clean twrpfactoryreset
::           twrpformatdata
::           formatfat32       [name:分区名 path:分区路径]  [卷标(可选,不填则不设置)]
::           formatntfs        [name:分区名 path:分区路径]  [卷标(可选,不填则不设置)]
::           formatexfat       [name:分区名 path:分区路径]  [卷标(可选,不填则不设置)]
::           formatext4        [name:分区名 path:分区路径]  [卷标(可选,不填则不设置)]
::           qcedl             分区名                      端口号(数字或auto)        引导文件完整路径(可选,不填不发送)


@ECHO OFF
set args1=%1& set args2=%2& set args3=%3& set args4=%4& set args5=%5& set args6=%6& set args7=%7& set args8=%8& set args9=%9
goto %args1%







:QCEDL
SETLOCAL
set logger=clean.bat-qcedl
::接收变量
set parname=%args2%& set port=%args3%& set fh=%args4%
call log %logger% I Received-variables:parname:%parname%.port:%port%.fh:%fh%
:QCEDL-1
::如果端口号为auto或空则自动检查端口
if "%port%"=="auto" call chkdev qcedl 1>nul
if "%port%"=="auto" set port=%chkdev__port__qcedl%
if "%port%"=="" call chkdev qcedl 1>nul
if "%port%"=="" set port=%chkdev__port__qcedl%
::发送引导
if not "%fh%"=="" call write qcedlsendfh %port% %fh% auto
::读取设备信息
call info qcedl %port%
if not "%info__qcedl__portstatus%"=="firehose" ECHOC {%c_e%}Port is not in firehose mode. Send the programmer and configure the port before retrying. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Port-is-not-in-firehose-mode& pause>nul & ECHO.Retrying... & goto QCEDL-1
::回读, 解析分区表文件
if exist %tmpdir%\ptanalyse rd /s /q %tmpdir%\ptanalyse 1>>%logfile% 2>&1
md %tmpdir%\ptanalyse 1>>%logfile% 2>&1
set num=0
:QCEDL-2
if "%num%"=="%info__qcedl__lunnum%" ECHOC {%c_e%}Cannot find partition %parname%{%c_e%}& call log %logger% F Cannot-find-partition-%parname%& goto FATAL
call log %logger% I Read-back-and-parse-partition-table-%num%
call partable readgpt qcedl %info__qcedl__memtype% %num% gptmain %tmpdir%\ptanalyse\gpt_main%num%.bin noprompt %port%
gpttool.exe -p %tmpdir%\ptanalyse\gpt_main%num%.bin -f print:default:#insl:sector:10 -o %tmpdir%\output.txt 1>>%logfile% 2>&1 || ECHOC {%c_e%}Parse partition table %num% failed{%c_e%}&& call log %logger% F Parse-partition-table-%num%-failed&& goto FATAL
set parsizesec=
for /f "tokens=4,5 delims= " %%a in ('type %tmpdir%\output.txt ^| find " %parname% "') do set parstartsec=%%a& set parsizesec=%%b
if "%parsizesec%"=="" set /a num+=1& goto QCEDL-2
::找到目标分区, 开始擦除
call log %logger% I Currently-9008-Erase-%parname%.lun:%num%.Start-sector:%parstartsec%.Sector-count:%parsizesec%
echo.^<erase SECTOR_SIZE_IN_BYTES="%info__qcedl__secsize%" physical_partition_number="%num%" label="%parname%" start_sector="%parstartsec%" num_partition_sectors="%parsizesec%"/^>>%tmpdir%\tmp.xml
fh_loader.exe --port=\\.\COM%port% --memoryname=%info__qcedl__memtype% --search_path=%tmpdir% --sendxml=%tmpdir%\tmp.xml --mainoutputdir=%tmpdir% --skip_configure --noprompt 1>>%logfile% 2>&1 || goto QCEDL-FAILED
find "Erasing the whole disk" "%tmpdir%\port_trace.txt" 1>nul 2>nul && ECHOC {%c_e%}Entire storage erased %num%. Incorrect parameters may have caused erroneous program execution. Please check the log, take corrective action, and contact the developer{%c_i%}{\n}&& call log %logger% F Entire-storage-erased-%num% && goto FATAL
find "invalid " "%tmpdir%\port_trace.txt" | find " result -1" 1>nul 2>nul && goto QCEDL-FAILED
call log %logger% I 9008-Erase-complete
ENDLOCAL
goto :eof
:QCEDL-FAILED
ECHOC {%c_e%}9008 Erase failed. Check the log for the specific command execution details. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E 9008-Erase-failed& pause>nul & ECHO.Retrying...
goto QCEDL-1


:FORMATEXT4
SETLOCAL
set logger=clean.bat-formatext4
set target=%args2%& set label=%args3%
call log %logger% I Received-variables:target:%target%.label:%label%
call framework adbpre mke2fs
if "%target:~0,4%"=="name" (goto FORMATEXT4-1) else (goto FORMATEXT4-2)
:FORMATEXT4-1
call info par %target:~5,999%
set parpath=%info__par__path%
goto FORMATEXT4-3
:FORMATEXT4-2
set parpath=%target:~5,999%
goto FORMATEXT4-3
:FORMATEXT4-3
call log %logger% I Attempt-unmount-%parpath%.Errors-are-normal-if-the-target-partition-is-not-mounted
adb.exe shell umount -f -d %parpath% 1>>%logfile% 2>&1
call log %logger% I Start-formatting-EXT4.Partition-path:%parpath%
set var=
if not "%label%"=="" adb.exe shell ./mke2fs -F -v -t ext4 -L %label% %parpath% 1>>%logfile% 2>&1 || set var=n
if "%label%"=="" adb.exe shell ./mke2fs -F -v -t ext4 %parpath% 1>>%logfile% 2>&1 || set var=n
if "%var%"=="n" ECHOC {%c_e%}Format EXT4 failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Format-EXT4-failed& pause>nul & ECHO.Retrying... & goto FORMATEXT4-3
call log %logger% I Format-EXT4-Complete
ENDLOCAL
goto :eof


:FORMATEXFAT
SETLOCAL
set logger=clean.bat-formatexfat
set target=%args2%& set label=%args3%
call log %logger% I Received-variables:target:%target%.label:%label%
call framework adbpre mkfs.exfat
if "%target:~0,4%"=="name" (goto FORMATEXFAT-1) else (goto FORMATEXFAT-2)
:FORMATEXFAT-1
call info par %target:~5,999%
set parpath=%info__par__path%
goto FORMATEXFAT-3
:FORMATEXFAT-2
set parpath=%target:~5,999%
goto FORMATEXFAT-3
:FORMATEXFAT-3
call log %logger% I Attempt-unmount-%parpath%.Errors-are-normal-if-the-target-partition-is-not-mounted
adb.exe shell umount -f -d %parpath% 1>>%logfile% 2>&1
call log %logger% I Start-formatting-EXFAT.Partition-path:%parpath%
set var=
if not "%label%"=="" adb.exe shell ./mkfs.exfat -n %label% %parpath% 1>>%logfile% 2>&1 || set var=n
if "%label%"=="" adb.exe shell ./mkfs.exfat %parpath% 1>>%logfile% 2>&1 || set var=n
if "%var%"=="n" ECHOC {%c_e%}Format EXFAT failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Format-EXFAT-failed& pause>nul & ECHO.Retrying... & goto FORMATEXFAT-3
call log %logger% I Format-EXFAT-Complete
ENDLOCAL
goto :eof


:FORMATFAT32
SETLOCAL
set logger=clean.bat-formatfat32
set target=%args2%& set label=%args3%
call log %logger% I Received-variables:target:%target%.label:%label%
call framework adbpre mkfs.fat
if "%target:~0,4%"=="name" (goto FORMATFAT32-1) else (goto FORMATFAT32-2)
:FORMATFAT32-1
call info par %target:~5,999%
set parpath=%info__par__path%
goto FORMATFAT32-3
:FORMATFAT32-2
set parpath=%target:~5,999%
goto FORMATFAT32-3
:FORMATFAT32-3
call log %logger% I Attempt-unmount-%parpath%.Errors-are-normal-if-the-target-partition-is-not-mounted
adb.exe shell umount -f -d %parpath% 1>>%logfile% 2>&1
call log %logger% I Start-formatting-FAT32.Partition-path:%parpath%
set var=
if not "%label%"=="" adb.exe shell ./mkfs.fat -F 32 -n %label% %parpath% 1>>%logfile% 2>&1 || set var=n
if "%label%"=="" adb.exe shell ./mkfs.fat -F 32 %parpath% 1>>%logfile% 2>&1 || set var=n
::-S %disksecsize%
if "%var%"=="n" ECHOC {%c_e%}Format FAT32 failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Format-FAT32-failed& pause>nul & ECHO.Retrying... & goto FORMATFAT32-3
call log %logger% I Format-FAT32-Complete
ENDLOCAL
goto :eof


:FORMATNTFS
SETLOCAL
set logger=clean.bat-formatntfs
set target=%args2%& set label=%args3%
call log %logger% I Received-variables:target:%target%.label:%label%
call framework adbpre mkntfs
if "%target:~0,4%"=="name" (goto FORMATNTFS-1) else (goto FORMATNTFS-2)
:FORMATNTFS-1
call info par %target:~5,999%
set parpath=%info__par__path%
goto FORMATNTFS-3
:FORMATNTFS-2
set parpath=%target:~5,999%
goto FORMATNTFS-3
:FORMATNTFS-3
call log %logger% I Attempt-unmount-%parpath%.Errors-are-normal-if-the-target-partition-is-not-mounted
adb.exe shell umount -f -d %parpath% 1>>%logfile% 2>&1
call log %logger% I Start-formatting-NTFS.Partition-path:%parpath%
set var=
if not "%label%"=="" adb.exe shell ./mkntfs -Q -L %label% %parpath% 1>>%logfile% 2>&1 || set var=n
if "%label%"=="" adb.exe shell ./mkntfs -Q %parpath% 1>>%logfile% 2>&1 || set var=n
::-s %disksecsize%
if "%var%"=="n" ECHOC {%c_e%}Format NTFS failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Format-NTFS-failed& pause>nul & ECHO.Retrying... & goto FORMATNTFS-3
call log %logger% I Format-NTFS-Complete
ENDLOCAL
goto :eof


:TWRPFACTORYRESET
SETLOCAL
set logger=clean.bat-twrpfactoryreset
call log %logger% I Start-TWRP-Factory-reset
:TWRPFACTORYRESET-1
adb.exe shell twrp wipe data 1>%tmpdir%\output.txt 2>&1 || ECHOC {%c_e%}TWRP Clear Data failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& type %tmpdir%\output.txt>>%logfile% && call log %logger% E TWRP-Clear-Data-failed&& pause>nul && goto TWRPFACTORYRESET-1
type %tmpdir%\output.txt>>%logfile%
find "ata" "%tmpdir%\output.txt" 1>nul 2>nul || ECHOC {%c_e%}TWRP Clear Data failed, TWRP did not execute the command. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E TWRP-Clear-Data-failed.TWRP-did-not-execute-the-command&& pause>nul && goto TWRPFACTORYRESET-1
adb.exe shell twrp wipe cache 1>%tmpdir%\output.txt 2>&1 || ECHOC {%c_e%}TWRP Clear Cache failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& type %tmpdir%\output.txt>>%logfile% && call log %logger% E TWRP-Clear-Cache-failed&& pause>nul && goto TWRPFACTORYRESET-1
type %tmpdir%\output.txt>>%logfile%
find "ache" "%tmpdir%\output.txt" 1>nul 2>nul || ECHOC {%c_e%}TWRP Clear Cache failed, TWRP did not execute the command. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E TWRP-Clear-Cache-failed.TWRP-did-not-execute-the-command&& pause>nul && goto TWRPFACTORYRESET-1
adb.exe shell twrp wipe dalvik 1>%tmpdir%\output.txt 2>&1 || ECHOC {%c_e%}TWRP Clear Dalvik failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& type %tmpdir%\output.txt>>%logfile% && call log %logger% E TWRP-Clear-Dalvik-failed&& pause>nul && goto TWRPFACTORYRESET-1
type %tmpdir%\output.txt>>%logfile%
find "alvik" "%tmpdir%\output.txt" 1>nul 2>nul || ECHOC {%c_e%}TWRP Clear Dalvik failed, TWRP did not execute the command. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E TWRP-Clear-Dalvik-failed.TWRP-did-not-execute-the-command&& pause>nul && goto TWRPFACTORYRESET-1
call log %logger% I TWRP-Factory-reset-complete
ENDLOCAL
goto :eof


:TWRPFORMATDATA
SETLOCAL
set logger=clean.bat-twrpformatdata
call log %logger% I Start-TWRP-Format-Data
:TWRPFORMATDATA-1
adb.exe shell twrp format data 1>%tmpdir%\output.txt 2>&1 || ECHOC {%c_e%}TWRP Format Data failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& type %tmpdir%\output.txt>>%logfile% && call log %logger% E TWRP-Format-Data-failed && pause>nul && goto TWRPFORMATDATA-1
type %tmpdir%\output.txt>>%logfile%
find "ata" "%tmpdir%\output.txt" 1>nul 2>nul || ECHOC {%c_e%}TWRP Format Data failed, TWRP did not execute the command. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E TWRP-Format-Data-failed.TWRP-did-not-execute-the-command&& pause>nul && goto TWRPFORMATDATA-1
call reboot recovery recovery rechk 3
call log %logger% I TWRP-Format-Data-Complete
ENDLOCAL
goto :eof





:FATAL
ECHO. & if exist tool\Win\ECHOC.exe (tool\Win\ECHOC {%c_e%}Sorry, the script encountered an error, cannot continue. Please check the log. {%c_h%}Press any key to exit...{%c_i%}{\n}& pause>nul & EXIT) else (ECHO.Sorry, the script encountered an error, cannot continue. Press any key to exit...& pause>nul & EXIT)
