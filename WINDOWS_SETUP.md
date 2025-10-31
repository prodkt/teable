# Teable Setup Guide for Windows

**Important:** The Makefile in this project doesn't work properly on Windows. This guide provides Windows-specific instructions.

## Quick Start for Windows Users

### Prerequisites

- Docker Desktop for Windows (running)
- Node.js 20.9.0+
- pnpm (via corepack)
- PowerShell

### Step 1: Install Dependencies

```powershell
pnpm install
```

### Step 2: Start Docker Services

We've provided a PowerShell helper script since the Makefile doesn't work on Windows:

```powershell
# Start all services
pnpm run docker:up

# Check status
pnpm run docker:status

# Wait for services to show as "healthy" (usually 15-30 seconds)
```

### Step 3: Setup PostgreSQL Database

Use the Windows setup script:

```powershell
.\setup-postgres-windows.ps1
```

This script will:

1. Check that PostgreSQL is running
2. Wait for it to be healthy
3. Generate Prisma schema
4. Run all database migrations

### Step 4: Start Development

```powershell
# Start dev server (starts both frontend and backend)
cd apps\nestjs-backend
pnpm dev
```

Visit http://localhost:3000

**Note:** The backend dev server automatically starts the Next.js frontend with hot reload enabled.

## PowerShell Helper Scripts

### `docker-compose-windows.ps1`

Wrapper for docker compose commands:

```powershell
# Start services
.\docker-compose-windows.ps1 up

# Start specific service
.\docker-compose-windows.ps1 up teable-postgres

# Check status
.\docker-compose-windows.ps1 status

# View logs
.\docker-compose-windows.ps1 logs

# Restart services
.\docker-compose-windows.ps1 restart

# Stop services (keeps data)
.\docker-compose-windows.ps1 down

# Remove everything (deletes data!)
.\docker-compose-windows.ps1 clean
```

### `setup-postgres-windows.ps1`

Sets up PostgreSQL database (generates schema + runs migrations).

```powershell
.\setup-postgres-windows.ps1
```

## Manual Docker Compose Commands

If you prefer not to use the scripts:

```powershell
# Start services
docker compose `
  --env-file ./dockers/.env `
  -f ./dockers/networks.yml `
  -f ./dockers/database-postgres.yml `
  -f ./dockers/cache-redis.yml `
  -f ./dockers/storage-minio.yml `
  up -d

# Stop services
docker compose `
  --env-file ./dockers/.env `
  -f ./dockers/networks.yml `
  -f ./dockers/database-postgres.yml `
  -f ./dockers/cache-redis.yml `
  -f ./dockers/storage-minio.yml `
  down

# Stop and remove data
docker compose `
  --env-file ./dockers/.env `
  -f ./dockers/networks.yml `
  -f ./dockers/database-postgres.yml `
  -f ./dockers/cache-redis.yml `
  -f ./dockers/storage-minio.yml `
  down -v
```

## Manual PostgreSQL Setup

If you prefer to run migrations manually:

```powershell
# Set environment variable
$env:PRISMA_DATABASE_URL = "postgresql://teable:teable@127.0.0.1:5432/teable?schema=public&statement_cache_size=1"

# Go to prisma package
cd packages\db-main-prisma

# Generate schema
echo '{ "PRISMA_PROVIDER": "postgres" }' | pnpm mustache - ./prisma/template.prisma | Out-File -FilePath ./prisma/postgres/schema.prisma -Encoding UTF8

# Generate Prisma Client
pnpm prisma generate --schema ./prisma/postgres/schema.prisma

# Run migrations
pnpm prisma migrate deploy --schema ./prisma/postgres/schema.prisma

# Go back to root
cd ..\..
```

## Configuration Files

### Docker Services Configuration

Edit `dockers/.env` to customize:

```env
# Network
NETWORK_MODE=teablenet

# PostgreSQL
POSTGRES_DB=teable
POSTGRES_USER=teable
POSTGRES_PASSWORD=teable

# Redis
REDIS_PASSWORD=teable

# MinIO
MINIO_ACCESS_KEY=teable
MINIO_SECRET_KEY=teable

# Timezone
TIMEZONE=UTC
```

