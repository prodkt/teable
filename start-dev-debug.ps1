# Debug script to start Teable dev server and capture all output
Write-Host "=== Starting Teable Dev Server (Debug Mode) ===" -ForegroundColor Cyan
Write-Host ""

# Kill any existing node processes
Write-Host "[1/3] Stopping any existing node processes..." -ForegroundColor Yellow
Get-Process node -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3
Write-Host "✓ Clean slate" -ForegroundColor Green

# Check Docker services
Write-Host "`n[2/3] Checking Docker services..." -ForegroundColor Yellow
$postgres = docker ps --filter "name=teable-postgres" --filter "health=healthy" --format "{{.Names}}"
if ($postgres) {
    Write-Host "✓ PostgreSQL is healthy" -ForegroundColor Green
} else {
    Write-Host "❌ PostgreSQL is not running or not healthy!" -ForegroundColor Red
    Write-Host "   Run: .\docker-compose-windows.ps1 up" -ForegroundColor Gray
    exit 1
}

# Set environment
Write-Host "`n[3/3] Starting development server..." -ForegroundColor Yellow
Write-Host "Working directory: apps\nestjs-backend" -ForegroundColor Gray
Write-Host "Output will be saved to: dev-server.log" -ForegroundColor Gray
Write-Host ""

Push-Location "apps\nestjs-backend"

$env:NODE_ENV = "development"

Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Cyan
Write-Host "===================================`n" -ForegroundColor Cyan

# Run and capture output
pnpm dev 2>&1 | Tee-Object -FilePath "..\..\dev-server.log"

Pop-Location

