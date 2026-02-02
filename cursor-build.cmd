@echo off
setlocal EnableExtensions
if "%~1"=="" ( echo Usage: cursor-build.cmd ^<prompt...^> & exit /b 1 )

REM Build mode: allow shell + git/gh + filesystem edits reliably.
REM -f              = force allow commands unless explicitly denied
REM --sandbox disabled = remove sandbox limitations that can block git/gh
REM timeout 300s     = hard stop if it hangs

wsl --cd /mnt/c/Users/letst/clawd --exec timeout 300s /home/letst/.local/bin/agent ^
  --print --output-format json -f --sandbox disabled --model composer-1 "%*"

endlocal
