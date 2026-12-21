::call ztetoolbox confdevpre
::                confvariantflagpre
::                edlsetbootablestoragedrive  端口号      存储类型[auto emmc ufs spinor]   引导文件完整路径(可选,不填不发送)
::                edlreadall                  端口号      img存放文件夹                    引导文件完整路径(可选,不填不发送)
::                chkproduct                  读取的代号


@ECHO OFF
set args1=%1& set args2=%2& set args3=%3& set args4=%4& set args5=%5& set args6=%6& set args7=%7& set args8=%8& set args9=%9
goto %args1%




:CHKPRODUCT
SETLOCAL
set logger=ztetoolbox.bat-chkproduct
::接收变量
set product_read=%args2%
call log %logger% I Received-variables:product_read:%product_read%
:CHKPRODUCT-1
if "%product_read%"=="%product%" goto CHKPRODUCT-DONE
if "%product%"=="P855A01" (
    if "%product_read%"=="P855A02" goto CHKPRODUCT-DONE
    if "%product_read%"=="P855A21" goto CHKPRODUCT-DONE)
if "%product%"=="P875A02" (
    if "%product_read%"=="P875A12" goto CHKPRODUCT-DONE
    if "%product_read%"=="P875N02" goto CHKPRODUCT-DONE
    if "%product_read%"=="NX666J" goto CHKPRODUCT-DONE)
if "%product%"=="P725A12" (
    if "%product_read%"=="P725A02" goto CHKPRODUCT-DONE)
if "%product%"=="P768A02" (
    if "%product_read%"=="P768S01" goto CHKPRODUCT-DONE)
if "%product%"=="NX729J" (
    if "%product_read%"=="NX729J-UN" goto CHKPRODUCT-DONE)
if "%product%"=="NX769J" (
    if "%product_read%"=="PQ83A01" goto CHKPRODUCT-DONE)
if "%product%"=="NP03J" (
    if "%product_read%"=="PQ83P01" goto CHKPRODUCT-DONE
    if "%product_read%"=="PQ83P02" goto CHKPRODUCT-DONE)
if "%product%"=="NX741J" (
    if "%product_read%"=="PQ85A01" goto CHKPRODUCT-DONE)
if "%product%"=="NP05J" (
    if "%product_read%"=="PQ84P01" goto CHKPRODUCT-DONE)
if "%product%"=="NX779J" (
    if "%product_read%"=="PQ83A06" goto CHKPRODUCT-DONE)
if "%product%"=="NP02J" (
    if "%product_read%"=="K68" goto CHKPRODUCT-DONE)
if "%product%"=="NX733J" (
    if "%product_read%"=="NX733J_NY" goto CHKPRODUCT-DONE
    if "%product_read%"=="NX736J" goto CHKPRODUCT-DONE
    if "%product_read%"=="PQ84A01" goto CHKPRODUCT-DONE)
if "%product%"=="NX711J" (
    if "%product_read%"=="PQ82A01" goto CHKPRODUCT-DONE
    if "%product_read%"=="NX712J" goto CHKPRODUCT-DONE
    if "%product_read%"=="PQ82A11" goto CHKPRODUCT-DONE
    if "%product_read%"=="NX713J" goto CHKPRODUCT-DONE
    if "%product_read%"=="PQ82A02" goto CHKPRODUCT-DONE)
call log %logger% W Model-mismatch:Actual-model:%product_read%.Selected-model:%product%
ECHOC {%c_w%}Wrong model. Current model %product_read% and the selected toolbox model %product% does not match. If you are certain the device model is correct, Press any key to continue, and report with a screenshot to the developer. otherwise do not continue.{%c_i%}{\n}
pause>nul
ENDLOCAL
goto :eof
:CHKPRODUCT-DONE
call log %logger% I Model-check-passed:Actual-model:%product_read%.Selected-model:%product%
ENDLOCAL
goto :eof


