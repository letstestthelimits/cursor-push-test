@echo off
setlocal EnableExtensions

if "%~1"=="" (
  echo Usage: cursor-agent.cmd ^<prompt...^>
  exit /b 1
)

wsl --cd /mnt/c/Users/letst/clawd --exec /home/letst/.local/bin/agent --print "%*"

endlocal
