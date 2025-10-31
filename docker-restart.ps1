# Wrapper script for pnpm - calls main script with -Force to skip prompts
& "$PSScriptRoot\docker-compose-windows.ps1" -Action restart -Force