:EDLREADALL
SETLOCAL
set edlreadall_customize=n
set logger=ztetoolbox.bat-edlreadall
::接收变量
set port=%args2%& set imgpath=%args3%& set fh=%args4%
call log %logger% I Received-variables:port:%port%.imgpath:%imgpath%.fh:%fh%
:EDLREADALL-1
::检查img存放目录和引导文件是否存在
if not exist %imgpath% ECHOC {%c_e%}Cannot find %imgpath%{%c_i%}{\n}& call log %logger% F Cannot-find-%imgpath%& goto FATAL
if not "%fh%"=="" (if not exist %fh% ECHOC {%c_e%}Cannot find %fh%{%c_i%}{\n}& call log %logger% F Cannot-find-%fh%& goto FATAL)
::如果端口号为auto或空则自动检查端口
if not "%port%"=="auto" (if not "%port%"=="" goto EDLREADALL-2)
call chkdev qcedl 1>nul
set port=%chkdev__port__qcedl%
:EDLREADALL-2
::发送引导
if not "%fh%"=="" call write qcedlsendfh %port% %fh% auto
::读取设备信息
call info qcedl %port%
if not "%info__qcedl__portstatus%"=="firehose" ECHOC {%c_e%}Port is not in firehose mode. Send the programmer and configure the port before retrying. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Port-is-not-in-firehose-mode& pause>nul & ECHO.Retrying... & goto EDLREADALL-2
::创建目录
if not exist %imgpath%\images md %imgpath%\images 1>>%logfile% 2>&1
if not exist %imgpath%\for_developer md %imgpath%\for_developer 1>>%logfile% 2>&1
if exist tool\Other\ReadAllFunc_Readme_Chs.txt copy /Y tool\Other\ReadAllFunc_Readme_Chs.txt %imgpath%\for_developer\本目录说明.txt 1>nul
if exist tool\Other\ReadAllFunc_Readme_Eng.txt copy /Y tool\Other\ReadAllFunc_Readme_Eng.txt %imgpath%\for_developer\readme.txt 1>nul
if not exist %imgpath%\for_developer\orig md %imgpath%\for_developer\orig 1>>%logfile% 2>&1
if not exist %imgpath%\for_developer\generate md %imgpath%\for_developer\generate 1>>%logfile% 2>&1
::回读, 解析分区表文件
::    生成partition.xml表头
echo.^<?xml version="1.0" ?^>>%imgpath%\for_developer\orig\partition.xml
echo.^<configuration^>>>%imgpath%\for_developer\orig\partition.xml
echo.^<parser_instructions^>>>%imgpath%\for_developer\orig\partition.xml
echo.WRITE_PROTECT_BOUNDARY_IN_KB=0|find "=" 1>>%imgpath%\for_developer\orig\partition.xml
echo.SECTOR_SIZE_IN_BYTES = %info__qcedl__secsize%|find "=" 1>>%imgpath%\for_developer\orig\partition.xml
echo.GROW_LAST_PARTITION_TO_FILL_DISK=true>>%imgpath%\for_developer\orig\partition.xml
echo.GPT_SIZE_IN_SECTORS = [unknown_GPT_SIZE_IN_SECTORS]>>%imgpath%\for_developer\orig\partition.xml
echo.^</parser_instructions^>>>%imgpath%\for_developer\orig\partition.xml
set xmls=
set num=0& set gptmainsizesec=undefined
:EDLREADALL-3
::    所有lun解析完成, 继续下一步
if "%num%"=="%info__qcedl__lunnum%" goto EDLREADALL-5
echo.^<?xml version="1.0" ?^>>%imgpath%\for_developer\orig\rawprogram%num%.xml& echo.^<data^>>>%imgpath%\for_developer\orig\rawprogram%num%.xml
call partable readgpt qcedl %info__qcedl__memtype% %num% gptmain %imgpath%\for_developer\orig\gpt_main%num%.bin notice %port%
call partable readgpt qcedl %info__qcedl__memtype% %num% gptbackup %imgpath%\for_developer\orig\gpt_backup%num%.bin notice %port%
call log %logger% I Parse-partition-table-%num%
gpttool.exe -p %imgpath%\for_developer\orig\gpt_main%num%.bin -f print:default:default:sector:10 -o %tmpdir%\output.txt 1>>%tmpdir%\tmp.txt 2>&1 || type %tmpdir%\tmp.txt>>%logfile%&& ECHOC {%c_e%}Parse partition table %num% failed{%c_e%}&& call log %logger% F Parse-partition-table-%num%-failed&& goto FATAL
type %tmpdir%\tmp.txt>>%logfile%
::    读取和检查分区表大小
set gptmainsizesec_read=
for /f "tokens=2 delims= " %%a in ('type "%tmpdir%\tmp.txt" ^| find "[Info][BasicInfo]ParDataArea_Start_Sec_Dec"') do set gptmainsizesec_read=%%a
if "%gptmainsizesec_read%"=="" ECHOC {%c_e%}Read partition table %num% size failed{%c_e%}& call log %logger% F Read-partition-table-%num%-size-failed& goto FATAL
if not "%gptmainsizesec%"=="%gptmainsizesec_read%" (if "%gptmainsizesec%"=="undefined" (set gptmainsizesec=%gptmainsizesec_read%) else (ECHOC {%c_e%}Partition table %num% size is %gptmainsizesec_read% sector. Previous LU Partition table size is %gptmainsizesec% sector. Size mismatch.{%c_e%}& call log %logger% F Partition-table-%num%-size-is-%gptmainsizesec_read%-sector.Previous-LU-Partition-table-size-is-%gptmainsizesec%-sector.Size-mismatch& goto FATAL))
set /a gptbackupsizesec=%gptmainsizesec%-1
::    将目标lun分区信息写入partition.xml
echo.^<physical_partition^>>>%imgpath%\for_developer\orig\partition.xml
gpttool.exe -p %imgpath%\for_developer\orig\gpt_main%num%.bin -f print:qcedl_partitionxml -o %tmpdir%\tmp.txt 1>>%logfile% 2>&1 || ECHOC {%c_e%}Parse partition table %num% failed{%c_e%}&& call log %logger% F Parse-partition-table-%num%-failed&& goto FATAL
type %tmpdir%\tmp.txt>>%imgpath%\for_developer\orig\partition.xml
echo.^</physical_partition^>>>%imgpath%\for_developer\orig\partition.xml
::    生成edlreadall-parlist.txt, 请求用户确认要回读的分区
echo.Confirm partition table %num% partitions or regions to read back. Unalloc_xxx is unpartitioned space. Remove [] means skip reading that partition or region. Close and save the document to confirm...>%tmpdir%\edlreadall-parlist.txt
for /f "tokens=3,6 delims= " %%a in ('type "%tmpdir%\output.txt" ^| find "["') do echo.[%%a]          %%b >>%tmpdir%\edlreadall-parlist.txt
busybox.exe sed -i "s/\[userdata\]/userdata/g;s/\[last_parti\]/last_parti/g;s/\[mindowsesp\]/mindowsesp/g;s/\[mindowswin\]/mindowswin/g;s/\[mindowsdat\]/mindowsdat/g" %tmpdir%\edlreadall-parlist.txt
if "%edlreadall_customize%"=="y" ECHOC {%c_h%}Waiting for partition table confirmation %num% Read back partition...{%c_i%}{\n}& start /wait tool\Win\Notepad3\Notepad3.exe %tmpdir%\edlreadall-parlist.txt & ECHO.continue...
set num2=1
:EDLREADALL-4
set parname=& set parsizesec=
for /f "tokens=3,4,6 delims= " %%a in ('type %tmpdir%\output.txt ^| find "[Item%num2%]"') do set parname=%%a& set parstartsec=%%b& set parsizesec=%%c
::    fastboot线刷脚本, 在当前lun第1个分区前加入此lun的分区表刷入脚本
if "%num2%"=="1" echo.::fastboot flash partition:%num% %%~dp0images\gpt_both%num%.bin ^|^| @echo "Flash gpt_both%num%.bin error" >>%imgpath%\flash_all.bat
::    分区名为空代表已读完目标lun分区. 继续读下一个lun
if "%parname%"=="" (
    echo.^<program filename="gpt_main%num%.bin" label="PrimaryGPT" physical_partition_number="%num%" start_sector="0" num_partition_sectors="%gptmainsizesec%" SECTOR_SIZE_IN_BYTES="%info__qcedl__secsize%"/^>>>%imgpath%\for_developer\orig\rawprogram%num%.xml
    echo.^<program filename="gpt_backup%num%.bin" label="BackupGPT" physical_partition_number="%num%" start_sector="NUM_DISK_SECTORS-%gptbackupsizesec%." num_partition_sectors="%gptbackupsizesec%" SECTOR_SIZE_IN_BYTES="%info__qcedl__secsize%"/^>>>%imgpath%\for_developer\orig\rawprogram%num%.xml
    echo.^</data^>>>%imgpath%\for_developer\orig\rawprogram%num%.xml
    set xmls=%xmls%/%imgpath%\for_developer\orig\rawprogram%num%.xml
    set /a num+=1& goto EDLREADALL-3)
