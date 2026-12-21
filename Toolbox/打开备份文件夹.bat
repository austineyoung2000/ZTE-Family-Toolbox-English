@ECHO OFF

if exist bin\conf\user.bat (call bin\conf\user.bat) else (ECHO.Cannot find bin\conf\user.bat & pause & EXIT)

if exist bin\res\%product%\bak (start bin\res\%product%\bak) else (’“≤ªµΩbin\res\%product%\bak & pause & EXIT)

EXIT
