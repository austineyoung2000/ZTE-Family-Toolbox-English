::这是一个主脚本示例,请按照此示例中的启动过程完成脚本的启动.

::常规准备,请勿改动
@ECHO OFF
chcp 936>nul
cd /d %~dp0
if exist bin (cd bin) else (ECHO.Cannot find bin. Check that the toolbox has been completely extracted, and that the script is in the correct location. & goto FATAL)

::加载配置,如果有自定义的配置文件也可以加在下面
if exist conf\fixed.bat (call conf\fixed) else (ECHO.Cannot find conf\fixed.bat & goto FATAL)
if exist conf\user.bat call conf\user
if not "%product%"=="" (if exist conf\dev-%product%.bat call conf\dev-%product%.bat)

::加载主题,请勿改动
if "%framework_theme%"=="" set framework_theme=default
call framework theme %framework_theme%
COLOR %c_i%

::自定义窗口大小,可以按照需要改动
TITLE Starting toolbox...
mode con cols=71

::检查和获取管理员权限,若不涉及需要管理员权限的程序可以去除
if not exist tool\Win\gap.exe ECHO.Cannot find gap.exe. Check that the toolbox has been completely extracted, and that the script is in the correct location. & goto FATAL
tool\Win\gap.exe %0 || EXIT

::启动准备和检查,请勿改动
call framework startpre
::call framework startpre skiptoolchk

::完成启动.请在下面编写你的脚本
TITLE [No device selected] ZTE Family Toolbox %prog_ver% by Coolapk@Mouzei [Free forever; not for sale]
CLS
if "%product%"=="" goto SELDEV
if not exist conf\dev-%product%.bat goto SELDEV
goto MENU



:MENU
TITLE [%model%] ZTE Family Toolbox %prog_ver% by Coolapk@Mouzei [Free forever; not for sale]
if not exist res\%product%\bak md res\%product%\bak
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.ZTE Family Toolbox %prog_ver% by Coolapk@Mouzei [Free forever; not for sale]
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.
ECHOC {%c_w%}[%model%]{%c_i%} %cpu%{%c_i%}{\n}
ECHOC {%c_we%}If the model is incorrect, first use "Select device model".{%c_i%}{\n}
ECHO.
ECHO.
ECHO.^< WARNING: Flashing unofficial firmware, including root, requires an unlocked bootloader. Otherwise the device may be bricked! ^>
ECHO.
ECHO.0.Unlock bootloader      000.Relock bootloader (not recommended)
ECHO.1.Obtain root            111.Recover from root-related boot failure
ECHO.2.Flash complete firmware via EDL 9008
ECHO.3.Flash recovery (TWRP)
ECHO.4.Back up all partitions (full storage backup)
ECHO.5.Bootloader-unlock-free method
ECHO.
::ECHO.10.努比亚临时解锁  11.9008发送引导
::ECHO.11.9008发送引导    
ECHO.14.ADB screen mirroring
ECHO.12.Flash selected partition    13.Read back selected partition
::ECHO.         15.临时进入全功能Fastboot
ECHO.16.View or set slot             17.Back up or restore QCN
::ECHO.18.骁龙8E5免解BL+保指纹  19.清空efisp分区(去除开机小字)
ECHO.20.Clear FRP partition          21.Change customization
ECHO.
ECHO.A.Open backup folder
ECHO.B.Select device model
ECHO.C.Check for updates (Password: ebxn)
ECHO.D.Change theme
ECHO.
ECHO.E.ZTE / nubia / RedMagic discussion and feedback group
ECHO.F.Firefly flashing resources (EDL packages, TWRP, etc.)
ECHO.G.About BFF
ECHO.
call input choice [0][000][1][111][2][3][4][5][12][13][14][16][17][20][21][A][B][C][D]#[E][F][G]
if "%choice%"=="0" goto UNLOCKBL
if "%choice%"=="000" goto LOCKBL
if "%choice%"=="1" goto ROOT
if "%choice%"=="111" goto ROOT-REC
if "%choice%"=="2" goto EDLFLASHFULL
if "%choice%"=="3" goto FLASHREC
if "%choice%"=="4" goto BAKALL
if "%choice%"=="5" goto BYPASSUNLOCK
if "%choice%"=="10" goto NUBIAUNLOCK
if "%choice%"=="11" goto EDLSENDFH
if "%choice%"=="12" goto WRITEPAR
if "%choice%"=="13" goto READPAR
if "%choice%"=="14" call scrcpy ZTE-Family-Toolbox-ADB-Screen-Mirroring
if "%choice%"=="15" goto ENTERDBGFB
if "%choice%"=="16" goto SLOT
if "%choice%"=="17" goto QCN
if "%choice%"=="18" goto 8E5CUSTOMIZEDBL
if "%choice%"=="19" goto CLEANEFISP
if "%choice%"=="20" goto CLEANFRP
if "%choice%"=="21" goto CONVERTVARIANTFLAG
if "%choice%"=="A" call open folder res\%product%\bak
if "%choice%"=="B" goto SELDEV
if "%choice%"=="C" call open common https://syxz.lanzoue.com/b01g0i33c
if "%choice%"=="D" goto THEME
if "%choice%"=="E" start "" "https://yhfx.jwznb.com/share?key=BBmdd7wE9CNv&ts=1707895931 "
if "%choice%"=="F" call open common https://www.yhcres.top/
if "%choice%"=="G" call open common https://gitee.com/mouzei/bff
goto MENU





:BYPASSUNLOCK
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Unlock-free method BL
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
if "%unlockbypassplan%"=="n" ECHOC {%c_e%}%model% does not currently support this feature. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU
ECHO. [%model%]
ECHO.
ECHO.-Feature description:
ECHO. This feature lets you boot third-party firmware without unlocking the bootloader, achieving a similar effect to unlocking.
ECHO. This feature should theoretically not erase data, but backing up important data is still recommended.
ECHO. This feature does not affect the system fingerprint reader.
if "%unlockbypassplan%"=="efisp" ECHO. This feature can restore fingerprint functionality affected by unlocking.
ECHO. This feature relies on an Android vulnerability, may stop working if the vendor fixes it. If it stops working, try downgrading to an older system.
if "%unlockbypassplan%"=="taw" ECHO. A full system update or unbrick flash will remove the unlock-free method, Reuse this feature if it stops working.
ECHO.Disabling system updates is recommended.
ECHO.
ECHO.1.Apply unlock-free method   2.Remove unlock-free method   A.Return to main menu
ECHO.
call input choice [1][2][A]
ECHO.
if "%choice%"=="A" goto MENU
ECHOC {%c_h%}Please enter 9008...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%choice%"=="1" set unlockbypassfunc=bypass
if "%choice%"=="2" set unlockbypassfunc=recover
goto BYPASSUNLOCK-%unlockbypassfunc%-%unlockbypassplan%
goto FATAL
:BYPASSUNLOCK-BYPASS-TAW
if "%storagetype%"=="ufs" (set targetlun=4& set secsize=4096) else (set targetlun=0& set secsize=512)
if "%parlayout:~0,2%"=="ab" ECHO.Check current slot... & call slot qcedl chk
if "%parlayout:~0,2%"=="ab" (set targetuefisecapppar=uefisecapp_%slot__cur%) else (set targetuefisecapppar=uefisecapp)
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
ECHO.Back up %targetuefisecapppar%...
call read qcedl %targetuefisecapppar% res\%product%\bak\%targetuefisecapppar%.img noprompt %chkdev__port__qcedl%
copy /Y res\%product%\bak\%targetuefisecapppar%.img res\%product%\bak\%targetuefisecapppar%_%baktime%.img 1>>%logfile% 2>&1 || goto FATAL
ECHO.Back up gpt_main%targetlun%...
call partable readgpt qcedl %storagetype% %targetlun% gptmain res\%product%\bak\gpt_main%targetlun%.bin noprompt %chkdev__port__qcedl%
copy /Y res\%product%\bak\gpt_main%targetlun%.bin res\%product%\bak\gpt_main%targetlun%_%baktime%.bin 1>>%logfile% 2>&1 || goto FATAL
ECHO.Files backed up to bin\res\%product%\bak.
ECHO.Patch %targetuefisecapppar%...
TAwExploitPatcher.exe --type uefisecapp -i res\%product%\bak\%targetuefisecapppar%.img -o %tmpdir%\bypassunlock_par.bin 1>>%logfile% 2>&1 || ECHOC {%c_e%}Patch %targetuefisecapppar% failed. Take a screenshot and contact the developer in the group.{%c_i%}{\n}&& call log %logger% F Patch-%targetuefisecapppar%-failed&& goto FATAL
ECHO.Flash %targetuefisecapppar%... & call write qcedl %targetuefisecapppar% %tmpdir%\bypassunlock_par.bin %chkdev__port__qcedl%
ECHO.Modify gpt_main%targetlun%...
gpttool.exe -p res\%product%\bak\gpt_main%targetlun%.bin -o %tmpdir%\bypassunlock_gpt.bin -f editpar:name:last_parti:type:358740B1-34BD-4E4C-9656-3454F0A8FDD9 1>>%logfile% 2>&1 || ECHOC {%c_e%}Modify gpt_main%targetlun% failed. Take a screenshot and contact the developer in the group.{%c_i%}{\n}&& call log %logger% F Modify-gpt_main%targetlun%&& goto FATAL
gpttool.exe -p %tmpdir%\bypassunlock_gpt.bin             -o %tmpdir%\bypassunlock_gpt.bin -f editpar:name:last_parti:flag:0000000000000000                     1>>%logfile% 2>&1 || ECHOC {%c_e%}Modify gpt_main%targetlun% failed. Take a screenshot and contact the developer in the group.{%c_i%}{\n}&& call log %logger% F Modify-gpt_main%targetlun%&& goto FATAL
ECHO.Flash gpt_main%targetlun%... & call partable writegpt qcedl %storagetype% %targetlun% %tmpdir%\bypassunlock_gpt.bin %chkdev__port__qcedl%
ECHO.Flash gbl program to gpt_main%targetlun% 's last_parti...
gpttool.exe -p %tmpdir%\bypassunlock_gpt.bin -f print:default:#insl:sector:10 -o %tmpdir%\output.txt 1>>%logfile% 2>&1 || goto FATAL
set parstartsec=& set parsizesec=
for /f "tokens=4,5 delims= " %%a in ('type %tmpdir%\output.txt ^| find " last_parti "') do set parstartsec=%%a& set parsizesec=%%b
if "%parsizesec%"=="" goto FATAL
echo.^<?xml version="1.0" ?^>^<data^>^<program filename="gbl_superfastboot.img" physical_partition_number="%targetlun%" label="last_parti" start_sector="%parstartsec%" num_partition_sectors="%parsizesec%" SECTOR_SIZE_IN_BYTES="%secsize%" sparse="false"/^>^</data^>>%tmpdir%\tmp.xml
call write qcedlxml %chkdev__port__qcedl% %storagetype% %framework_workspace%\tool\Other\tawexploit %tmpdir%\tmp.xml
goto BYPASSUNLOCK-DONE
:BYPASSUNLOCK-RECOVER-TAW
if "%storagetype%"=="ufs" (set targetlun=4& set secsize=4096) else (set targetlun=0& set secsize=512)
if "%parlayout:~0,2%"=="ab" ECHO.Check current slot... & call slot qcedl chk
if "%parlayout:~0,2%"=="ab" (set targetuefisecapppar=uefisecapp_%slot__cur%) else (set targetuefisecapppar=uefisecapp)
ECHO.Read back gptmain%targetlun%...
call partable readgpt qcedl %storagetype% %targetlun% gptmain %tmpdir%\bypassunlock_gpt.bin noprompt %chkdev__port__qcedl%
ECHO.Restore gptmain%targetlun% 's last_parti Partition parameters...
gpttool.exe -p %tmpdir%\bypassunlock_gpt.bin -o %tmpdir%\bypassunlock_gpt.bin -f editpar:name:last_parti:type:00000000-0000-0000-0000-000000000000 1>>%logfile% 2>&1 || ECHOC {%c_e%}Modify gpt_main%targetlun% failed. Take a screenshot and contact the developer in the group.{%c_i%}{\n}&& call log %logger% F Modify-gpt_main%targetlun%&& goto FATAL
gpttool.exe -p %tmpdir%\bypassunlock_gpt.bin -o %tmpdir%\bypassunlock_gpt.bin -f editpar:name:last_parti:flag:1000000000000000                     1>>%logfile% 2>&1 || ECHOC {%c_e%}Modify gpt_main%targetlun% failed. Take a screenshot and contact the developer in the group.{%c_i%}{\n}&& call log %logger% F Modify-gpt_main%targetlun%&& goto FATAL
call partable writegpt qcedl %storagetype% %targetlun% %tmpdir%\bypassunlock_gpt.bin %chkdev__port__qcedl%
ECHO.Restore backup %targetuefisecapppar%... & call write qcedl %targetuefisecapppar% res\%product%\bak\%targetuefisecapppar%.img %chkdev__port__qcedl%
ECHO.Clear gbl program...
gpttool.exe -p %tmpdir%\bypassunlock_gpt.bin -f print:default:#insl:sector:10 -o %tmpdir%\output.txt 1>>%logfile% 2>&1 || goto FATAL
set parstartsec=& set parsizesec=
for /f "tokens=4,5 delims= " %%a in ('type %tmpdir%\output.txt ^| find " last_parti "') do set parstartsec=%%a& set parsizesec=%%b
if "%parsizesec%"=="" goto FATAL
echo.^<?xml version="1.0" ?^>^<data^>^<program filename="gbl_superfastboot_empty.img" physical_partition_number="%targetlun%" label="last_parti" start_sector="%parstartsec%" num_partition_sectors="%parsizesec%" SECTOR_SIZE_IN_BYTES="%secsize%" sparse="false"/^>^</data^>>%tmpdir%\tmp.xml
call write qcedlxml %chkdev__port__qcedl% %storagetype% %framework_workspace%\tool\Other\tawexploit %tmpdir%\tmp.xml
goto BYPASSUNLOCK-DONE
:BYPASSUNLOCK-BYPASS-EFISP
ECHO.Flash gbl program... & call write qcedl efisp tool\Other\8e5gbl\gbl_superfastboot.efi %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
goto BYPASSUNLOCK-DONE
:BYPASSUNLOCK-RECOVER-EFISP
ECHO.Clear efisp... & call write qcedl efisp tool\Other\8e5gbl\efisp_empty.img %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
goto BYPASSUNLOCK-DONE
:BYPASSUNLOCK-DONE
if "%unlockbypassfunc%"=="%bypass%" ECHOC {%c_s%}Unlock-free method complete. {%c_i%}This operation does not include rooting or related steps. To flash third-party firmware, use EDL 9008 manually.{%c_i%}{\n}
if "%unlockbypassfunc%"=="%recover%" ECHOC {%c_s%}Unlock-free method removed. {%c_i%}If the device fails to boot afterward, try flashing an EDL 9008 unbrick firmware package.{%c_i%}{\n}
ECHO.Reboot... & call reboot qcedl system
ECHOC {%c_s%}Complete. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:CONVERTVARIANTFLAG
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Change customization
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.-Feature description:
ECHO. This feature converts a standard device into a customized edition, so custom themes can be used.
ECHO. No bootloader unlock is required. The device SN is not changed.
ECHOC {%c_i%} This feature may require{%c_e%}Erase data{%c_i%}, Back up personal data before proceeding.{%c_i%}{\n}
ECHO. The current theme may be overwritten, Back up if needed.
ECHO. Customized themes depend on the official system, Ported or stock-like firmware may not display custom themes.
ECHO. An excessively old system version (such as factory or media packages) may not include custom themes, so it cannot be displayed.
ECHO. This feature is for personal study and research only, Do not profit from this or use it illegally, Otherwise you assume the consequences.
ECHO.
if not exist res\%product%\variantflag.csv ECHOC {%c_e%}%model% does not currently support this feature. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU
if "%product%"=="NX733J" ECHOC {%c_w%}Note: {%c_i%}To convert a nubia Z70 Ultra standard edition to the Starry Sky edition, you also need its dedicated firmware package. Visit yhcres.top and download the EDL 9008 unbrick firmware package marked NX736J.{%c_i%}{\n}& ECHO.
ECHO.Selected device: %model% & ECHO.Select the desired version: & ECHO.
type res\%product%\variantflag.csv | find /v "[variantflag_str]" | find "[" | find /N "]" 1>%tmpdir%\tmp.txt
for /f "tokens=1,3 delims=[]," %%a in (%tmpdir%\tmp.txt) do (ECHO.[%%a] %%b)
ECHO.[A] Return to main menu
ECHO.& call input choice
if "%choice%"=="A" goto MENU
if "%choice%"=="" goto CONVERTVARIANTFLAG
find "[%choice%][" "%tmpdir%\tmp.txt" 1>nul 2>nul || goto CONVERTVARIANTFLAG
ECHO.Loading configuration...
for /f "tokens=2 delims=[]," %%a in ('type %tmpdir%\tmp.txt ^| find "[%choice%]["') do set variantflag_str=%%a
call ztetoolbox confvariantflagpre
ECHOC {%c_h%}Please enter 9008...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Back up current ztecfg...
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
call read qcedl ztecfg res\%product%\bak\ztecfg_%baktime%.img notice %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Files backed up to bin\res\%product%\bak\ztecfg_%baktime%.img.
ECHO.Check ztecfg...
busybox.exe dd if=res\%product%\bak\ztecfg_%baktime%.img bs=1 skip=4320 count=32 2>nul | busybox.exe tr -d \000 1>%tmpdir%\tmp.txt || goto FATAL
set variantflag_str_read=
for /f %%a in (%tmpdir%\tmp.txt) do set variantflag_str_read=%%a
find "[%variantflag_str_read%]" "res\%product%\variantflag.csv" 1>nul 2>nul || call :convertvariantflag-unknownvariantflag
ECHO.Modify ztecfg...
copy /Y res\%product%\bak\ztecfg_%baktime%.img %tmpdir%\ztecfg_new.img 1>>%logfile% 2>&1 || goto FATAL
HexTool.exe %tmpdir%\ztecfg_new.img 4320 32 %variantflag_hex% 1>>%logfile% 2>&1 || goto FATAL
ECHO.Flash ztecfg... & call write qcedl ztecfg %tmpdir%\ztecfg_new.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
ECHOC {%c_s%}Complete. {%c_i%}If the device does not boot, manually enter Recovery and try a factory reset. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU
:convertvariantflag-unknownvariantflag
ECHOC {%c_e%}Unknown variant code: %variantflag_str_read%{%c_i%}{\n}
ECHO.Continuing may be risky. Stop the operation now, Take a screenshot of this page, and contact the developer in the group with details. Hold the power button to boot the phone normally.
ECHOC {%c_h%}Continue anyway, Press any key...{%c_i%}{\n}& pause>nul
goto :eof


