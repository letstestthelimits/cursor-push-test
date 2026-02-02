@echo off
setlocal EnableExtensions
if "%~1"=="" ( echo Usage: cursor-ask.cmd ^<prompt...^> & exit /b 1 )

wsl --cd /mnt/c/Users/letst/clawd --exec timeout 300s /home/letst/.local/bin/agent ^
  --print --output-format json --mode ask --model sonnet-4.5 "%*"

endlocal
