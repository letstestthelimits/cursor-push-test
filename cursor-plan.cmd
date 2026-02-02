@echo off
setlocal EnableExtensions
if "%~1"=="" ( echo Usage: cursor-plan.cmd ^<prompt...^> & exit /b 1 )

wsl --cd /mnt/c/Users/letst/clawd --exec timeout 300s /home/letst/.local/bin/agent ^
  --print --output-format json --mode plan --model sonnet-4.5 "%*"

endlocal