if "%parsizesec%"=="" ECHOC {%c_e%}partition %parname% There is an error{%c_e%}& call log %logger% F partition-%parname%-There-is-an-error& goto FATAL
::找到目标分区, 写入分区数据
find "[%parname%]" "%tmpdir%\edlreadall-parlist.txt" 1>nul 2>nul || goto EDLREADALL-6
goto EDLREADALL-7
:EDLREADALL-6
echo.^<program filename="" label="%parname%" physical_partition_number="%num%" start_sector="%parstartsec%" num_partition_sectors="%parsizesec%" SECTOR_SIZE_IN_BYTES="%info__qcedl__secsize%"/^>>>%imgpath%\for_developer\orig\rawprogram%num%.xml
echo.::fastboot flash %parname% %%~dp0images\%parname%.img ^|^| @echo "Flash %parname% error" >>%imgpath%\flash_all.bat
call log %logger% I Skip-9008-Read-back-%parname%.lun:%num%.Partition-number:%num2%.Start-sector:%parstartsec%.Sector-count:%parsizesec%
goto EDLREADALL-8
:EDLREADALL-7
echo.^<program filename="%parname%.img" label="%parname%" physical_partition_number="%num%" start_sector="%parstartsec%" num_partition_sectors="%parsizesec%" SECTOR_SIZE_IN_BYTES="%info__qcedl__secsize%"/^>>>%imgpath%\for_developer\orig\rawprogram%num%.xml
echo.fastboot flash %parname% %%~dp0images\%parname%.img ^|^| @echo "Flash %parname% error" >>%imgpath%\flash_all.bat
goto EDLREADALL-8
:EDLREADALL-8
set /a num2+=1& goto EDLREADALL-4
:EDLREADALL-5
::完成partition.xml并生成分区表和xml文件
busybox.exe sed -i "s/\[unknown_GPT_SIZE_IN_SECTORS\]/%gptmainsizesec%/g" %imgpath%\for_developer\orig\partition.xml
echo.^</configuration^>>>%imgpath%\for_developer\orig\partition.xml
if exist tool\Win\ptool.exe (
    ECHO.Start generating the partition table and xml file...
    call log %logger% I Start-generating-the-partition-table-and-xml-file
    ptool.exe -x %imgpath%\for_developer\orig\partition.xml -t %imgpath%\for_developer\generate 1>>%logfile% 2>&1
    call log %logger% I Generate-partition-table-and-xml-File-complete)
