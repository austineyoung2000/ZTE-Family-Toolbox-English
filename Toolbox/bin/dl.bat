::修改: n

::call dl direct 直链               完整保存路径(包括文件名) [retry once] [notice noprompt] 检查字符串(可选)
::        lzlink 蓝奏分享链接(-****) 完整保存路径(包括文件名) [retry once] [notice noprompt] 检查字符串(可选)

@ECHO OFF

set args1=%1& set args2=%2& set args3=%3& set args4=%4& set args5=%5& set args6=%6& set args7=%7& set args8=%8& set args9=%9
SETLOCAL
set logger=dl.bat
set dlmode=%args1%& set link_orig=%args2%& set filepath=%args3%& set dltimes=%args4%& set fileexistfunc=%args5%& set chkfield=%args6%
call log %logger% I Received-variables:dlmode:%dlmode%.link_orig:%link_orig%.filepath:%filepath%.dltimes:%dltimes%.fileexistfunc:%fileexistfunc%.chkfield:%chkfield%
goto %dlmode%




:DIRECT
if not "%fileexistfunc%"=="noprompt" (
    if exist %filepath% (
        ECHOC {%c_w%}%filepath% already exists.Continuing will overwrite this file.{%c_h%}Press any key to continue...{%c_i%}{\n}&& call log %logger% W %filepath%-already-exists.Continuing-will-overwrite-this-file&& pause>nul && ECHO.continue...
        del /Q %filepath% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Delete %filepath% failed.{%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Delete-%filepath%-failed&& pause>nul && ECHO.Retrying... && goto DIRECT))
set link_direct=%link_orig%
call :startdl
if "%result%"=="y" goto FINISH
::下载失败
if "%dltimes%"=="once" (goto FINISH) else (ECHO.Retry automatically... & goto DIRECT)


:LZLINK
for /f "tokens=2 delims=[]" %%a in ('echo.%link_orig%') do (if not "%%a"=="" goto LZLINK-STV)
goto LZLINK-SINGLE

:LZLINK-SINGLE
if not "%fileexistfunc%"=="noprompt" (
    if exist %filepath% (
        ECHOC {%c_w%}%filepath% already exists.Continuing will overwrite this file.{%c_h%}Press any key to continue...{%c_i%}{\n}&& call log %logger% W %filepath%-already-exists.Continuing-will-overwrite-this-file&& pause>nul && ECHO.continue...
        del /Q %filepath% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Delete %filepath% failed.{%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Delete-%filepath%-failed&& pause>nul && ECHO.Retrying... && goto LZLINK-SINGLE))
for /f "tokens=1 delims=[]" %%a in ('echo.%link_orig%') do set link_lz=%%a
echo.%link_lz% | find "-" 1>nul 2>nul
if not "%errorlevel%"=="0" (call :getlzdirectlink-nopswd) else (call :getlzdirectlink-pswd)
call :startdl
if "%result%"=="y" goto FINISH
::下载失败
if "%dltimes%"=="once" (goto FINISH) else (ECHO.Retry automatically... & goto LZLINK-SINGLE)

:LZLINK-STV
if not "%fileexistfunc%"=="noprompt" (
    if exist %filepath%.??? (
        ECHOC {%c_w%}%filepath%.xxx already exists.Continuing will overwrite this^(-type^)file.{%c_h%}Press any key to continue...{%c_i%}{\n}&& call log %logger% W %filepath%.xxx-already-exists.Continuing-will-overwrite-this^(type^)file&& pause>nul && ECHO.continue...
        del /Q %filepath%.??? 1>>%logfile% 2>&1 || ECHOC {%c_e%}Delete %filepath%.xxx failed.{%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E Delete-%filepath%.xxx-failed&& pause>nul && ECHO.Retrying... && goto LZLINK-STV))
set filepath_orig=%filepath%
set num=1
:LZLINK-STV-1
set link_lz=
for /f "tokens=%num% delims=[]" %%a in ('echo.%link_orig%') do set link_lz=%%a
if "%link_lz%"=="" goto FINISH
echo.%link_lz% | find "-" 1>nul 2>nul
if not "%errorlevel%"=="0" (call :getlzdirectlink-nopswd) else (call :getlzdirectlink-pswd)
if not "%num:~0,1%"=="" set filepath=%filepath_orig%.00%num%
if not "%num:~1,1%"=="" set filepath=%filepath_orig%.0%num%
if not "%num:~2,1%"=="" set filepath=%filepath_orig%.%num%
call :startdl
if "%result%"=="y" set /a num+=1& goto LZLINK-STV-1
::下载失败
if "%dltimes%"=="once" (goto FINISH) else (ECHO.Retry automatically... & goto LZLINK-STV-1)


:FINISH
call log %logger% I Download-result-%result%.Exit-download-module
ENDLOCAL & set dl__result=%result%
goto :eof


:getlzdirectlink-nopswd
::获取原始链接的两个部分
echo.%link_lz% | find "https" 1>nul 2>nul
if "%errorlevel%"=="0" (set var=2) else (set var=1)
for /f "tokens=%var% delims=/ " %%a in ('echo.%link_lz%') do set link_lz_value1=%%a
echo.%link_lz% | find "/tp/" 1>nul 2>nul
if "%errorlevel%"=="0" (set /a var+=2) else (set /a var+=1)
for /f "tokens=%var% delims=/ " %%a in ('echo.%link_lz%') do set link_lz_value2=%%a
::解析原始链接, 获得tp链接
call log %logger% I About-to-parse-original-link:https://%link_lz_value1%/%link_lz_value2%
curl.exe -k -A "Mozilla/5.0 (iPhone; CPU iPhone OS 6_0 like Mac OS X) AppleWebKit/536.26 (KHTML, like Gecko) Version/6.0 Mobile/10A5376e Safari/8536.25" https://%link_lz_value1%/%link_lz_value2% 1>%tmpdir%\output.txt 2>%tmpdir%\output2.txt || type %tmpdir%\output2.txt>>%logfile%&& type %tmpdir%\output.txt>>%logfile%&& ECHOC {%c_e%}curl Parse original link https://%link_lz_value1%/%link_lz_value2% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E curl-Parse-original-link-https://%link_lz_value1%/%link_lz_value2%-failed&& pause>nul && ECHO.Retrying... && goto getlzdirectlink-nopswd
busybox.exe sed -i "s/\"/#/g" %tmpdir%\output.txt
set link_lz_tp_part2=
for /f "tokens=4 delims=#" %%a in ('type %tmpdir%\output.txt ^| find "<div class=#mh#><a href=#/tp/"') do set link_lz_tp_part2=%%a
if "%link_lz_tp_part2%"=="" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Get tp link part 2 part failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Get-tp-link-part-2-part-failed& pause>nul & ECHO.Retrying... & goto getlzdirectlink-nopswd
set link_lz_tp=https://%link_lz_value1%%link_lz_tp_part2%
::解析tp链接, 获得developer链接
call log %logger% I About-to-parse-tp-link:%link_lz_tp%
curl.exe -k -A "Mozilla/5.0 (iPhone; CPU iPhone OS 6_0 like Mac OS X) AppleWebKit/536.26 (KHTML, like Gecko) Version/6.0 Mobile/10A5376e Safari/8536.25" %link_lz_tp% 1>%tmpdir%\output.txt 2>%tmpdir%\output2.txt || type %tmpdir%\output2.txt>>%logfile%&& type %tmpdir%\output.txt>>%logfile%&& ECHOC {%c_e%}curl Parse tp link failed.{%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E curl-Parse-tp-link-failed&& pause>nul && ECHO.Retrying... && goto getlzdirectlink-nopswd
set link_lz_developer_part1=
for /f "tokens=4 delims='; " %%a in ('type %tmpdir%\output.txt ^| find "var vkjxld "') do set link_lz_developer_part1=%%a
if "%link_lz_developer_part1%"=="" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Get developer link part 1 part failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Get-developer-link-part-1-part-failed& pause>nul & ECHO.Retrying... & goto getlzdirectlink-nopswd
set link_lz_developer_part2=
for /f "tokens=4 delims='; " %%a in ('type %tmpdir%\output.txt ^| find "var hyggid "') do set link_lz_developer_part2=%%a
if "%link_lz_developer_part2%"=="" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Get developer link part 2 part failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Get-developer-link-part-2-part-failed& pause>nul & ECHO.Retrying... & goto getlzdirectlink-nopswd
set link_lz_developer=%link_lz_developer_part1%%link_lz_developer_part2%
::解析developer链接, 获得直链
call log %logger% I About-to-parse-developer-link:"%link_lz_developer%"
curl.exe -i -k -A "Mozilla/5.0 (iPhone; CPU iPhone OS 6_0 like Mac OS X) AppleWebKit/536.26 (KHTML, like Gecko) Version/6.0 Mobile/10A5376e Safari/8536.25" %link_lz_developer% --header "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,image/apng,*/*;q=0.8" --header "Accept-Encoding: gzip, deflate" --header "Accept-Language: zh-CN,zh;q=0.9" --header "Cache-Control: no-cache" --header "Connection: keep-alive" --header "Pragma: no-cache" --header "Upgrade-Insecure-Requests: 1" 1>%tmpdir%\output.txt 2>%tmpdir%\output2.txt || type %tmpdir%\output2.txt>>%logfile%&& type %tmpdir%\output.txt>>%logfile%&& ECHOC {%c_e%}curl Parse developer link failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E curl-Parse-developer-link-failed&& pause>nul && ECHO.Retrying... && goto getlzdirectlink-nopswd
set link_direct=
for /f "tokens=2 delims= " %%a in ('type %tmpdir%\output.txt ^| find /I "location: "') do set link_direct=%%a
if "%link_direct%"=="" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Failed to get direct link. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Failed-to-get-direct-link& pause>nul & ECHO.Retrying... & goto getlzdirectlink-nopswd
set link_direct="%link_direct%"
call log %logger% I Direct-link-obtained:%link_direct%
goto :eof

:getlzdirectlink-pswd
::获取原始链接的两个部分
for /f "tokens=1,2 delims=-" %%a in ('echo.%link_lz%') do (set link_lz_withoutpswd=%%a& set link_lz_pswd=%%b)
echo.%link_lz_withoutpswd% | find "https" 1>nul 2>nul
if "%errorlevel%"=="0" (set var=2) else (set var=1)
for /f "tokens=%var% delims=/ " %%a in ('echo.%link_lz_withoutpswd%') do set link_lz_value1=%%a
echo.%link_lz_withoutpswd% | find "/tp/" 1>nul 2>nul
if "%errorlevel%"=="0" (set /a var+=2) else (set /a var+=1)
for /f "tokens=%var% delims=/ " %%a in ('echo.%link_lz_withoutpswd%') do set link_lz_value2=%%a
::解析原始链接, 获得tp链接
call log %logger% I About-to-parse-original-link:https://%link_lz_value1%/%link_lz_value2%.Password:%link_lz_pswd%
curl.exe -k -A "Mozilla/5.0 (iPhone; CPU iPhone OS 6_0 like Mac OS X) AppleWebKit/536.26 (KHTML, like Gecko) Version/6.0 Mobile/10A5376e Safari/8536.25" https://%link_lz_value1%/%link_lz_value2% 1>%tmpdir%\output.txt 2>%tmpdir%\output2.txt || type %tmpdir%\output2.txt>>%logfile%&& type %tmpdir%\output.txt>>%logfile%&& ECHOC {%c_e%}curl Parse original link https://%link_lz_value1%/%link_lz_value2% Password %link_lz_pswd% failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E curl-Parse-original-link-https://%link_lz_value1%/%link_lz_value2%-failed&& pause>nul && ECHO.Retrying... && goto getlzdirectlink-pswd
busybox.exe sed -i "s/\"/#/g" %tmpdir%\output.txt
set link_lz_tp_part2=
for /f "tokens=4 delims=#" %%a in ('type %tmpdir%\output.txt ^| find "<div class=#mh#><a href=#/tp/"') do set link_lz_tp_part2=%%a
if "%link_lz_tp_part2%"=="" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Get tp link part 2 part failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Get-tp-link-part-2-part-failed& pause>nul & ECHO.Retrying... & goto getlzdirectlink-pswd
set link_lz_tp=https://%link_lz_value1%%link_lz_tp_part2%
::解析tp链接, 获得postsign
call log %logger% I About-to-parse-tp-link:%link_lz_tp%
curl.exe -k -A "Mozilla/5.0 (iPhone; CPU iPhone OS 6_0 like Mac OS X) AppleWebKit/536.26 (KHTML, like Gecko) Version/6.0 Mobile/10A5376e Safari/8536.25" %link_lz_tp% 1>%tmpdir%\output.txt 2>%tmpdir%\output2.txt || type %tmpdir%\output2.txt>>%logfile%&& type %tmpdir%\output.txt>>%logfile%&& ECHOC {%c_e%}curl Parse tp link failed.{%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E curl-Parse-tp-link-failed&& pause>nul && ECHO.Retrying... && goto getlzdirectlink-pswd
set link_lz_postsign=
for /f "tokens=4 delims=' " %%a in ('type %tmpdir%\output.txt ^| find "var vidksek"') do set link_lz_postsign=%%a
if "%link_lz_postsign%"=="" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Get postsign failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Get-postsign-failed& pause>nul & ECHO.Retrying... & goto getlzdirectlink-pswd
::使用postsign解析, 获得developer链接
call log %logger% I About-to-use-postsign:%link_lz_postsign%-Parse
curl.exe -k -A "Mozilla/5.0 (iPhone; CPU iPhone OS 6_0 like Mac OS X) AppleWebKit/536.26 (KHTML, like Gecko) Version/6.0 Mobile/10A5376e Safari/8536.25" -e "https://%link_lz_value1%" https://%link_lz_value1%/ajaxm.php --data-raw "action=downprocess&sign=%link_lz_postsign%&p=%link_lz_pswd%" 1>%tmpdir%\output.txt 2>%tmpdir%\output2.txt || type %tmpdir%\output2.txt>>%logfile%&& type %tmpdir%\output.txt>>%logfile%&& ECHOC {%c_e%}curl Use postsign Parse failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E curl-Use-postsign-Parse-failed&& pause>nul && ECHO.Retrying... && goto getlzdirectlink-pswd
busybox.exe sed -i "s/\"/ /g;s/\\//g" %tmpdir%\output.txt
set link_lz_developer_part1=& set link_lz_developer_part2=
for /f "tokens=6,10 delims= " %%a in ('type %tmpdir%\output.txt ^| find "http"') do (set link_lz_developer_part1=%%a& set link_lz_developer_part2=%%b)
if "%link_lz_developer_part1%"=="" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Get developer link part 1 part failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Get-developer-link-part-1-part-failed& pause>nul & ECHO.Retrying... & goto getlzdirectlink-pswd
if "%link_lz_developer_part2%"=="" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Get developer link part 2 part failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Get-developer-link-part-2-part-failed& pause>nul & ECHO.Retrying... & goto getlzdirectlink-pswd
if "%link_lz_developer_part2%"=="inf" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Get developer link part 2 part failed. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Get-developer-link-part-2-part-failed& pause>nul & ECHO.Retrying... & goto getlzdirectlink-pswd
set link_lz_developer=%link_lz_developer_part1%/file/%link_lz_developer_part2%
::解析developer链接, 获得直链
call log %logger% I About-to-parse-developer-link:"%link_lz_developer%"
curl.exe -i -k -A "Mozilla/5.0 (iPhone; CPU iPhone OS 6_0 like Mac OS X) AppleWebKit/536.26 (KHTML, like Gecko) Version/6.0 Mobile/10A5376e Safari/8536.25" %link_lz_developer% --header "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,image/apng,*/*;q=0.8" --header "Accept-Encoding: gzip, deflate" --header "Accept-Language: zh-CN,zh;q=0.9" --header "Cache-Control: no-cache" --header "Connection: keep-alive" --header "Pragma: no-cache" --header "Upgrade-Insecure-Requests: 1" 1>%tmpdir%\output.txt 2>%tmpdir%\output2.txt || type %tmpdir%\output2.txt>>%logfile%&& type %tmpdir%\output.txt>>%logfile%&& ECHOC {%c_e%}curl Parse developer link failed. {%c_h%}Press any key to retry...{%c_i%}{\n}&& call log %logger% E curl-Parse-developer-link-failed&& pause>nul && ECHO.Retrying... && goto getlzdirectlink-pswd
set link_direct=
for /f "tokens=2 delims= " %%a in ('type %tmpdir%\output.txt ^| find /I "location: "') do set link_direct=%%a
if "%link_direct%"=="" type %tmpdir%\output.txt>>%logfile%& ECHOC {%c_e%}Failed to get direct link. {%c_h%}Press any key to retry...{%c_i%}{\n}& call log %logger% E Failed-to-get-direct-link& pause>nul & ECHO.Retrying... & goto getlzdirectlink-pswd
set link_direct="%link_direct%"
call log %logger% I Direct-link-obtained:%link_direct%
goto :eof


:startdl
call log %logger% I About-to-download-link-to-%tmpdir%\dl\bffdl.tmp:
echo.%link_direct% >>%logfile%
if exist %tmpdir%\dl rd /s /q %tmpdir%\dl 1>nul 2>>%logfile% || ECHOC {%c_e%}Delete %tmpdir%\dl failed{%c_i%}{\n}&& call log %logger% E Delete-%tmpdir%\dl-failed
md %tmpdir%\dl 1>nul 2>>%logfile% || ECHOC {%c_e%}Create %tmpdir%\dl failed{%c_i%}{\n}&& call log %logger% E Create-%tmpdir%\dl-failed
cd /d %tmpdir%\dl
aria2c.exe --max-concurrent-downloads=16 --max-connection-per-server=16 --split=16 --file-allocation=none --out=bffdl.tmp %link_direct% 1>>%logfile% 2>&1 || cd /d %framework_workspace%&& ECHOC {%c_e%}Download failed{%c_i%}{\n}&& call log %logger% E This-download-failed&& set result=n&& goto :eof
cd /d %framework_workspace%
if not "%chkfield%"=="" find "%chkfield%" "%tmpdir%\dl\bffdl.tmp" 1>nul 2>nul || ECHOC {%c_e%}Verification failed,Specified characters not found,Download failed{%c_i%}{\n}&& call log %logger% E Verification-failed.Specified-characters-not-found:%chkfield%.Download-failed&& set result=n&& goto :eof
for /f "tokens=3 delims= " %%a in ('dir %tmpdir%\dl /-C /-N /A:-D ^| find "bffdl"') do set var=%%a
::if %var% LEQ 10240 (
::    find "code" "%tmpdir%\dl\bffdl.tmp" | find ": 400," 1>nul 2>nul && ECHOC {%c_e%}检验失败,发现报错,下载失败{%c_i%}{\n}&& call log %logger% E 检验失败.发现报错.下载失败&& set result=n&& goto :eof
::    find "code" "%tmpdir%\dl\bffdl.tmp" | find ": 201," 1>nul 2>nul && ECHOC {%c_e%}检验失败,发现报错,下载失败{%c_i%}{\n}&& call log %logger% E 检验失败.发现报错.下载失败&& set result=n&& goto :eof
::    find "path not found" "%tmpdir%\dl\bffdl.tmp" | find ":500," 1>nul 2>nul && ECHOC {%c_e%}检验失败,找不到云端路径,下载失败{%c_i%}{\n}&& call log %logger% E 检验失败.找不到云端路径.下载失败&& set result=n&& goto :eof
::    find "could not be found" "%tmpdir%\dl\bffdl.tmp" | find ":500," 1>nul 2>nul && ECHOC {%c_e%}检验失败,发现报错,下载失败{%c_i%}{\n}&& call log %logger% E 检验失败.发现报错.下载失败&& set result=n&& goto :eof
::    find "failed to get file" "%tmpdir%\dl\bffdl.tmp" | find ":500," 1>nul 2>nul && ECHOC {%c_e%}检验失败,找不到云端文件,下载失败{%c_i%}{\n}&& call log %logger% E 检验失败.找不到云端文件.下载失败&& set result=n&& goto :eof
::    find "Loading storage, please wait" "%tmpdir%\dl\bffdl.tmp" | find ":500," 1>nul 2>nul && ECHOC {%c_e%}检验失败,云存储还未加载完毕,下载失败{%c_i%}{\n}&& call log %logger% E 检验失败.云存储还未加载完毕.下载失败&& set result=n&& goto :eof)
move /Y %tmpdir%\dl\bffdl.tmp %filepath% 1>>%logfile% 2>&1 || ECHOC {%c_e%}Move failed{%c_i%}{\n}&& call log %logger% E Move-failed&& set result=n&& goto :eof
set result=y& call log %logger% I This-download-succeeded
goto :eof






:FATAL
ECHO. & if exist tool\Win\ECHOC.exe (tool\Win\ECHOC {%c_e%}Sorry, the script encountered an error, cannot continue. Please check the log. {%c_h%}Press any key to exit...{%c_i%}{\n}& pause>nul & EXIT) else (ECHO.Sorry, the script encountered an error, cannot continue. Press any key to exit...& pause>nul & EXIT)
