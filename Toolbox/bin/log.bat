::ÐÞ¸Ä: n

::call log %logger% I ÎÄ×Ö
::                  W
::                  E
::                  F

@ECHO OFF
if "%framework_log%"=="n" goto :eof
SETLOCAL
for /f %%a in ('gettime.exe') do set logtext=%%a [%2] %1 %3
if not "%logfile%"=="" (if not "%logfile%"=="nul" echo.%logtext% >>%logfile% & ENDLOCAL & goto :eof)
ECHO.%logtext% & ENDLOCAL & goto :eof


:FATAL
ECHO. & if exist tool\Win\ECHOC.exe (tool\Win\ECHOC {%c_e%}Sorry, the script encountered an error, cannot continue. Please check the log. {%c_h%}Press any key to exit...{%c_i%}{\n}& pause>nul & EXIT) else (ECHO.Sorry, the script encountered an error, cannot continue. Press any key to exit...& pause>nul & EXIT)