:CLEANFRP
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Clear frp partition
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.-Feature description:
ECHO. Addresses app installation problems caused by failing to sign out of the Google account before flashing (requires further testing)
ECHO.
ECHOC {%c_h%}After reading the information above, Press any key to start...{%c_i%}{\n}& pause>nul
ECHOC {%c_h%}Please enter 9008...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Clear frp... & call write qcedl frp tool\Other\frp_empty.img %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Reboot... & call reboot qcedl system
ECHOC {%c_s%}Complete. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:CLEANEFISP
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Clear efisp partition (Remove boot screen text)
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
if not "%blplan%"=="efisp" ECHO.%model% is not applicable to this feature. Press any key to return... & pause>nul & goto MENU
ECHO. [%model%]
ECHO.
ECHO.-Feature description:
ECHO. Small text on the first boot screen indicates efisp indicates the partition program is running, Description efisp contains a program
ECHO. Because most 9008 package is not flashed efisp partition, so this separate feature was added, to use
ECHO. efisp This partition was originally empty, contains no data, Clearing directly restores the original state
ECHO. Erasing with commands may not be effective, This feature flashes an empty partition image, allows complete clearing
ECHO. except the unlock-free method, After normal unlock or relock operations are complete, do not need to be retained efisp program in, Clearing is recommended
ECHO. Clearing means erasing partition contents, not deleting the partition itself
ECHO. 
ECHOC {%c_h%}After reading the information above, Press any key to start...{%c_i%}{\n}& pause>nul
ECHOC {%c_h%}Please enter 9008...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Clear efisp... & call write qcedl efisp tool\Other\8e5gbl\efisp_empty.img %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Reboot... & call reboot qcedl system
ECHOC {%c_s%}Complete. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:8E5CUSTOMIZEDBL
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Snapdragon 8E5 unlock-free method + fingerprint support
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
if not "%blplan%"=="efisp" ECHO.%model% is not applicable to this feature. Press any key to return... & pause>nul & goto MENU
ECHO. [%model%]
ECHO.
ECHO.-Precautions:
ECHO. Flash a special bootloader that boots from efisp rather than the official abl, enabling system modifications without unlocking
ECHO. Based on this method, clearing efisp after using the feature will disable it
ECHO. For devices with a locked bootloader, this allows third-party firmware flashing while locked (including root etc.), using EDL 9008 to flash partitions
ECHO. For devices with an unlocked bootloader, this may restore system fingerprint functionality
ECHO. This feature will not erase data, but backing up important data is still recommended
ECHO. Some verification checks may remain, so unlock-free third-party firmware flashing does not guarantee successful boot
ECHO. If the current system has fixed the efisp vulnerability, this feature will not work
ECHO. To remove the unlock-free program, use the toolbox "Clear efisp partition" feature
ECHO.
ECHOC {%c_h%}After reading the information above, Press any key to start...{%c_i%}{\n}& pause>nul
ECHO.
ECHOC {%c_h%}Please enter 9008...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Flash unlock-free program... & call write qcedl efisp tool\Other\8e5gbl\gbl_superfastboot.efi %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Reboot... & call reboot qcedl system
ECHOC {%c_s%}Complete. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:QCN
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Back up, Restore QCN
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO. [%model%]
ECHO.
ECHO.QCN contains modem, serial number and other information. This feature is equivalent to the QCN functions in QFIL. It requires root permissions.
ECHO.
ECHO.1.Back up QCN   2.Restore QCN   A.Return to main menu
ECHO.
call input choice [1][2][A]
ECHO.
if "%choice%"=="A" goto MENU
if "%choice%"=="1" goto QCN-READ
if "%choice%"=="2" goto QCN-WRITE
:QCN-READ
ECHOC {%c_h%}Boot the device and enable USB debugging...{%c_i%}{\n}& call chkdev system rechk 1
ECHO.Enable modem diagnostic port... & call reboot system qcdiag rechk 1
for /f %%a in ('gettime.exe') do set baktime=%%a
ECHO.Back up QCN to bin\res\%product%\bak\qcnbak_%baktime%.qcn . This takes a while, Please wait patiently... & call read qcdiag %chkdev__port__qcdiag% res\%product%\bak\qcnbak_%baktime%.qcn
goto QCN-DONE
:QCN-WRITE
ECHOC {%c_h%}Select the QCN file to restore...{%c_i%}{\n}& call sel file s %framework_workspace%\res\%product%\bak [qcn]
ECHOC {%c_h%}Boot the device and enable USB debugging...{%c_i%}{\n}& call chkdev system rechk 1
ECHO.Enable modem diagnostic port... & call reboot system qcdiag rechk 1
ECHO.Restore QCN. This takes a while, Please wait patiently... & call write qcdiag %chkdev__port__qcdiag% %sel__file_path%
goto QCN-DONE
:QCN-DONE
ECHOC {%c_s%}Complete. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:BAKALL
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Back up all partitions(Back up storage)
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO. [%model%]
ECHO.
ECHO.-Precautions:
ECHO. This feature backs up all device partitions (except userdata and last_parti) and the partition table
ECHO. The backup does not include user data
ECHO. XML is automatically generated after backup and can be flashed with the toolbox "Flash complete firmware via 9008" feature
ECHO. Full partition backups include serial numbers and special partitions such as sensors. Use them only on the original device. Never mix backups between devices. You assume all consequences.
ECHO. A timely full partition backup helps minimize the risk of data loss due to formatting
ECHO.
ECHOC {%c_h%}After reading the information above, Press any key to start...{%c_i%}{\n}& pause>nul
ECHO.
ECHOC {%c_h%}Select a save location...{%c_i%}{\n}& call sel folder s %framework_workspace%\..
ECHOC {%c_h%}Please enter 9008...{%c_i%}{\n}& call chkdev qcedl rechk 1
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
md %sel__folder_path%\ZTEToolBoxParBak_%baktime% 1>nul || ECHOC {%c_e%}Create %sel__folder_path%\ZTEToolBoxParBak_%baktime% failed{%c_i%}{\n}&& goto FATAL
start framework logviewer start %logfile%
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Currently 9008 Read back all partitions... & call ztetoolbox edlreadall %chkdev__port__qcedl% %sel__folder_path%\ZTEToolBoxParBak_%baktime%
ECHO.9008 Full partition readback complete. Reboot the phone... & call reboot qcedl system
call framework logviewer end
ECHOC {%c_s%}Complete. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:SLOT
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.View, Set slot
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO. [%model%]
ECHO.
if "%parlayout%"=="aonly" ECHO.%model% does not require this feature. Press any key to return... & pause>nul & goto MENU
set slot__a_unbootable=& set slot__b_unbootable=
ECHOC {%c_h%}Enter the system on the device, Recovery, Fastboot or 9008 mode...{%c_i%}{\n}& call chkdev all
::if not "%chkdev__mode%"=="system" (if not "%chkdev__mode%"=="recovery" (if not "%chkdev__mode%"=="fastboot" ECHOC {%c_e%}模式错误, 请进入系统, Recovery或Fastboot模式. {%c_h%}按任意键重试...{%c_i%}{\n}& call log %logger% E 模式错误:%chkdev__mode%.应进入系统或Recovery或Fastboot模式& pause>nul & ECHO.重试... & goto SLOT))
if "%chkdev__mode%"=="qcedl" ECHO.Send programmer... & call write qcedlsendfh %chkdev__port% %framework_workspace%\res\%product%\devprg %storagetype%
ECHO.Check slot... & call slot %chkdev__mode% chk
ECHO.
    ECHOC {%c_i%}Current slot: %slot__cur%{%c_i%}
    if "%slot__cur_unbootable%"=="yes" ECHOC {%c_e%}(unbootable){%c_i%}
    ECHOC {%c_i%}   {%c_i%}
    ECHOC {%c_i%}Other slot: %slot__cur_oth%{%c_i%}
    if "%slot__cur_unbootable%"=="yes" ECHOC {%c_e%}(unbootable){%c_i%}
    ECHOC {%c_i%}{\n}
