# Teable Docker Compose Helper for Windows
# This script wraps docker compose commands since the Makefile doesn't work properly on Windows

param(
    [Parameter(Mandatory=$true, Position=0)]
    [ValidateSet('up', 'down', 'restart', 'status', 'logs', 'clean')]
    [string]$Action,
    
    [Parameter(Position=1, ValueFromRemainingArguments=$true)]
    [string[]]$Services,
    
    [switch]$Force  # Skip prompts (for use with pnpm)
)

$ComposeFiles = @(
    "./dockers/networks.yml",
    "./dockers/database-postgres.yml", 
    "./dockers/cache-redis.yml",
    "./dockers/storage-minio.yml"
)

$ComposeArgs = @("--env-file", "./dockers/.env") + ($ComposeFiles | ForEach-Object { "-f", $_ })

function Show-Status {
    Write-Host "`n=== Teable Services Status ===" -ForegroundColor Cyan
    docker ps --filter "name=teable-" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

function Show-Logs {
    $service = if ($Services) { $Services[0] } else { "teable-postgres" }
    Write-Host "`n=== Logs for $service ===" -ForegroundColor Cyan
    docker logs $service --tail 50 -f
}

switch ($Action) {
    'up' {
        Write-Host "Starting Teable services..." -ForegroundColor Green
        docker compose @ComposeArgs up -d $Services
        if ($LASTEXITCODE -eq 0) {
            Start-Sleep -Seconds 5
            Show-Status
            Write-Host "`nWait for services to become healthy before running migrations" -ForegroundColor Yellow
            Write-Host "Run: .\docker-compose-windows.ps1 status" -ForegroundColor Gray
        } else {
            Write-Host "Error starting services" -ForegroundColor Red
            exit 1
        }
    }
    
    'down' {
        Write-Host "Stopping Teable services..." -ForegroundColor Yellow
        if ($Force) {
            docker compose @ComposeArgs down
            Write-Host "Services stopped (volumes preserved)" -ForegroundColor Green
        } else {
            $confirm = Read-Host "Remove volumes (will delete data)? (y/N)"
            if ($confirm -eq 'y') {
                docker compose @ComposeArgs down -v
                Write-Host "Services stopped and volumes removed" -ForegroundColor Red
            } else {
                docker compose @ComposeArgs down
                Write-Host "Services stopped (volumes preserved)" -ForegroundColor Green
            }
        }
    }
    
    'restart' {
        Write-Host "Restarting Teable services..." -ForegroundColor Yellow
        docker compose @ComposeArgs restart $Services
        Start-Sleep -Seconds 5
        Show-Status
    }
    
    'status' {
        Show-Status
    }
    
    'logs' {
        Show-Logs
    }
    
    'clean' {
        Write-Host "WARNING: This will REMOVE ALL DATA!" -ForegroundColor Red
        if ($Force) {
            docker compose @ComposeArgs down -v
            Write-Host "All services and data removed" -ForegroundColor Green
        } else {
            $confirm = Read-Host "Are you sure? Type 'yes' to confirm"
            if ($confirm -eq 'yes') {
                docker compose @ComposeArgs down -v
                Write-Host "All services and data removed" -ForegroundColor Green
            } else {
                Write-Host "Cancelled" -ForegroundColor Yellow
            }
        }
    }
}

