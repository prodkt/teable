# Teable PostgreSQL Setup Script for Windows
# This script sets up PostgreSQL mode since the Makefile doesn't work properly on Windows

Write-Host "=== Teable PostgreSQL Setup for Windows ===" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check if Docker containers are running
Write-Host "[1/4] Checking Docker services..." -ForegroundColor Yellow
$postgres = docker ps --filter "name=teable-postgres" --filter "status=running" --format "{{.Names}}"
$cache = docker ps --filter "name=teable-cache" --filter "status=running" --format "{{.Names}}"

if (-not $postgres) {
    Write-Host "❌ PostgreSQL container is not running!" -ForegroundColor Red
    Write-Host "   Start it with: .\docker-compose-windows.ps1 up" -ForegroundColor Gray
    exit 1
}

if (-not $cache) {
    Write-Host "⚠️  Redis cache is not running (optional)" -ForegroundColor Yellow
}

Write-Host "✓ PostgreSQL is running" -ForegroundColor Green

# Step 2: Wait for PostgreSQL to be healthy
Write-Host "`n[2/4] Waiting for PostgreSQL to be healthy..." -ForegroundColor Yellow
$maxWait = 30
$waited = 0
while ($waited -lt $maxWait) {
    $health = docker inspect -f '{{.State.Health.Status}}' teable-postgres 2>$null
    if ($health -eq 'healthy') {
        Write-Host "✓ PostgreSQL is healthy" -ForegroundColor Green
        break
    }
    Start-Sleep -Seconds 2
    $waited += 2
    Write-Host "  Waiting... ($waited/$maxWait seconds)" -ForegroundColor Gray
}

if ($waited -ge $maxWait) {
    Write-Host "❌ PostgreSQL did not become healthy in time" -ForegroundColor Red
    Write-Host "   Check logs with: docker logs teable-postgres" -ForegroundColor Gray
    exit 1
}

# Step 3: Generate Prisma schema
Write-Host "`n[3/4] Generating Prisma schema..." -ForegroundColor Yellow
Push-Location ".\packages\db-main-prisma"
$schema = '{ "PRISMA_PROVIDER": "postgres" }' | pnpm mustache - ./prisma/template.prisma
$schema | Out-File -FilePath ./prisma/postgres/schema.prisma -Encoding UTF8
Pop-Location
Write-Host "✓ Schema generated" -ForegroundColor Green

# Step 4: Run migrations
Write-Host "`n[4/4] Running database migrations..." -ForegroundColor Yellow
Push-Location ".\packages\db-main-prisma"

# Set environment variable
$env:PRISMA_DATABASE_URL = "postgresql://teable:teable@127.0.0.1:5432/teable?schema=public&statement_cache_size=1"

# Generate Prisma Client
pnpm prisma generate --schema ./prisma/postgres/schema.prisma

# Run migrations
pnpm prisma migrate deploy --schema ./prisma/postgres/schema.prisma

Pop-Location

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n✅ PostgreSQL setup complete!" -ForegroundColor Green
    Write-Host "`nYou can now start the development server:" -ForegroundColor Cyan
    Write-Host "  cd apps\nestjs-backend" -ForegroundColor White
    Write-Host "  pnpm dev" -ForegroundColor White
    Write-Host "`n(This starts both backend and frontend with hot reload)" -ForegroundColor Gray
} else {
    Write-Host "`n❌ Migration failed!" -ForegroundColor Red
    Write-Host "   Check the error messages above" -ForegroundColor Gray
    exit 1
}