ECHO.
ECHO.A.Activate a slot   B.Activate b slot   C.Return to main menu
ECHO.
call input choice [A][B]#[C]
if "%choice%"=="A" set target=a
if "%choice%"=="B" set target=b
if "%choice%"=="C" goto MENU
ECHO.Setting slot to %target% ... & call slot %chkdev__mode% set %target%
if "%chkdev__mode%"=="qcedl" call reboot qcedl qcedl
goto SLOT


:FLASHREC
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Flash Recovery(TWRP)
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO. [%model%]  Partition layout: %parlayout%
ECHO.
ECHO.-Precautions:
ECHO. This feature requires an unlocked bootloader
if not "%parlayout%"=="ab" ECHO. The stock boot image may restore stock recovery at startup. Rooting beforehand can prevent this.
ECHO.
ECHO.1.Flash   2.Temporary Fastboot boot   3.Inject TWRP into boot file (for devices without recovery partition)
ECHO.A.Download TWRP   B.Return to main menu
ECHO.
call input choice #[1][2][3][A][B]
if "%choice%"=="1" set func=flash
if "%choice%"=="2" set func=boot
if "%choice%"=="3" set func=recinst
if "%choice%"=="A" call open common https://yhcres.top/ & call open common https://twrp.me/Devices/ & goto FLASHREC
if "%choice%"=="B" goto MENU
ECHO.
goto FLASHREC-%func%
:FLASHREC-RECINST
if not "%parlayout%"=="ab" ECHO.%model% does not require this feature. Press any key to return... & pause>nul & goto FLASHREC
ECHOC {%c_h%}Select TWRP image file...{%c_i%}{\n}& call sel file s %framework_workspace%\.. [img]
set recpath=%sel__file_path%
ECHOC {%c_h%}Select boot image file...{%c_i%}{\n}& call sel file s %framework_workspace%\.. [img]
set bootpath=%sel__file_path%
ECHOC {%c_h%}Select new boot File save location...{%c_i%}{\n}& call sel folder s %framework_workspace%\..
ECHO.Inject recovery... & call imgkit recinst %bootpath% %sel__folder_path%\boot_new.img %recpath%
ECHO.New boot located at %sel__folder_path%\boot_new.img.
goto FLASHREC-DONE
:FLASHREC-BOOT
ECHOC {%c_h%}Select TWRP image file...{%c_i%}{\n}& call sel file s %framework_workspace%\.. [img]
ECHOC {%c_h%}Please enter Fastboot...{%c_i%}{\n}& call chkdev fastboot
ECHO.Boot temporarily... & call write fastbootboot %sel__file_path%
goto FLASHREC-DONE
:FLASHREC-FLASH
ECHOC {%c_h%}Select TWRP image file...{%c_i%}{\n}& call sel file s %framework_workspace%\.. [img]
ECHOC {%c_h%}Boot the device and enable USB debugging...{%c_i%}{\n}& call chkdev system rechk 1
if not "%parlayout%"=="aonly" ECHO.Read slot information... & call slot system chk
ECHO.Current slot: %slot__cur%
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
goto FLASHREC-FLASH-%parlayout%
:FLASHREC-FLASH-AONLY
ECHO.Back up current recovery...
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
call read qcedl recovery res\%product%\bak\recovery_%baktime%.img notice %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Files backed up to bin\res\%product%\bak\recovery_%baktime%.img.
ECHO.Flash recovery... & call write qcedl recovery %sel__file_path%
goto FLASHREC-FLASH-DONE
:FLASHREC-FLASH-AB_REC
ECHO.Back up current recovery_%slot__cur%...
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
call read qcedl recovery_%slot__cur% res\%product%\bak\recovery_%slot__cur%_%baktime%.img notice %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Files backed up to bin\res\%product%\bak\recovery_%slot__cur%_%baktime%.img.
ECHO.Flash recovery_%slot__cur%... & call write qcedl recovery_%slot__cur% %sel__file_path%
goto FLASHREC-FLASH-DONE
:FLASHREC-FLASH-AB
ECHO.Back up current boot_%slot__cur%...
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
call read qcedl boot_%slot__cur% res\%product%\bak\boot_%slot__cur%_%baktime%.img notice %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Files backed up to bin\res\%product%\bak\boot_%slot__cur%_%baktime%.img.
ECHO.Inject recovery... & call imgkit recinst %framework_workspace%\res\%product%\bak\boot_%slot__cur%_%baktime%.img %tmpdir%\boot_rec.img %sel__file_path% noprompt
ECHO.Flash boot_%slot__cur%... & call write qcedl boot_%slot__cur% %tmpdir%\boot_rec.img
goto FLASHREC-FLASH-DONE
:FLASHREC-FLASH-DONE
ECHO.
ECHO.1.Reboot into Recovery   2.Do not reboot
call input choice #[1][2]
if "%choice%"=="1" ECHO.Reboot into Recovery... & call reboot qcedl recovery
goto FLASHREC-DONE
:FLASHREC-DONE
ECHO. & ECHOC {%c_s%}Complete. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto FLASHREC


:NUBIAUNLOCK
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.nubia temporary unlock
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
if not "%product:~0,2%"=="NX" ECHO.%model% does not require this feature. Press any key to return... & pause>nul & goto MENU
ECHOC {%c_h%}Please enter Fastboot...{%c_i%}{\n}& call chkdev fastboot
ECHO.fastboot.exe oem nubia_unlock NUBIA_%product% & ECHO.
fastboot.exe oem nubia_unlock NUBIA_%product%
ECHO. & ECHO.Complete. Press any key to return... & pause>nul & goto MENU


:READPAR
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Read back any partition
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Available in the system (requires root), TWRP or EDL 9008
ECHO.Enter exit Return to main menu
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHOC {%c_h%}Select a save location for readback files...{%c_i%}{\n}& call sel folder s %framework_workspace%\..
ECHO.
:READPAR-1
ECHOC {%c_i%}=--------------------------------------------------------------------={%c_i%}{\n}
if not "%parname%"=="" ECHO.Previous: %parname%
ECHOC {%c_h%}Partition name: {%c_i%}& set /p parname=
if "%parname%"=="" goto READPAR-1
if "%parname%"=="exit" goto MENU
:READPAR-2
call chkdev all
ECHO.Reading back... & call read %chkdev__mode% %parname% %sel__folder_path%\%parname%.img notice %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%chkdev__mode%"=="qcedl" call reboot qcedl qcedl
ECHOC {%c_s%}Readback complete{%c_i%}{\n}& goto READPAR-1


:WRITEPAR
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Flash any partition
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Available in the system (requires root), TWRP, Fastboot or EDL 9008
ECHO.Enter exit Return to main menu
ECHO.
:WRITEPAR-1
ECHOC {%c_i%}=--------------------------------------------------------------------={%c_i%}{\n}
if not "%parname%"=="" ECHO.Previous: %parname%
ECHOC {%c_h%}Partition name: {%c_i%}& set /p parname=
if "%parname%"=="" goto WRITEPAR-1
if "%parname%"=="exit" goto MENU
if "%imgfolder%"=="" set imgfolder=%framework_workspace%\..
ECHOC {%c_h%}Select %parname% Partition file...{%c_i%}{\n}& call sel file s %imgfolder%
set imgfolder=%sel__file_folder%
:WRITEPAR-2
call chkdev all
ECHO.Flashing... & call write %chkdev__mode% %parname% %sel__file_path% %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%chkdev__mode%"=="qcedl" call reboot qcedl qcedl
ECHOC {%c_s%}Flashing complete{%c_i%}{\n}& goto WRITEPAR-1


:EDLFLASHFULL
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Flash complete firmware via EDL 9008
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO. [%model%]  Partition layout: %parlayout%   Storage type: %storagetype%
ECHO.
if not exist %framework_workspace%\res\%product%\devprg\qsahara_device_programmer.xml ECHO.Notice: This feature is no longer maintained. The more complete [GeekFlashTool] graphical utility is recommended for EDL 9008 firmware recovery. & ECHO.Download link: gitee.com/geekflashtool & ECHO.
ECHO.-Precautions
ECHO. This feature is equivalent to QFIL 's 9008 feature
ECHO. Extract the EDL 9008 firmware package before use
ECHO. Before flashing, back up all personal data on the device
ECHO. Before flashing, disable Find My Device, remove fingerprints, remove the screen lock password, sign out of accounts
ECHO. If flashing an official EDL 9008 package fails, try deleting the zero-size userdata.img in that package, then reopen the tool and retry
ECHO. If it fails to boot after flashing, Try a factory reset
ECHO.
ECHOC {%c_h%}Press any key to start...{%c_i%}{\n}& pause>nul
ECHO.
set alreadypreedl=n
:EDLFLASHFULL-1
ECHOC {%c_h%}Select the folder containing the EDL 9008 partition images and XML files...{%c_i%}{\n}& call sel folder s %framework_workspace%\..
if "%alreadypreedl%"=="y" goto EDLFLASHFULL-3
set fhpath=%framework_workspace%\res\%product%\devprg
if not exist %framework_workspace%\res\%product%\devprg ECHOC {%c_h%}Select programmer file...{%c_i%}{\n}& call sel file s %sel__folder_path% [elf][mbn]
if not exist %framework_workspace%\res\%product%\devprg set fhpath=%sel__file_path%
ECHOC {%c_h%}Please enter 9008. If the previous flash failed, Close the script, Re-enter 9008, then restart the flashing process...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %fhpath% %storagetype%
set alreadypreedl=y
:EDLFLASHFULL-3
ECHO.Check files...
goto EDLFLASHFULL-%storagetype%
:EDLFLASHFULL-UFS
    if exist %sel__folder_path%\rawprogram0.xml (set xmls=rawprogram0.xml) else (goto EDLFLASHFULL-FILENOTFOUND)
    if exist %sel__folder_path%\patch0.xml set xmls=%xmls%/patch0.xml
    if exist %sel__folder_path%\rawprogram1.xml (set xmls=%xmls%/rawprogram1.xml) else (goto EDLFLASHFULL-FILENOTFOUND)
    if exist %sel__folder_path%\patch1.xml set xmls=%xmls%/patch1.xml
    if exist %sel__folder_path%\rawprogram2.xml (set xmls=%xmls%/rawprogram2.xml) else (goto EDLFLASHFULL-FILENOTFOUND)
    if exist %sel__folder_path%\patch2.xml set xmls=%xmls%/patch2.xml
    if exist %sel__folder_path%\rawprogram3.xml (set xmls=%xmls%/rawprogram3.xml) else (goto EDLFLASHFULL-FILENOTFOUND)
    if exist %sel__folder_path%\patch3.xml set xmls=%xmls%/patch3.xml
    if exist %sel__folder_path%\rawprogram4.xml (set xmls=%xmls%/rawprogram4.xml) else (goto EDLFLASHFULL-FILENOTFOUND)
    if exist %sel__folder_path%\patch4.xml set xmls=%xmls%/patch4.xml
    if exist %sel__folder_path%\rawprogram5.xml (set xmls=%xmls%/rawprogram5.xml) else (goto EDLFLASHFULL-FILENOTFOUND)
    if exist %sel__folder_path%\patch5.xml set xmls=%xmls%/patch5.xml
goto EDLFLASHFULL-2
:EDLFLASHFULL-EMMC
    if not exist %sel__folder_path%\rawprogram0.xml goto EDLFLASHFULL-FILENOTFOUND
    set xmls=rawprogram0.xml
    if exist %sel__folder_path%\patch0.xml set xmls=%xmls%/patch0.xml
goto EDLFLASHFULL-2
:EDLFLASHFULL-2
ECHO.will use the following xml: & ECHOC {%c_we%}%xmls%{%c_i%}{\n}
start framework logviewer start %logfile%
ECHO.Start 9008 Flash firmware... & call write qcedlxml %chkdev__port__qcedl% %storagetype% %sel__folder_path% %xmls%
ECHO.setbootablestoragedrive... & call ztetoolbox edlsetbootablestoragedrive %chkdev__port__qcedl% %storagetype%
ECHO.Complete.
call framework logviewer end
ECHO.
ECHO.1.Reboot to system(Default)   2.Erase data and boot
call input choice #[1][2]
ECHO.
if "%choice%"=="2" ECHO.Flash misc... & call write qcedl misc tool\Android\misc_wipedata.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
ECHO.
ECHOC {%c_s%}All operations complete. {%c_i%}If the device fails to boot or the system is abnormal, try entering stock Recovery and manually erasing data. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU
:EDLFLASHFULL-FILENOTFOUND
ECHOC {%c_e%}The selected folder is missing required files(For example rawprogram0.xml). Check that the correct folder was selected. {%c_h%}Keep the device connection stable, and press any key to select again...{%c_i%}{\n}& pause>nul & goto EDLFLASHFULL-1