::开始回读
ECHO.Start readback... & call read qcedlxml %port% %info__qcedl__memtype% %imgpath%\images %xmls%
::复制rawprogram.xml
copy /Y %imgpath%\for_developer\orig\rawprogram*.xml %imgpath%\images 1>>%logfile% 2>&1
call log %logger% I 9008-Full-partition-readback-complete
ENDLOCAL
goto :eof


:EDLSETBOOTABLESTORAGEDRIVE
SETLOCAL
set logger=ztetoolbox.bat-edlsetbootablestoragedrive
set port=%args2%& set storagetype=%args3%& set fh=%args4%
call log %logger% I Received-variables:port:%port%.storagetype:%storagetype%.fh:%fh%
:EDLSETBOOTABLESTORAGEDRIVE-1
::检查引导文件是否存在
if not "%fh%"=="" (if not exist %fh% ECHOC {%c_e%}Cannot find %fh%{%c_i%}{\n}& call log %logger% F Cannot-find-%fh%& goto FATAL)
::发送引导
if not "%fh%"=="" call write qcedlsendfh %port% %fh% %storagetype%
::确定存储类型
set storagetype_use=%storagetype%
if "%storagetype%"=="auto" call info qcedl %port%
if "%storagetype%"=="auto" set storagetype_use=%info__qcedl__memtype%
::开始
set value=
if "%storagetype_use%"=="emmc"   set value=0
if "%storagetype_use%"=="spinor" set value=0
if "%storagetype_use%"=="ufs"    ECHO.Check slot... & call slot qcedl chk
if "%storagetype_use%"=="ufs"    (
    ::注意: 此处需要修改slot.bat
    if "%slot__cur%"=="aonly" set value=1
    if "%slot__cur%"=="a"     set value=1
    if "%slot__cur%"=="b"     set value=2)