### Application Configuration

The app configuration is in `apps/nextjs-app/.env.development`:

```env
# Database
PRISMA_DATABASE_URL=postgresql://teable:teable@127.0.0.1:5432/teable?schema=public&statement_cache_size=1

# Redis
REDIS_HOST=127.0.0.1
REDIS_PORT=6379
REDIS_PASSWORD=teable

# MinIO/Storage
STORAGE_PREFIX=http://127.0.0.1:9000
MINIO_ACCESS_KEY=teable
MINIO_SECRET_KEY=teable

# Next.js
NEXT_PUBLIC_BUILD_VERSION=dev
```

## Common Issues

### Issue: Port Already in Use

If ports 5432, 6379, 9000, or 9001 are in use:

```powershell
# Check what's using the port
netstat -ano | findstr :5432

# Stop the process or change ports in docker compose files
```

### Issue: Authentication Failed

This usually means:

1. PostgreSQL was restarted but kept old password from volume
2. Solution: Remove volumes and recreate

```powershell
.\docker-compose-windows.ps1 clean
.\docker-compose-windows.ps1 up
.\setup-postgres-windows.ps1
```

### Issue: Containers Keep Restarting

Check logs:

```powershell
docker logs teable-postgres
docker logs teable-cache
docker logs teable-storage
```

### Issue: "Skipping initialization" in PostgreSQL logs

This means PostgreSQL found an existing database volume. If you changed the password, you need to remove the volume:

```powershell
.\docker-compose-windows.ps1 down
docker volume rm dockers_db_data
.\docker-compose-windows.ps1 up
```

## Windows Dev Drive Considerations

If you're using Windows Dev Drive (VHD):

- ✅ Docker volumes work normally
- ✅ WSL paths are accessible
- ⚠️ The Makefile runs through WSL but has path issues with Windows
- ✅ Use the PowerShell scripts instead

## SQLite Alternative (No Docker)

If you don't want to use Docker:

```powershell
# Generate SQLite schema
cd packages\db-main-prisma
echo '{ "PRISMA_PROVIDER": "sqlite" }' | pnpm mustache - ./prisma/template.prisma | Out-File -FilePath ./prisma/sqlite/schema.prisma -Encoding UTF8

# Generate client
pnpm prisma generate --schema ./prisma/sqlite/schema.prisma

# Run migrations
pnpm prisma migrate deploy --schema ./prisma/sqlite/schema.prisma

cd ..\..

# Start dev server (from backend directory)
cd apps\nestjs-backend
pnpm dev
```

## Testing

```powershell
# Run tests
pnpm test

# Run E2E tests (requires PostgreSQL running)
pnpm g:test-e2e
```

## Building Docker Images

For building production images (uses docker-bake.hcl):

```powershell
# Build for development
docker buildx bake

# Build and tag
$env:IMAGE_TAG = "v1.0.0"
docker buildx bake
```

## Getting Help

- **Scripts not working?** Make sure you're in PowerShell (not CMD)
- **Execution policy error?** Run: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`
- **Docker not starting?** Check Docker Desktop is running
- **Database errors?** Try `.\docker-compose-windows.ps1 clean` and start over

## Summary

**Why not use the Makefile on Windows?**

The Makefile:

- Uses bash syntax that doesn't work in PowerShell
- Expects Linux/macOS environment
- Has OS detection that doesn't support Windows (lines 99-105)

**Solution:**

Use the provided PowerShell scripts which wrap the same Docker Compose commands the Makefile would run, but in a Windows-compatible way.

## Additional Resources

- [GETTING_STARTED.md](./GETTING_STARTED.md) - General getting started guide
- [DEVELOPMENT.md](./DEVELOPMENT.md) - Development workflows
- [DOCKER_SETUP.md](./DOCKER_SETUP.md) - Docker architecture details
- [dockers/README.md](./dockers/README.md) - Docker compose file details