:ROOT-REC
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Root boot failure recovery
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO. [%model%]   Recovery method: Restore %bootpar%
ECHO.
ECHO.-Precautions
ECHO. This feature restores the automatically backed-up %bootpar% image if the device fails to boot after rooting with this toolbox.
if "%parlayout:~0,2%"=="ab" ECHO. The backup file will be flashed to both A/B slots.
ECHO.
ECHOC {%c_h%}Press any key to start...{%c_i%}{\n}& pause>nul
ECHO.
ECHOC {%c_h%}Select the %bootpar% backup file to restore...{%c_i%}{\n}& call sel file s %framework_workspace%\res\%product%\bak [img]
ECHOC {%c_h%}Enter manually 9008...{%c_i%}{\n}& call chkdev qcedl rechk 1
if "%parlayout:~0,2%"=="ab" (
    ECHO.Flash %bootpar%_a... & call write qcedl %bootpar%_a %sel__file_path% %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
    ECHO.Flash %bootpar%_b... & call write qcedl %bootpar%_b %sel__file_path% %chkdev__port__qcedl%)
if not "%parlayout:~0,2%"=="ab" ECHO.Flash %bootpar%... & call write qcedl %bootpar% %sel__file_path% %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Reboot... & call reboot qcedl system
ECHO.
ECHOC {%c_s%}All operations complete. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:ROOT
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Get Root
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO. [%model%]   Root method: Magisk Patch %bootpar%
ECHO.
ECHO.-Precautions
ECHO. Unlock the bootloader before rooting
ECHO. This feature currently supports only Magisk Patch
ECHO. This feature does not erase data, regardless of system version
ECHO. Use caution if already rooted, as conflicting Magisk versions may prevent booting
ECHO. To flash another version of Magisk, first restore the official %bootpar% partition
ECHO. If the device fails to boot after rooting, use the root boot failure recovery feature
ECHO.
ECHO.
ECHO.1.[Recommended] Use the toolbox's built-in Magisk Patch
ECHO.A.Custom selection Magisk Patch
ECHO.B.Common questions when installing Magisk for the first time
ECHO.C.Return to main menu
ECHO.
call input choice #[1][A][B][C]
ECHO.
if "%choice%"=="1" set zippath=..\Magisk29.0.apk
if "%choice%"=="A" ECHOC {%c_h%}Select Magisk recovery update package or apk...{%c_i%}{\n}& call sel file s %framework_workspace%\.. [zip][apk]
if "%choice%"=="A" set zippath=%sel__file_path%
if "%choice%"=="B" call open pic pic\magiskqa.jpg & goto ROOT
if "%choice%"=="C" goto MENU
ECHOC {%c_h%}Boot the device and connect it to the computer, and enable USB debugging...{%c_i%}{\n}& call chkdev system rechk 1
start framework logviewer start %logfile%
ECHO.Read device information...
call info adb
call ztetoolbox chkproduct %info__adb__product%
if "%parlayout:~0,2%"=="ab" call slot system chk
if "%parlayout:~0,2%"=="ab" (set targetpar=%bootpar%_%slot__cur%) else (set targetpar=%bootpar%)
ECHOC {%c_we%}Device codename: %info__adb__product%{%c_i%}{\n}
ECHOC {%c_we%}Android version: %info__adb__androidver%{%c_i%}{\n}
ECHOC {%c_we%}Target partition: %targetpar%{%c_i%}{\n}
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
ECHO.Back up %targetpar%...
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
call read qcedl %targetpar% res\%product%\bak\%targetpar%_%baktime%.img notice %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
ECHO.Files backed up to bin\res\%product%\bak.
ECHO.Magisk Patch... & call imgkit magiskpatch %framework_workspace%\res\%product%\bak\%targetpar%_%baktime%.img %tmpdir%\boot_patched.img %zippath% noprompt
ECHO.Flash %targetpar%... & call write qcedl %targetpar% %tmpdir%\boot_patched.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
call framework logviewer end
ECHO.
ECHOC {%c_s%}All operations complete. {%c_h%}After boot, manually install
if "%zippath%"=="..\Magisk29.0.apk" (ECHOC {%c_h%}in the toolbox folder Magisk29.0.apk. ) else (ECHOC {%c_h%}suitable Magisk APP. )
ECHOC {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:LOCKBL
set lockbl_chk=n
set lockbl_autoerase=n
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Relock BL
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
if "%blplan%"=="n" ECHO.%model% does not currently support bootloader relocking. Press any key to return... & pause>nul & goto MENU
if "%blplan%"=="special__P636A01" ECHO.%model% does not currently support bootloader relocking. Press any key to return... & pause>nul & goto MENU
ECHO. [%model%]   Relock method: %blplan%
ECHO.
if "%blplan%"=="avb" (
    set avbexploit_uefisource=
    call res\%product%\avbexploit_uefisource.bat)
if "%blplan%"=="avb" (
    if not exist res\%product%\abl_unlock.elf goto FATAL
    if not exist tool\Other\avbexploit\%avbexploit_uefisource%\uefi_unlock_%cpu%.img goto FATAL
    set unlockbl_avb_uefipath=tool\Other\avbexploit\%avbexploit_uefisource%\uefi_unlock_%cpu%.img
    if "%avbexploit_uefisource%"=="Littlenine" ECHO.%model% does not currently support bootloader relocking. Press any key to return... & pause>nul & goto MENU
)
ECHO.-Relocking the bootloader may have the following consequences:
ECHO. All data will be formatted
ECHO. Cannot boot
ECHO. ...
ECHO.
ECHO.-Preparations required before relocking the bootloader (all are required):
ECHO. restore the system completely to official firmware
ECHO. Install flashing drivers
ECHO. ensure a stable USB cable connection
ECHO. remove the screen lock password, disable Find My Device, Sign out of the official and Google accounts
ECHO. Back up all personal data outside the device
ECHO. Close all other flashing-related PC software including phone tools
ECHO. Know how to enter EDL 9008 mode
ECHO.
ECHO.-Relocking the bootloader is very dangerous. It is not recommended under any circumstances. Relocking is voluntary and you assume all consequences.
ECHO.
ECHO.
ECHOC {%c_h%}After reading the information above, Press any key to start locking...{%c_i%}{\n}& pause>nul
ECHO.
:LOCKBL-1
ECHOC {%c_h%}Boot the device and connect it to the computer, and enable USB debugging...{%c_i%}{\n}& call chkdev all rechk 1
if "%chkdev__mode%"=="system" goto LOCKBL-2
if "%blplan%"=="direct" (if not "%chkdev__mode%"=="fastboot" ECHOC {%c_e%}Incorrect device mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& pause>nul & goto LOCKBL-1)
if "%blplan%"=="flashabl" (if not "%chkdev__mode%"=="qcedl" ECHOC {%c_e%}Incorrect device mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& pause>nul & goto LOCKBL-1)
if "%blplan%"=="efisp" (if not "%chkdev__mode%"=="qcedl" ECHOC {%c_e%}Incorrect device mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& pause>nul & goto UNLOCKBL-1)
if "%blplan%"=="special__ailsa_ii" (if not "%chkdev__mode%"=="qcedl" ECHOC {%c_e%}Incorrect device mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& pause>nul & goto LOCKBL-1)
ECHOC {%c_w%}Starting from %chkdev__mode% is not recommended. In %chkdev__mode%, the tool cannot obtain accurate device information. Boot the device manually, connect it to the computer, enable USB debugging, then press Enter to continue.{%c_i%}{\n}
ECHO.1.[Recommended] Start from system   2.Start from %chkdev__mode%
call input choice #[1][2]
if "%choice%"=="1" goto LOCKBL-1
if "%parlayout:~0,2%"=="ab" set slot__cur=unknown
goto LOCKBL-%blplan%-START
goto FATAL
:LOCKBL-2
ECHO.Read device information...
call info adb
call ztetoolbox chkproduct %info__adb__product%
if "%parlayout:~0,2%"=="ab" call slot system chk
ECHOC {%c_we%}Device codename: %info__adb__product%{%c_i%}{\n}
ECHOC {%c_we%}Android version: %info__adb__androidver%{%c_i%}{\n}
if "%parlayout:~0,2%"=="ab" ECHOC {%c_we%}Current slot: %slot__cur%{%c_i%}{\n}
goto LOCKBL-%blplan%
goto FATAL
:LOCKBL-AVB
if "%presskeytoedl%"=="y" (goto LOCKBL-AVB-PRESSKEYTOEDL) else (goto LOCKBL-AVB-CMDTOEDL)
:LOCKBL-AVB-PRESSKEYTOEDL
ECHOC {%c_h%}Now hold both volume buttons on the device, Do not release the buttons, then press any key on the computer to continue. Do not release them until prompted by the script...{%c_i%}{\n}& pause>nul
ECHO.Reboot... & adb.exe reboot 1>>%logfile% 2>&1 || ECHOC {%c_e%}Reboot failed. Keep the device connection stable. {%c_h%}Press any key to retry...{%c_i%}{\n}&& pause>nul && goto LOCKBL
ECHO.Note: The screen should now be completely black. Any display activity means failure, If the screen lights up, disconnect the USB cable immediately, Close the script, try again.
ECHOC {%c_h%}Keep both volume buttons held...{%c_i%}{\n}
call chkdev qcedl rechk 1
ECHOC {%c_h%}You may now release the buttons{%c_i%}{\n}
goto LOCKBL-AVB-START
:LOCKBL-AVB-CMDTOEDL
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
goto LOCKBL-AVB-START
:LOCKBL-AVB-START
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%parlayout:~0,2%"=="ab" (if "%slot__cur%"=="unknown" ECHO.Check current slot... & call slot qcedl chk)
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
if "%blplan_frp%"=="y" ECHO.Back up frp... & call read qcedl frp res\%product%\bak\frp_%baktime%.img notice %chkdev__port__qcedl%
if "%storagetype%"=="ufs" (set targetlun=4) else (set targetlun=0)
if "%parlayout:~0,2%"=="ab" (set targetablpar=abl_%slot__cur%& set targetbootpar=boot_%slot__cur%& set targetvbmetapar=vbmeta_a& set targetpvmfwpar=pvmfw_%slot__cur%) else (set targetablpar=abl& set targetbootpar=boot& set targetvbmetapar=vbmeta& set targetpvmfwpar=pvmfw)
ECHO.Back up gpt_main%targetlun%...
call partable readgpt qcedl %storagetype% %targetlun% gptmain res\%product%\bak\gpt_main%targetlun%.bin noprompt %chkdev__port__qcedl%
copy /Y res\%product%\bak\gpt_main%targetlun%.bin res\%product%\bak\gpt_main%targetlun%_%baktime%.bin 1>>%logfile% 2>&1 || goto FATAL
ECHO.Back up %targetablpar%...
call read qcedl %targetablpar% res\%product%\bak\%targetablpar%.img noprompt %chkdev__port__qcedl%
copy /Y res\%product%\bak\%targetablpar%.img res\%product%\bak\%targetablpar%_%baktime%.img 1>>%logfile% 2>&1 || goto FATAL
ECHO.Back up %targetbootpar%...
call read qcedl %targetbootpar% res\%product%\bak\%targetbootpar%.img noprompt %chkdev__port__qcedl%
copy /Y res\%product%\bak\%targetbootpar%.img res\%product%\bak\%targetbootpar%_%baktime%.img 1>>%logfile% 2>&1 || goto FATAL
ECHO.Files backed up to bin\res\%product%\bak.
ECHO.Modify gpt_main%targetlun%...
copy /Y res\%product%\bak\gpt_main%targetlun%.bin %tmpdir%\tmp.bin 1>>%logfile% 2>&1 || goto FATAL
gpttool.exe -p %tmpdir%\tmp.bin -f rmpar:name:%targetvbmetapar% 1>>%logfile% 2>&1 || goto FATAL
gpttool.exe -p %tmpdir%\tmp.bin -f rmpar:name:%targetpvmfwpar%  1>>%logfile% 2>&1 || ECHOC {%c_we%}not deleted %targetpvmfwpar% partition...{%c_i%}{\n}&& call log %logger% W not-deleted-%targetpvmfwpar%-partition
ECHO.Flash gpt_main%targetlun%... & call partable writegpt qcedl %storagetype% %targetlun% %tmpdir%\tmp.bin %chkdev__port__qcedl%
ECHO.Flash older abl... & call write qcedl %targetablpar% res\%product%\abl_unlock.elf %chkdev__port__qcedl%
ECHO.Flash unlock uefi... & call write qcedl %targetbootpar% %unlockbl_avb_uefipath% %chkdev__port__qcedl%
if "%blplan_frp%"=="y" ECHO.Flash unlock frp... & call write qcedl frp tool\Android\frp_unlock.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
if "%avbexploit_uefisource%"=="anonymous1" goto LOCKBL-AVB-FBLOCK
goto FATAL
:LOCKBL-AVB-FBLOCK
ECHO.The device will enter Fastboot. If it does not enter automatically, Enter manually. After entering, manually select Check Fastboot connection. whether the connection is detected or not, Do not close the script, Follow the prompts to continue.
:LOCKBL-AVB-FBLOCK-1
ECHO.1.Check Fastboot connection   2.Still not detected after repeated checks   3.View what is Fastboot
call input choice #[1][2][3]
if "%choice%"=="2" ECHOC {%c_e%}Relock failed. Please report this in the discussion group.{%c_i%}{\n}& goto LOCKBL-AVB-RESTORE
if "%choice%"=="3" call open pic pic\fastboot.jpg & goto LOCKBL-AVB-FBLOCK-1
fastboot.exe devices -l 2>&1 | find "fastboot" 1>nul 2>nul || ECHOC {%c_e%}Device not connected. {%c_i%}Check Device Manager, Try reconnecting the device and check driver installation.{%c_i%}{\n}&& goto LOCKBL-AVB-FBLOCK-1
call chkdev fastboot
ECHO.Read device information... & call info fastboot
if "%info__fastboot__unlocked%"=="no" ECHOC {%c_s%}Your device is locked. {%c_i%}{\n}& set lockbl_chk=y& goto LOCKBL-AVB-RESTORE
ECHO.Executing the lock command. If the device displays a confirmation prompt, use the volume keys to select "LOCK THE BOOTLOADER"(If the text is unclear, select the lower option), then confirm with the power button. The device will automatically reboot after confirmation. Whether it boots normally or not, do not close the script; follow the prompts.
fastboot.exe flashing lock 1>>%logfile% 2>&1 || ECHOC {%c_e%}Lock command failed. Please check the log.{%c_i%}{\n}
:LOCKBL-AVB-FBLOCK-2
ECHO.1.I confirmed the lock   2.I did not see a lock confirmation prompt
call input choice [1][2]
if "%choice%"=="1" set lockbl_autoerase=y
if "%choice%"=="2" ECHOC {%c_e%}Relock failed. Please report it in the discussion group later.{%c_i%}{\n}
goto LOCKBL-AVB-RESTORE
:LOCKBL-AVB-RESTORE
ECHOC {%c_w%}Created by Coolapk@Mouzei. Free forever, not for sale.{%c_i%}{\n}
ECHOC {%c_i%}The device is currently in an abnormal state. The tool will now recover it. Do not close the script; follow the prompts or you assume the consequences. {%c_h%}Do not wait for boot. Whether the device can boot or not, manually enter EDL 9008 now (if unsure, see "How to enter the various modes" document in the toolbox folder)...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%blplan_frp%"=="y" ECHO.Restore frp... & call write qcedl frp res\%product%\bak\frp_%baktime%.img %chkdev__port__qcedl%
ECHO.Restore gpt_main%targetlun%... & call partable writegpt qcedl %storagetype% %targetlun% res\%product%\bak\gpt_main%targetlun%.bin %chkdev__port__qcedl%
ECHO.Restore %targetablpar%... & call write qcedl %targetablpar% res\%product%\bak\%targetablpar%.img %chkdev__port__qcedl%
ECHO.Restore %targetbootpar%... & call write qcedl %targetbootpar% res\%product%\bak\%targetbootpar%.img %chkdev__port__qcedl%
if "%parlayout:~0,2%"=="ab" ECHO.Activate %slot__cur% slot... & call slot qcedl set %slot__cur%
if "%lockbl_autoerase%"=="y" ECHO.Set automatic factory reset... & call write qcedl misc tool\Android\misc_wipedata.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
goto LOCKBL-DONE
:LOCKBL-EFISP
if "%presskeytoedl%"=="y" (goto LOCKBL-EFISP-PRESSKEYTOEDL) else (goto LOCKBL-EFISP-CMDTOEDL)
:LOCKBL-EFISP-PRESSKEYTOEDL
ECHOC {%c_h%}Now hold both volume buttons on the device, Do not release the buttons, then press any key on the computer to continue. Do not release them until prompted by the script...{%c_i%}{\n}& pause>nul
ECHO.Reboot... & adb.exe reboot 1>>%logfile% 2>&1 || ECHOC {%c_e%}Reboot failed. Keep the device connection stable. {%c_h%}Press any key to retry...{%c_i%}{\n}&& pause>nul && goto LOCKBL
ECHO.Note: The screen should now be completely black. Any display activity means failure, If the screen lights up, disconnect the USB cable immediately, Close the script, try again.
ECHOC {%c_h%}Keep both volume buttons held...{%c_i%}{\n}
call chkdev qcedl rechk 1
ECHOC {%c_h%}You may now release the buttons{%c_i%}{\n}
goto LOCKBL-EFISP-START
:LOCKBL-EFISP-CMDTOEDL
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
goto LOCKBL-EFISP-START
:LOCKBL-EFISP-START
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%parlayout:~0,2%"=="ab" (if "%slot__cur%"=="unknown" ECHO.Check current slot... & call slot qcedl chk)
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
::if "%blplan_frp%"=="y" ECHO.备份frp... & call read qcedl frp res\%product%\bak\frp_%baktime%.img notice %chkdev__port__qcedl%
ECHO.Back up abl_%slot__cur%... & call read qcedl abl_%slot__cur% res\%product%\bak\abl_%slot__cur%_%baktime%.img notice %chkdev__port__qcedl%
ECHO.Back up efisp... & call read qcedl efisp res\%product%\bak\efisp_%baktime%.img notice %chkdev__port__qcedl%
ECHO.Files backed up to bin\res\%product%\bak.
ECHO.Flash older abl... & call write qcedl abl_%slot__cur% res\%product%\abl_unlock.elf %chkdev__port__qcedl%
ECHO.Flash relock program... & call write qcedl efisp tool\Other\8e5gbl\gbl_lock.efi %chkdev__port__qcedl%
::if "%blplan_frp%"=="y" ECHO.刷入解锁frp... & call write qcedl frp tool\Android\frp_unlock.img %chkdev__port__qcedl%
ECHO.Reboot(If failure is reported, select option 2)... & call reboot qcedl system
ECHO.No yellow unlock warning appears after boot, indicates successful relocking. otherwise report it in the discussion group. Wait 5 seconds... & TIMEOUT /T 5 /NOBREAK>nul
set unlockbl_autoerase=y
ECHOC {%c_w%}Created by Coolapk@Mouzei. Free forever, not for sale.{%c_i%}{\n}
ECHOC {%c_i%}The device is currently in an abnormal state. The tool will now recover it. Do not close the script; follow the prompts or you assume the consequences. {%c_h%}Do not wait for boot. Whether the device can boot or not, manually enter EDL 9008 now (if unsure, see "How to enter the various modes" document in the toolbox folder)...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
::if "%blplan_frp%"=="y" ECHO.恢复frp... & call write qcedl frp res\%product%\bak\frp_%baktime%.img %chkdev__port__qcedl%
ECHO.Restore abl_%slot__cur%... & call write qcedl abl_%slot__cur% res\%product%\bak\abl_%slot__cur%_%baktime%.img %chkdev__port__qcedl%
ECHO.Clear efisp... & call write qcedl efisp tool\Other\8e5gbl\efisp_empty.img %chkdev__port__qcedl%
if "%unlockbl_autoerase%"=="y" ECHO.Set automatic factory reset... & call write qcedl misc tool\Android\misc_wipedata.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
goto LOCKBL-DONE
:LOCKBL-special__ailsa_ii
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
goto LOCKBL-special__ailsa_ii-START
:LOCKBL-special__ailsa_ii-START
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
ECHO.Back up aboot... & call read qcedl aboot res\%product%\bak\aboot_%baktime%.mbn notice %chkdev__port__qcedl%
ECHO.Back up fbop...  & call read qcedl fbop  res\%product%\bak\fbop_%baktime%.img  notice %chkdev__port__qcedl%
::ECHO.备份frp...   & call read qcedl frp   res\%product%\bak\frp_%baktime%.img   notice %chkdev__port__qcedl%
::ECHO.修补frp开启OEM解锁... & call imgkit patchfrp res\%product%\bak\frp_%baktime%.img %tmpdir%\frp_oemunlockon.img oemunlockon noprompt
ECHO.Flash unlock aboot... & call write qcedl aboot res\%product%\aboot_unlock.mbn %chkdev__port__qcedl%
ECHO.Flash unlock fbop...  & call write qcedl fbop  res\%product%\fbop_unlock.img  %chkdev__port__qcedl%
::ECHO.刷入解锁frp...   & call write qcedl frp   %tmpdir%\frp_oemunlockon.img        %chkdev__port__qcedl%
ECHO.Reboot to system... & call reboot qcedl system
ECHO.The device will automatically reboot. If USB debugging is disabled after boot, enable it. If the device cannot boot, report this in the discussion group.
call chkdev system rechk 1
ECHO.Reboot into Fastboot... & call reboot system fastboot rechk 1
ECHO.Run the lock command...
fastboot.exe oem lock 1>%tmpdir%\output.txt 2>&1 || ECHOC {%c_e%}Lock command failed. Please check the log.{%c_i%}{\n}
type %tmpdir%\output.txt>>%logfile%
find "Device already : locked!" "%tmpdir%\output.txt" 1>nul 2>nul && ECHOC {%c_s%}Your device is locked.{%c_i%}{\n}&& set lockbl_chk=y&& goto LOCKBL-DONE
goto LOCKBL-DONE
:LOCKBL-FLASHABL
if "%presskeytoedl%"=="y" (goto LOCKBL-FLASHABL-PRESSKEYTOEDL) else (goto LOCKBL-FLASHABL-CMDTOEDL)
:LOCKBL-FLASHABL-PRESSKEYTOEDL
ECHOC {%c_h%}Now hold both volume buttons on the device, Do not release the buttons, then press any key on the computer to continue. Do not release them until prompted by the script...{%c_i%}{\n}& pause>nul
ECHO.Reboot... & adb.exe reboot bootloader 1>>%logfile% 2>&1 || ECHOC {%c_e%}Reboot failed. Keep the device connection stable. {%c_h%}Press any key to retry...{%c_i%}{\n}&& pause>nul && goto LOCKBL
ECHO.Note: The screen should now be completely black. Any display activity means failure, If the screen lights up, disconnect the USB cable immediately, Close the script, try again.
ECHOC {%c_h%}Keep both volume buttons held...{%c_i%}{\n}
call chkdev qcedl rechk 1
ECHOC {%c_h%}You may now release the buttons{%c_i%}{\n}
goto LOCKBL-FLASHABL-START
:LOCKBL-FLASHABL-CMDTOEDL
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
goto LOCKBL-FLASHABL-START
:LOCKBL-FLASHABL-START
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
if "%blplan_frp%"=="y" ECHO.Back up frp... & call read qcedl frp res\%product%\bak\frp_%baktime%.img notice %chkdev__port__qcedl%
if not "%parlayout:~0,2%"=="ab" (
    ECHO.Back up abl... & call read qcedl abl res\%product%\bak\abl_%baktime%.elf notice %chkdev__port__qcedl%
    ECHO.Files backed up to bin\res\%product%\bak.
    ECHO.Flash unlock abl... & call write qcedl abl res\%product%\abl_unlock.elf %chkdev__port__qcedl%)
if "%parlayout:~0,2%"=="ab" (if "%slot__cur%"=="unknown" ECHO.Check current slot... & call slot qcedl chk)
if "%parlayout:~0,2%"=="ab" (
    ECHO.Back up abl_%slot__cur%... & call read qcedl abl_%slot__cur% res\%product%\bak\abl_%slot__cur%_%baktime%.elf notice %chkdev__port__qcedl%
    ECHO.Files backed up to bin\res\%product%\bak.
    ECHO.Flash unlock abl_%slot__cur%... & call write qcedl abl_%slot__cur% res\%product%\abl_unlock.elf %chkdev__port__qcedl%)
if "%blplan_frp%"=="y" ECHO.Flash unlock frp... & call write qcedl frp tool\Android\frp_unlock.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
ECHO.The device will enter Fastboot. If it does not enter automatically, Enter manually. After entering, manually select Check Fastboot connection. whether the connection is detected or not, Do not close the script, Follow the prompts to continue.
:LOCKBL-FLASHABL-4
ECHO.1.Check Fastboot connection   2.Still not detected after repeated checks   3.View what is Fastboot
call input choice #[1][2][3]
if "%choice%"=="2" ECHOC {%c_e%}Unlock failed. Please report this in the discussion group.{%c_i%}{\n}& goto LOCKBL-FLASHABL-1
if "%choice%"=="3" call open pic pic\fastboot.jpg & goto LOCKBL-FLASHABL-4
fastboot.exe devices -l 2>&1 | find "fastboot" 1>nul 2>nul || ECHOC {%c_e%}Device not connected. {%c_i%}Check Device Manager, Try reconnecting the device, try another USB cable and port, and check whether drivers are installed.{%c_i%}{\n}&& goto LOCKBL-FLASHABL-4
call chkdev fastboot
ECHO.Read device information... & call info fastboot
if "%info__fastboot__unlocked%"=="no" ECHOC {%c_s%}Your device is locked. {%c_i%}{\n}& set lockbl_chk=y& goto LOCKBL-FLASHABL-1
ECHO.Executing the lock command. If the device displays a confirmation prompt, use the volume keys to select "LOCK THE BOOTLOADER", then confirm with the power button. The device will automatically reboot after confirmation. Whether it boots normally or not, do not close the script; follow the prompts.
fastboot.exe flashing lock 1>>%logfile% 2>&1 || ECHOC {%c_e%}Lock command failed. Please check the log.{%c_i%}{\n}
:LOCKBL-FLASHABL-2
ECHO.1.I confirmed the lock   2.I did not see a lock confirmation prompt
call input choice [1][2]
::if "%choice%"=="3" call open pic pic\lockbl.jpg & goto LOCKBL-FLASHABL-2
if "%choice%"=="1" set lockbl_autoerase=y
if "%choice%"=="2" ECHOC {%c_e%}Relock failed. Please report it in the discussion group later.{%c_i%}{\n}
goto LOCKBL-FLASHABL-1
:LOCKBL-FLASHABL-1
ECHOC {%c_w%}Created by Coolapk@Mouzei. Free forever, not for sale.{%c_i%}{\n}
ECHOC {%c_i%}The device is currently in an abnormal state. The tool will now recover it. Do not close the script; follow the prompts or you assume the consequences. {%c_h%}Do not wait for boot. Whether the device can boot or not, manually enter EDL 9008 now (if unsure, see "How to enter the various modes" in the toolbox folder)...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%blplan_frp%"=="y" ECHO.Restore frp... & call write qcedl frp res\%product%\bak\frp_%baktime%.img %chkdev__port__qcedl%
if not "%parlayout:~0,2%"=="ab" (
    ECHO.Restore abl... & call write qcedl abl res\%product%\bak\abl_%baktime%.elf %chkdev__port__qcedl%)
if "%parlayout:~0,2%"=="ab" (
    ECHO.Restore abl_%slot__cur%... & call write qcedl abl_%slot__cur% res\%product%\bak\abl_%slot__cur%_%baktime%.elf %chkdev__port__qcedl%
    ECHO.Activate %slot__cur% slot... & call slot qcedl set %slot__cur%)
if "%lockbl_autoerase%"=="y" ECHO.Set automatic factory reset... & call write qcedl misc tool\Android\misc_wipedata.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
goto LOCKBL-DONE
:LOCKBL-DIRECT
ECHO.Reboot into fastboot... & call reboot system fastboot rechk 1
:LOCKBL-DIRECT-START
ECHO.Read device information... & call info fastboot
if "%info__fastboot__unlocked%"=="no" ECHOC {%c_s%}Your device is locked. {%c_i%}{\n}& set lockbl_chk=y& goto LOCKBL-DONE
ECHO.Executing the lock command. If the device displays a confirmation prompt, use the volume keys to select "LOCK THE BOOTLOADER", then confirm with the power button. If no prompt appears, locking failed.
fastboot.exe flashing lock 1>>%logfile% 2>&1 || ECHOC {%c_e%}Lock command failed. Please check the log.{%c_i%}{\n}
ECHO.1.I confirmed the lock   2.I did not see a lock confirmation prompt
call input choice [1][2]
if "%choice%"=="2" ECHOC {%c_e%}Relock failed. Please report this in the discussion group.{%c_i%}{\n}
goto LOCKBL-DONE
:LOCKBL-DONE
if "%lockbl_chk%"=="y" goto LOCKBL-DONE-1
::ECHO.
::ECHO.1.检查是否上锁成功
::ECHO.2.我确定已经上锁成功
::call input choice #[1][2]
::ECHO.
::if "%choice%"=="1" goto LOCKBL-1
:LOCKBL-DONE-1
ECHO. & ECHOC {%c_s%}All operations complete. {%c_i%}If the device fails to boot after relocking, enter Recovery and erase all data to factory reset. The first boot after a factory reset takes longer. Please wait patiently. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:UNLOCKBL
set unlockbl_chk=n
set unlockbl_autoerase=n
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Unlock BL
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
if "%blplan%"=="n" ECHO.%model% does not currently support bootloader unlocking. Press any key to return... & pause>nul & goto MENU
if "%blplan%"=="special__P636A01" ECHO.%model% unlock BL this method needs further research. If needed Root and framework, Please in yhcres.top Download modified stock firmware, through 9008 Flash, factory reset and boot the device. & ECHO. & ECHOC {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU
ECHO. [%model%]   Unlock method: %blplan%
ECHO.
if "%blplan%"=="avb" (
    set avbexploit_uefisource=
    call res\%product%\avbexploit_uefisource.bat)
if "%blplan%"=="avb" (
    if not exist res\%product%\abl_unlock.elf goto FATAL
    if not exist tool\Other\avbexploit\%avbexploit_uefisource%\uefi_unlock_%cpu%.img goto FATAL
    set unlockbl_avb_uefipath=tool\Other\avbexploit\%avbexploit_uefisource%\uefi_unlock_%cpu%.img
    if "%avbexploit_uefisource%"=="Littlenine" ECHO.The unlock file for this method comes from Coolapk@Littlenine. Do not misuse& ECHOC {%c_w%}This method currently does not support relocking BL, It cannot be relocked after unlocking, Consider carefully!{%c_i%}{\n}& ECHO.
)
ECHO.-Unlocking the bootloader may have the following consequences:
ECHO. System fingerprint reader unavailable (requires recalibration or bootloader relocking; no ultrasonic in-display fingerprint calibration tool is currently available)
ECHO. TEE damaged
ECHO. All data will be formatted
ECHO. Official system updates unavailable
ECHO. Voided warranty
ECHO. Yellow unlock warning at boot
ECHO. Relocking after unlocking is very dangerous
ECHO. ...
ECHO.
ECHO.-Preparations required before unlocking the bootloader (all are required):
ECHO. Install flashing drivers
ECHO. ensure a stable USB cable connection
if "%product%"=="NX563J" ECHO. in yhcres.top Download V6.28 version 9008 package flashing& ECHO. (Location: Firmware package-nubia-nubia Z17-NubiaUI-9008 Unbrick firmware package)
if "%blplan_frp%"=="n" ECHO. Enable the OEM unlocking option in Developer options
ECHO. remove the screen lock password, disable Find My Device, Sign out of the official and Google accounts
ECHO. Back up all personal data outside the device
ECHO. Close all other flashing-related PC software including phone tools
ECHO. Know how to enter 9008 operation method
ECHO. A full partition backup is recommended before continuing
ECHO.
ECHO.-Follow the prompts strictly, If a problem occurs, do not close it midway, Take a screenshot and report it in the feedback group.
ECHO.
ECHO.
ECHOC {%c_h%}After reading the information above, Press any key to start unlocking...{%c_i%}{\n}& pause>nul
ECHO.
:UNLOCKBL-1
ECHOC {%c_h%}Boot the device and connect it to the computer, and enable USB debugging...{%c_i%}{\n}& call chkdev all rechk 1
if "%chkdev__mode%"=="system" goto UNLOCKBL-2
if "%blplan%"=="direct" (if not "%chkdev__mode%"=="fastboot" ECHOC {%c_e%}Incorrect device mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& pause>nul & goto UNLOCKBL-1)
if "%blplan%"=="flashabl" (if not "%chkdev__mode%"=="qcedl" ECHOC {%c_e%}Incorrect device mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& pause>nul & goto UNLOCKBL-1)
if "%blplan%"=="efisp" (if not "%chkdev__mode%"=="qcedl" ECHOC {%c_e%}Incorrect device mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& pause>nul & goto UNLOCKBL-1)
if "%blplan%"=="avb" (if not "%chkdev__mode%"=="qcedl" ECHOC {%c_e%}Incorrect device mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& pause>nul & goto UNLOCKBL-1)
if "%blplan%"=="special__ailsa_ii" (if not "%chkdev__mode%"=="qcedl" ECHOC {%c_e%}Incorrect device mode. {%c_h%}Press any key to retry...{%c_i%}{\n}& pause>nul & goto UNLOCKBL-1)
ECHOC {%c_w%}Starting from %chkdev__mode% is not recommended. In %chkdev__mode%, the tool cannot obtain accurate device information. Boot the device manually, connect it to the computer, enable USB debugging, then press Enter to continue.{%c_i%}{\n}
ECHO.1.[Recommended] Start from system   2.Start from %chkdev__mode%
call input choice #[1][2]
if "%choice%"=="1" goto UNLOCKBL-1
if "%parlayout:~0,2%"=="ab" set slot__cur=unknown
goto UNLOCKBL-%blplan%-START
goto FATAL
:UNLOCKBL-2
ECHO.Read device information...
call info adb
call ztetoolbox chkproduct %info__adb__product%
if "%parlayout:~0,2%"=="ab" call slot system chk
ECHOC {%c_we%}Device codename: %info__adb__product%{%c_i%}{\n}
ECHOC {%c_we%}Android version: %info__adb__androidver%{%c_i%}{\n}
if "%parlayout:~0,2%"=="ab" ECHOC {%c_we%}Current slot: %slot__cur%{%c_i%}{\n}
goto UNLOCKBL-%blplan%
goto FATAL
:UNLOCKBL-AVB
if "%presskeytoedl%"=="y" (goto UNLOCKBL-AVB-PRESSKEYTOEDL) else (goto UNLOCKBL-AVB-CMDTOEDL)
:UNLOCKBL-AVB-PRESSKEYTOEDL
ECHOC {%c_h%}Now hold both volume buttons on the device, Do not release the buttons, then press any key on the computer to continue. Do not release them until prompted by the script...{%c_i%}{\n}& pause>nul
ECHO.Reboot... & adb.exe reboot 1>>%logfile% 2>&1 || ECHOC {%c_e%}Reboot failed. Keep the device connection stable. {%c_h%}Press any key to retry...{%c_i%}{\n}&& pause>nul && goto UNLOCKBL
ECHO.Note: The screen should now be completely black. Any display activity means failure, If the screen lights up, disconnect the USB cable immediately, Close the script, try again.
ECHOC {%c_h%}Keep both volume buttons held...{%c_i%}{\n}
call chkdev qcedl rechk 1
ECHOC {%c_h%}You may now release the buttons{%c_i%}{\n}
goto UNLOCKBL-AVB-START
:UNLOCKBL-AVB-CMDTOEDL
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
goto UNLOCKBL-AVB-START
:UNLOCKBL-AVB-START
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%parlayout:~0,2%"=="ab" (if "%slot__cur%"=="unknown" ECHO.Check current slot... & call slot qcedl chk)
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
if "%blplan_frp%"=="y" ECHO.Back up frp... & call read qcedl frp res\%product%\bak\frp_%baktime%.img notice %chkdev__port__qcedl%
if "%storagetype%"=="ufs" (set targetlun=4) else (set targetlun=0)
if "%parlayout:~0,2%"=="ab" (set targetablpar=abl_%slot__cur%& set targetbootpar=boot_%slot__cur%& set targetvbmetapar=vbmeta_a& set targetpvmfwpar=pvmfw_%slot__cur%) else (set targetablpar=abl& set targetbootpar=boot& set targetvbmetapar=vbmeta& set targetpvmfwpar=pvmfw)
ECHO.Back up gpt_main%targetlun%...
call partable readgpt qcedl %storagetype% %targetlun% gptmain res\%product%\bak\gpt_main%targetlun%.bin noprompt %chkdev__port__qcedl%
copy /Y res\%product%\bak\gpt_main%targetlun%.bin res\%product%\bak\gpt_main%targetlun%_%baktime%.bin 1>>%logfile% 2>&1 || goto FATAL
ECHO.Back up %targetablpar%...
call read qcedl %targetablpar% res\%product%\bak\%targetablpar%.img noprompt %chkdev__port__qcedl%
copy /Y res\%product%\bak\%targetablpar%.img res\%product%\bak\%targetablpar%_%baktime%.img 1>>%logfile% 2>&1 || goto FATAL
ECHO.Back up %targetbootpar%...
call read qcedl %targetbootpar% res\%product%\bak\%targetbootpar%.img noprompt %chkdev__port__qcedl%
copy /Y res\%product%\bak\%targetbootpar%.img res\%product%\bak\%targetbootpar%_%baktime%.img 1>>%logfile% 2>&1 || goto FATAL
ECHO.Files backed up to bin\res\%product%\bak.
ECHO.Modify gpt_main%targetlun%...
copy /Y res\%product%\bak\gpt_main%targetlun%.bin %tmpdir%\tmp.bin 1>>%logfile% 2>&1 || goto FATAL
gpttool.exe -p %tmpdir%\tmp.bin -f rmpar:name:%targetvbmetapar% 1>>%logfile% 2>&1 || goto FATAL
gpttool.exe -p %tmpdir%\tmp.bin -f rmpar:name:%targetpvmfwpar%  1>>%logfile% 2>&1 || ECHOC {%c_we%}not deleted %targetpvmfwpar% partition...{%c_i%}{\n}&& call log %logger% W not-deleted-%targetpvmfwpar%-partition
ECHO.Flash gpt_main%targetlun%... & call partable writegpt qcedl %storagetype% %targetlun% %tmpdir%\tmp.bin %chkdev__port__qcedl%
ECHO.Flash older abl... & call write qcedl %targetablpar% res\%product%\abl_unlock.elf %chkdev__port__qcedl%
ECHO.Flash unlock uefi... & call write qcedl %targetbootpar% %unlockbl_avb_uefipath% %chkdev__port__qcedl%
if "%blplan_frp%"=="y" ECHO.Flash unlock frp... & call write qcedl frp tool\Android\frp_unlock.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
if "%avbexploit_uefisource%"=="anonymous1" goto UNLOCKBL-AVB-FBUNLOCK
if "%avbexploit_uefisource%"=="Littlenine" goto UNLOCKBL-AVB-AUTOUNLOCK
goto FATAL
:UNLOCKBL-AVB-FBUNLOCK
ECHO.The device will enter Fastboot. If it does not enter automatically, Enter manually. After entering, manually select Check Fastboot connection. whether the connection is detected or not, Do not close the script, Follow the prompts to continue.
:UNLOCKBL-AVB-FBUNLOCK-1
ECHO.1.Check Fastboot connection   2.Still not detected after repeated checks   3.View what is Fastboot
call input choice #[1][2][3]
if "%choice%"=="2" ECHOC {%c_e%}Unlock failed. Please report this in the discussion group.{%c_i%}{\n}& goto UNLOCKBL-AVB-RESTORE
if "%choice%"=="3" call open pic pic\fastboot.jpg & goto UNLOCKBL-AVB-FBUNLOCK-1
fastboot.exe devices -l 2>&1 | find "fastboot" 1>nul 2>nul || ECHOC {%c_e%}Device not connected. {%c_i%}Check Device Manager, Try reconnecting the device, try another USB cable and port, and check whether drivers are installed.{%c_i%}{\n}&& goto UNLOCKBL-AVB-FBUNLOCK-1
call chkdev fastboot
ECHO.Read device information... & call info fastboot
if "%info__fastboot__unlocked%"=="yes" ECHOC {%c_s%}Your device is unlocked. {%c_i%}{\n}& set unlockbl_chk=y& goto UNLOCKBL-AVB-RESTORE
ECHO.Executing the unlock command. If the device displays a confirmation prompt, use the volume keys to select "UNLOCK THE BOOTLOADER"(If the text is unclear, select the lower option), then confirm with the power button. The device will automatically reboot after confirmation. Whether it boots normally or not, do not close the script; follow the prompts.
fastboot.exe flashing unlock 1>>%logfile% 2>&1 || ECHOC {%c_e%}Unlock command failed. Please check the log.{%c_i%}{\n}
:UNLOCKBL-AVB-FBUNLOCK-2
ECHO.1.I confirmed the unlock   2.I did not see an unlock confirmation prompt   3.View an example of the unlock confirmation prompt
call input choice [1][2][3]
if "%choice%"=="3" call open pic pic\unlockbl.jpg & goto UNLOCKBL-AVB-FBUNLOCK-2
if "%choice%"=="1" set unlockbl_autoerase=y
if "%choice%"=="2" ECHOC {%c_e%}Unlock failed. Please report it in the discussion group later.{%c_i%}{\n}
goto UNLOCKBL-AVB-RESTORE
:UNLOCKBL-AVB-AUTOUNLOCK
ECHO.Please wait 15 seconds, to ensure the unlocking process finishes. The device will remain on the first screen or stay black (will not reboot repeatedly).
ECHO.On subsequent boots, check for the yellow unlock warning, its appearance indicates a successful unlock. Report any problems in the discussion group.
set num=1
:UNLOCKBL-AVB-AUTOUNLOCK-1
TIMEOUT /T 1 /NOBREAK>nul& ECHOC {%c_i%}%num% 
if "%num%"=="15" ECHO.& goto UNLOCKBL-AVB-RESTORE
set /a num+=1& goto UNLOCKBL-AVB-AUTOUNLOCK-1
:UNLOCKBL-AVB-RESTORE
ECHOC {%c_w%}Created by Coolapk@Mouzei. Free forever, not for sale.{%c_i%}{\n}
ECHOC {%c_i%}The device is currently in an abnormal state. The tool will now recover it. Do not close the script; follow the prompts or you assume the consequences. {%c_h%}Do not wait for boot. Whether the device can boot or not, manually enter EDL 9008 now (if unsure, see "How to enter the various modes" document in the toolbox folder)...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%blplan_frp%"=="y" ECHO.Restore frp... & call write qcedl frp res\%product%\bak\frp_%baktime%.img %chkdev__port__qcedl%
ECHO.Restore gpt_main%targetlun%... & call partable writegpt qcedl %storagetype% %targetlun% res\%product%\bak\gpt_main%targetlun%.bin %chkdev__port__qcedl%
ECHO.Restore %targetablpar%... & call write qcedl %targetablpar% res\%product%\bak\%targetablpar%.img %chkdev__port__qcedl%
ECHO.Restore %targetbootpar%... & call write qcedl %targetbootpar% res\%product%\bak\%targetbootpar%.img %chkdev__port__qcedl%
if "%parlayout:~0,2%"=="ab" ECHO.Activate %slot__cur% slot... & call slot qcedl set %slot__cur%
if "%unlockbl_autoerase%"=="y" ECHO.Set automatic factory reset... & call write qcedl misc tool\Android\misc_wipedata.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
goto UNLOCKBL-DONE
:UNLOCKBL-EFISP
if "%presskeytoedl%"=="y" (goto UNLOCKBL-EFISP-PRESSKEYTOEDL) else (goto UNLOCKBL-EFISP-CMDTOEDL)
:UNLOCKBL-EFISP-PRESSKEYTOEDL
ECHOC {%c_h%}Now hold both volume buttons on the device, Do not release the buttons, then press any key on the computer to continue. Do not release them until prompted by the script...{%c_i%}{\n}& pause>nul
ECHO.Reboot... & adb.exe reboot 1>>%logfile% 2>&1 || ECHOC {%c_e%}Reboot failed. Keep the device connection stable. {%c_h%}Press any key to retry...{%c_i%}{\n}&& pause>nul && goto UNLOCKBL
ECHO.Note: The screen should now be completely black. Any display activity means failure, If the screen lights up, disconnect the USB cable immediately, Close the script, try again.
ECHOC {%c_h%}Keep both volume buttons held...{%c_i%}{\n}
call chkdev qcedl rechk 1
ECHOC {%c_h%}You may now release the buttons{%c_i%}{\n}
goto UNLOCKBL-EFISP-START
:UNLOCKBL-EFISP-CMDTOEDL
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
goto UNLOCKBL-EFISP-START
:UNLOCKBL-EFISP-START
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%parlayout:~0,2%"=="ab" (if "%slot__cur%"=="unknown" ECHO.Check current slot... & call slot qcedl chk)
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
::if "%blplan_frp%"=="y" ECHO.备份frp... & call read qcedl frp res\%product%\bak\frp_%baktime%.img notice %chkdev__port__qcedl%
ECHO.Back up abl_%slot__cur%... & call read qcedl abl_%slot__cur% res\%product%\bak\abl_%slot__cur%_%baktime%.img notice %chkdev__port__qcedl%
ECHO.Back up efisp... & call read qcedl efisp res\%product%\bak\efisp_%baktime%.img notice %chkdev__port__qcedl%
ECHO.Files backed up to bin\res\%product%\bak.
ECHO.Flash older abl... & call write qcedl abl_%slot__cur% res\%product%\abl_unlock.elf %chkdev__port__qcedl%
ECHO.Flash unlock program... & call write qcedl efisp tool\Other\8e5gbl\gbl_unlock.efi %chkdev__port__qcedl%
::if "%blplan_frp%"=="y" ECHO.刷入解锁frp... & call write qcedl frp tool\Android\frp_unlock.img %chkdev__port__qcedl%
ECHO.Reboot(If failure is reported, select option 2)... & call reboot qcedl system
ECHOC {%c_i%}A yellow unlock warning will appear during boot. {%c_i%}Select as prompted by the script, Do not close the script.{%c_i%}{\n}
:UNLOCKBL-EFISP-4
ECHO.1.I saw the unlock warning   2.I did not see the unlock warning   3.View example image
call input choice [1][2]#[3]
if "%choice%"=="3" call open pic pic\blunlockedfeatures.jpg & goto UNLOCKBL-EFISP-4
if "%choice%"=="1" set unlockbl_autoerase=y
if "%choice%"=="2" ECHOC {%c_e%}Unlock failed. Please report this in the discussion group.{%c_i%}{\n}
:UNLOCKBL-EFISP-1
ECHOC {%c_w%}Created by Coolapk@Mouzei. Free forever, not for sale.{%c_i%}{\n}
ECHOC {%c_i%}The device is currently in an abnormal state. The tool will now recover it. Do not close the script; follow the prompts or you assume the consequences. {%c_h%}Do not wait for boot. Whether the device can boot or not, manually enter EDL 9008 now (if unsure, see "How to enter the various modes" document in the toolbox folder)...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
::if "%blplan_frp%"=="y" ECHO.恢复frp... & call write qcedl frp res\%product%\bak\frp_%baktime%.img %chkdev__port__qcedl%
ECHO.Restore abl_%slot__cur%... & call write qcedl abl_%slot__cur% res\%product%\bak\abl_%slot__cur%_%baktime%.img %chkdev__port__qcedl%
ECHO.Clear efisp... & call write qcedl efisp tool\Other\8e5gbl\efisp_empty.img %chkdev__port__qcedl%
if "%unlockbl_autoerase%"=="y" ECHO.Set automatic factory reset... & call write qcedl misc tool\Android\misc_wipedata.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
goto UNLOCKBL-DONE
:UNLOCKBL-FLASHABL
if "%presskeytoedl%"=="y" (goto UNLOCKBL-FLASHABL-PRESSKEYTOEDL) else (goto UNLOCKBL-FLASHABL-CMDTOEDL)
:UNLOCKBL-FLASHABL-PRESSKEYTOEDL
ECHOC {%c_h%}Now hold both volume buttons on the device, Do not release the buttons, then press any key on the computer to continue. Do not release them until prompted by the script...{%c_i%}{\n}& pause>nul
ECHO.Reboot... & adb.exe reboot bootloader 1>>%logfile% 2>&1 || ECHOC {%c_e%}Reboot failed. Keep the device connection stable. {%c_h%}Press any key to retry...{%c_i%}{\n}&& pause>nul && goto UNLOCKBL
ECHO.Note: The screen should now be completely black. Any display activity means failure, If the screen lights up, disconnect the USB cable immediately, Close the script, try again.
ECHOC {%c_h%}Keep both volume buttons held...{%c_i%}{\n}
call chkdev qcedl rechk 1
ECHOC {%c_h%}You may now release the buttons{%c_i%}{\n}
goto UNLOCKBL-FLASHABL-START
:UNLOCKBL-FLASHABL-CMDTOEDL
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
goto UNLOCKBL-FLASHABL-START
:UNLOCKBL-FLASHABL-START
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
if "%blplan_frp%"=="y" ECHO.Back up frp... & call read qcedl frp res\%product%\bak\frp_%baktime%.img notice %chkdev__port__qcedl%
if not "%parlayout:~0,2%"=="ab" (
    ECHO.Back up abl... & call read qcedl abl res\%product%\bak\abl_%baktime%.elf notice %chkdev__port__qcedl%
    ECHO.Files backed up to bin\res\%product%\bak.
    ECHO.Flash unlock abl... & call write qcedl abl res\%product%\abl_unlock.elf %chkdev__port__qcedl%)
if "%parlayout:~0,2%"=="ab" (if "%slot__cur%"=="unknown" ECHO.Check current slot... & call slot qcedl chk)
if "%parlayout:~0,2%"=="ab" (
    ECHO.Back up abl_%slot__cur%... & call read qcedl abl_%slot__cur% res\%product%\bak\abl_%slot__cur%_%baktime%.elf notice %chkdev__port__qcedl%
    ECHO.Files backed up to bin\res\%product%\bak.
    ECHO.Flash unlock abl_%slot__cur%... & call write qcedl abl_%slot__cur% res\%product%\abl_unlock.elf %chkdev__port__qcedl%)
if "%blplan_frp%"=="y" ECHO.Flash unlock frp... & call write qcedl frp tool\Android\frp_unlock.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
ECHO.The device will enter Fastboot. If it does not enter automatically, Enter manually. After entering, manually select Check Fastboot connection. whether the connection is detected or not, Do not close the script, Follow the prompts to continue.
:UNLOCKBL-FLASHABL-4
ECHO.1.Check Fastboot connection   2.Still not detected after repeated checks   3.View what is Fastboot
call input choice #[1][2][3]
if "%choice%"=="2" ECHOC {%c_e%}Unlock failed. Please report this in the discussion group.{%c_i%}{\n}& goto UNLOCKBL-FLASHABL-1
if "%choice%"=="3" call open pic pic\fastboot.jpg & goto UNLOCKBL-FLASHABL-4
fastboot.exe devices -l 2>&1 | find "fastboot" 1>nul 2>nul || ECHOC {%c_e%}Device not connected. {%c_i%}Check Device Manager, Try reconnecting the device and check driver installation.{%c_i%}{\n}&& goto UNLOCKBL-FLASHABL-4
call chkdev fastboot
ECHO.Read device information... & call info fastboot
if "%info__fastboot__unlocked%"=="yes" ECHOC {%c_s%}Your device is unlocked. {%c_i%}{\n}& set unlockbl_chk=y& goto UNLOCKBL-FLASHABL-1
ECHO.Executing the unlock command. If the device displays a confirmation prompt, use the volume keys to select "UNLOCK THE BOOTLOADER", then confirm with the power button. The device will automatically reboot after confirmation. Whether it boots normally or not, do not close the script; follow the prompts.
fastboot.exe flashing unlock 1>>%logfile% 2>&1 || ECHOC {%c_e%}Unlock command failed. Please check the log.{%c_i%}{\n}
:UNLOCKBL-FLASHABL-2
ECHO.1.I confirmed the unlock   2.I did not see an unlock confirmation prompt   3.View an example of the unlock confirmation prompt
call input choice [1][2][3]
if "%choice%"=="3" call open pic pic\unlockbl.jpg & goto UNLOCKBL-FLASHABL-2
if "%choice%"=="1" set unlockbl_autoerase=y
if "%choice%"=="2" ECHOC {%c_e%}Unlock failed. Please report it in the discussion group later.{%c_i%}{\n}
goto UNLOCKBL-FLASHABL-1
:UNLOCKBL-FLASHABL-1
ECHOC {%c_w%}Created by Coolapk@Mouzei. Free forever, not for sale.{%c_i%}{\n}
ECHOC {%c_i%}The device is currently in an abnormal state. The tool will now recover it. Do not close the script; follow the prompts or you assume the consequences. {%c_h%}Do not wait for boot. Whether the device can boot or not, manually enter EDL 9008 now (if unsure, see "How to enter the various modes" document in the toolbox folder)...{%c_i%}{\n}& call chkdev qcedl rechk 1
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
if "%blplan_frp%"=="y" ECHO.Restore frp... & call write qcedl frp res\%product%\bak\frp_%baktime%.img %chkdev__port__qcedl%
if not "%parlayout:~0,2%"=="ab" (
    ECHO.Restore abl... & call write qcedl abl res\%product%\bak\abl_%baktime%.elf %chkdev__port__qcedl%)
if "%parlayout:~0,2%"=="ab" (
    ECHO.Restore abl_%slot__cur%... & call write qcedl abl_%slot__cur% res\%product%\bak\abl_%slot__cur%_%baktime%.elf %chkdev__port__qcedl%
    ECHO.Activate %slot__cur% slot... & call slot qcedl set %slot__cur%)
if "%unlockbl_autoerase%"=="y" ECHO.Set automatic factory reset... & call write qcedl misc tool\Android\misc_wipedata.img %chkdev__port__qcedl%
ECHO.Reboot... & call reboot qcedl system
goto UNLOCKBL-DONE
:UNLOCKBL-special__ailsa_ii
ECHO.Reboot into 9008... & call reboot system qcedl rechk 1
goto UNLOCKBL-special__ailsa_ii-START
:UNLOCKBL-special__ailsa_ii-START
ECHO.Send programmer... & call write qcedlsendfh %chkdev__port__qcedl% %framework_workspace%\res\%product%\devprg
for /f %%a in ('gettime.exe ^| find "."') do set baktime=%%a
ECHO.Back up aboot... & call read qcedl aboot res\%product%\bak\aboot_%baktime%.mbn notice %chkdev__port__qcedl%
ECHO.Back up fbop...  & call read qcedl fbop  res\%product%\bak\fbop_%baktime%.img  notice %chkdev__port__qcedl%
::ECHO.备份frp...   & call read qcedl frp   res\%product%\bak\frp_%baktime%.img   notice %chkdev__port__qcedl%
::ECHO.修补frp开启OEM解锁... & call imgkit patchfrp res\%product%\bak\frp_%baktime%.img %tmpdir%\frp_oemunlockon.img oemunlockon noprompt
ECHO.Flash unlock aboot... & call write qcedl aboot res\%product%\aboot_unlock.mbn %chkdev__port__qcedl%
ECHO.Flash unlock fbop...  & call write qcedl fbop  res\%product%\fbop_unlock.img  %chkdev__port__qcedl%
::ECHO.刷入解锁frp...   & call write qcedl frp   %tmpdir%\frp_oemunlockon.img        %chkdev__port__qcedl%
ECHO.Reboot to system... & call reboot qcedl system
ECHO.The device will automatically reboot. If USB debugging is disabled after boot, enable it. If the device cannot boot, report this in the discussion group.
call chkdev system rechk 1
ECHO.Reboot into Fastboot... & call reboot system fastboot rechk 1
ECHO.Run the unlock command...
fastboot.exe oem unlock 1>%tmpdir%\output.txt 2>&1 || ECHOC {%c_e%}Unlock command failed. Please check the log.{%c_i%}{\n}
type %tmpdir%\output.txt>>%logfile%
find "Device already : unlocked!" "%tmpdir%\output.txt" 1>nul 2>nul && ECHOC {%c_s%}Your device is unlocked.{%c_i%}{\n}&& set unlockbl_chk=y&& goto UNLOCKBL-DONE
ECHO.If the device shows an unlock confirmation prompt, Use the volume keys to select"Yes", then confirm with the power button. The device will automatically reboot and factory reset after confirmation.
ECHO.1.I confirmed the unlock   2.I did not see an unlock confirmation prompt
call input choice [1][2]
if "%choice%"=="2" ECHOC {%c_e%}Unlock failed. Please report it in the discussion group later.{%c_i%}{\n}
goto UNLOCKBL-DONE
:UNLOCKBL-DIRECT
ECHO.Reboot into fastboot... & call reboot system fastboot rechk 1
:UNLOCKBL-DIRECT-START
ECHO.Read device information... & call info fastboot
if "%info__fastboot__unlocked%"=="yes" ECHOC {%c_s%}Your device is unlocked. {%c_i%}{\n}& set unlockbl_chk=y& goto UNLOCKBL-DONE
ECHO.Executing the unlock command. If the device displays a confirmation prompt, use the volume keys to select "UNLOCK THE BOOTLOADER", then confirm with the power button. If no prompt appears, unlocking failed.
fastboot.exe flashing unlock 1>>%logfile% 2>&1 || ECHOC {%c_e%}Unlock command failed. Please check the log.{%c_i%}{\n}
ECHO.1.I confirmed the unlock   2.I did not see an unlock confirmation prompt
call input choice [1][2]
if "%choice%"=="2" ECHOC {%c_e%}Unlock failed. Please report this in the discussion group.{%c_i%}{\n}
goto UNLOCKBL-DONE
:UNLOCKBL-DONE
if "%unlockbl_chk%"=="y" goto UNLOCKBL-DONE-1
ECHO.
::ECHO.1.[推荐]检查是否解锁成功
ECHO.1.View indicators of an unlocked bootloader
ECHO.2.continue
call input choice #[1][2]
ECHO.
::if "%choice%"=="1" goto UNLOCKBL-1
if "%choice%"=="1" call open pic pic\blunlockedfeatures.jpg & goto UNLOCKBL-DONE
:UNLOCKBL-DONE-1
ECHO. & ECHOC {%c_s%}All operations complete. {%c_i%}Yellow boot text after unlocking is normal. If the device fails to boot after unlocking, enter Recovery and erase all data to factory reset. The first boot after a factory reset takes longer. Please wait patiently. {%c_h%}Press any key to return...{%c_i%}{\n}& pause>nul & goto MENU


:SELDEV
type conf\dev.csv | find /v "[product]" | find "[" | find /N "]" 1>%tmpdir%\dev.txt
CLS
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.Select\Change device model
ECHO.
ECHO.=--------------------------------------------------------------------=
ECHO.
ECHO.
ECHO.If your ZTE/nubia/RedMagic device is not supported by this toolbox, join the feedback group and contact the group owner to request support.
ECHO.
ECHO.
for /f "tokens=1,3,4 delims=[]," %%a in (%tmpdir%\dev.txt) do (ECHO.[%%a] %%c  %%b& ECHO.)
ECHO.
call input choice
if "%choice%"=="" goto SELDEV
find "[%choice%][" "%tmpdir%\dev.txt" 1>nul 2>nul || goto SELDEV
ECHO.Changing device model. Do not close the window...
for /f "tokens=2 delims=[]," %%a in ('type %tmpdir%\dev.txt ^| find "[%choice%]["') do set product=%%a
call ztetoolbox confdevpre
call framework conf user.bat product %product%
call conf\dev-%product%.bat
goto MENU


:THEME
CLS
ECHOC {%c_a%}=--------------------------------------------------------------------={%c_i%}{\n}
ECHO.
ECHO.Change script theme
ECHO.
ECHOC {%c_a%}=--------------------------------------------------------------------={%c_i%}{\n}
ECHO.
ECHO.
ECHO.Note: Do not change the theme while the script is running. Reopen the script after changing theme.
ECHO.
ECHO.
ECHO.1.Default
ECHO.2.Classic
ECHO.3.Ubuntu
ECHO.4.Douyin Hacker
ECHO.5.Flowing Gold
ECHO.6.DOS
ECHO.7.Happy New Year
ECHO.
call input choice [1][2][3][4][5][6][7]
if "%choice%"=="1" set target=default
if "%choice%"=="2" set target=classic
if "%choice%"=="3" set target=ubuntu
if "%choice%"=="4" set target=douyinhacker
if "%choice%"=="5" set target=gold
if "%choice%"=="6" set target=dos
if "%choice%"=="7" set target=ChineseNewYear
::加载预览
call framework theme %target%
echo.@ECHO OFF>%tmpdir%\theme.bat
echo.mode con cols=50 lines=17 >>%tmpdir%\theme.bat
echo.cd ..>>%tmpdir%\theme.bat
echo.set path=%framework_workspace%;%framework_workspace%\tool\Win;%framework_workspace%\tool\Android;%path% >>%tmpdir%\theme.bat
echo.COLOR %c_i% >>%tmpdir%\theme.bat
echo.TITLE Theme preview: %target% >>%tmpdir%\theme.bat
echo.ECHO. >>%tmpdir%\theme.bat
echo.ECHOC {%c_i%}Normal message{%c_i%}{\n}>>%tmpdir%\theme.bat
echo.ECHO. >>%tmpdir%\theme.bat
echo.ECHOC {%c_w%}Warning message{%c_i%}{\n}>>%tmpdir%\theme.bat
echo.ECHO. >>%tmpdir%\theme.bat
echo.ECHOC {%c_e%}Error message{%c_i%}{\n}>>%tmpdir%\theme.bat
echo.ECHO. >>%tmpdir%\theme.bat
echo.ECHOC {%c_s%}Success message{%c_i%}{\n}>>%tmpdir%\theme.bat
echo.ECHO. >>%tmpdir%\theme.bat
echo.ECHOC {%c_h%}Manual action prompt{%c_i%}{\n}>>%tmpdir%\theme.bat
echo.ECHO. >>%tmpdir%\theme.bat
echo.ECHOC {%c_a%}Accent color{%c_i%}{\n}>>%tmpdir%\theme.bat
echo.ECHO. >>%tmpdir%\theme.bat
echo.ECHOC {%c_we%}Muted color{%c_i%}{\n}>>%tmpdir%\theme.bat
echo.ECHO. >>%tmpdir%\theme.bat
echo.pause^>nul>>%tmpdir%\theme.bat
echo.EXIT>>%tmpdir%\theme.bat
call framework theme
start %tmpdir%\theme.bat
::加载预览完成
ECHO.
ECHO.Preview loaded. Use this theme?
ECHO.1.Use   2.Do not use
call input choice #[1][2]
if "%choice%"=="1" call framework conf user.bat framework_theme %target%& ECHOC {%c_i%}Theme changed, Reopen the script for changes to take effect. {%c_h%}Press any key to close the script...{%c_i%}{\n}& call log %logger% I Change-theme-to-%target%& pause>nul & EXIT
if "%choice%"=="2" goto THEME






:FATAL
ECHO. & if exist tool\Win\ECHOC.exe (tool\Win\ECHOC {%c_e%}Sorry, the script encountered an error, cannot continue. Please check the log. {%c_h%}Press any key to exit...{%c_i%}{\n}& pause>nul & EXIT) else (ECHO.Sorry, the script encountered an error, cannot continue. Press any key to exit...& pause>nul & EXIT)