if not "%value%"=="" (
    echo.^<?xml version="1.0" ?^>^<data^>^<setbootablestoragedrive value="%value%" /^>^</data^>>%tmpdir%\cmd.xml
    fh_loader.exe --port=\\.\COM%port% --memoryname=%storagetype_use% --search_path=%tmpdir% --sendxml=cmd.xml --mainoutputdir=%tmpdir% --skip_config --noprompt 1>>%logfile% 2>&1 || ECHOC {%c_e%}setbootablestoragedrive %value% failed{%c_i%}{\n}&& call log %logger% E setbootablestoragedrive%value%-failed
)
call log %logger% I edlsetbootablestoragedrive%value%-Complete
ENDLOCAL & set edlsetbootablestoragedrive__value=%value%
goto :eof


:CONFVARIANTFLAGPRE
SETLOCAL
set num=2
if exist %tmpdir%\cmd.bat del %tmpdir%\cmd.bat 1>nul
:CONFVARIANTFLAGPRE-1
if %num% GTR 31 ECHOC {%c_e%}Too many configuration entries, Exceeds available capacity{%c_i%}{\n}& goto FATAL
for /f "tokens=%num% delims=[]," %%i in ('find "[variantflag_str]" "res\%product%\variantflag.csv"') do set name=%%i
if "%name%"=="done" goto CONFVARIANTFLAGPRE-2
for /f "tokens=%num% delims=," %%i in ('find "[%variantflag_str%]" "res\%product%\variantflag.csv"') do set value=%%i
echo.set %name%=%value%|find "set" 1>>%tmpdir%\cmd.bat
set /a num+=1
goto CONFVARIANTFLAGPRE-1
:CONFVARIANTFLAGPRE-2
ENDLOCAL
call %tmpdir%\cmd.bat
goto :eof


:CONFDEVPRE
SETLOCAL
set logger=ztetoolbox.bat-confdevpre
set num=2
:CONFDEVPRE-1
if %num% GTR 31 ECHOC {%c_e%}Too many configuration entries, Exceeds available capacity{%c_i%}{\n}& goto FATAL
for /f "tokens=%num% delims=[]," %%i in ('find "[product]" "conf\dev.csv"') do set name=%%i
if "%name%"=="done" goto CONFDEVPRE-2
for /f "tokens=%num% delims=," %%i in ('find "[%product%]" "conf\dev.csv"') do set value=%%i
call framework conf dev-%product%.bat %name% %value%
set /a num+=1
goto CONFDEVPRE-1
:CONFDEVPRE-2
ENDLOCAL
call conf\dev-%product%.bat
goto :eof










:FATAL
ECHO. & if exist tool\Win\ECHOC.exe (tool\Win\ECHOC {%c_e%}Sorry, the script encountered an error, cannot continue. Please check the log. {%c_h%}Press any key to exit...{%c_i%}{\n}& pause>nul & EXIT) else (ECHO.Sorry, the script encountered an error, cannot continue. Press any key to exit...& pause>nul & EXIT)


