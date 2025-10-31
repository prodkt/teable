# Starting Teable Development Server on Windows

## 🐛 Troubleshooting Common Issues

### Issue 1: bcrypt Module Not Found

**Error:** `Cannot find module 'bcrypt_lib.node'`

**Solution:**

```powershell
# Approve build scripts for native modules
pnpm approve-builds
# Select: bcrypt, @prisma/engines, @swc/core, sharp

# Rebuild dependencies
pnpm install
```

### Issue 2: PUBLIC_ORIGIN Required

**Error:** `Config validation error: "PUBLIC_ORIGIN" is required`

**Solution:** Already fixed! The env files now include `PUBLIC_ORIGIN=http://localhost:3000`

## ✅ Complete Setup Process

### Step 1: Prerequisites

Ensure you have:

- ✅ Docker containers running (`.\docker-compose-windows.ps1 up`)
- ✅ Database migrated (`.\setup-postgres-windows.ps1`)
- ✅ Native modules built (`pnpm approve-builds` - select bcrypt, @prisma/engines, @swc/core, sharp)

### Step 2: Verify Environment Files

Check that `apps\nextjs-app\.env.development` contains:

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

# Application
PUBLIC_ORIGIN=http://localhost:3000

# Next.js
NEXT_PUBLIC_BUILD_VERSION=dev
```

### Step 3: Start Development Server

```powershell
cd apps\nestjs-backend
$env:NODE_ENV="development"
pnpm dev
```

Wait for the compilation to complete. You should see:

- `webpack compiled successfully`
- Backend server starting on port 3000
- Frontend Next.js server starting

Then visit: **http://localhost:3000**

## 🔍 Checking If It's Running

```powershell
# Check if port 3000 is listening
netstat -ano | findstr ":3000"

# Check node processes
Get-Process node | Select-Object Id, StartTime

# View backend logs (if running)
Get-Content apps\nestjs-backend\logs\*.log -Tail 50
```

## 🛑 Stop Development Server

Press `Ctrl+C` in the terminal where `pnpm dev` is running, or:

```powershell
# Find and kill the node process on port 3000
$process = Get-NetTCPConnection -LocalPort 3000 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess
if ($process) {
    Stop-Process -Id $process -Force
}
```

## 📝 Environment Variables Reference

### Required Variables

| Variable              | Value                                                                                   | Purpose                |
| --------------------- | --------------------------------------------------------------------------------------- | ---------------------- |
| `PRISMA_DATABASE_URL` | `postgresql://teable:teable@127.0.0.1:5432/teable?schema=public&statement_cache_size=1` | Database connection    |
| `PUBLIC_ORIGIN`       | `http://localhost:3000`                                                                 | Application public URL |

### Optional Variables

| Variable                 | Default       | Purpose                              |
| ------------------------ | ------------- | ------------------------------------ |
| `PORT`                   | `3000`        | Backend port                         |
| `NODE_ENV`               | `development` | Environment mode                     |
| `LOG_LEVEL`              | `info`        | Logging level                        |
| `BACKEND_CACHE_PROVIDER` | `sqlite`      | Cache provider (memory/sqlite/redis) |
| `REDIS_HOST`             | `127.0.0.1`   | Redis host                           |
| `REDIS_PORT`             | `6379`        | Redis port                           |
| `REDIS_PASSWORD`         | `teable`      | Redis password                       |

## 🔧 Alternative: Run Without Hot Reload

If the dev server keeps failing, try running in production mode:

```powershell
# Build everything
cd D:\teable
pnpm g:build

# Start backend
cd apps\nestjs-backend
$env:NODE_ENV="production"
$env:PRISMA_DATABASE_URL="postgresql://teable:teable@127.0.0.1:5432/teable?schema=public&statement_cache_size=1"
$env:PUBLIC_ORIGIN="http://localhost:3000"
node dist\index.js
```

## ❓ Still Not Working?

1. **Check Docker services**:

   ```powershell
   .\docker-compose-windows.ps1 status
   ```

2. **Check database connection**:

   ```powershell
   docker exec -it teable-postgres psql -U teable -d teable -c "\dt"
   ```

3. **Check for port conflicts**:

   ```powershell
   netstat -ano | findstr ":3000"
   netstat -ano | findstr ":5432"
   ```

4. **View detailed logs**:

   ```powershell
   cd apps\nestjs-backend
   pnpm dev 2>&1 | Tee-Object -FilePath dev.log
   ```

5. **Reset everything**:

   ```powershell
   # Stop all services
   .\docker-compose-windows.ps1 down

   # Clean node modules
   Remove-Item node_modules -Recurse -Force
   pnpm install
   pnpm approve-builds  # Select bcrypt, @prisma/engines, @swc/core, sharp
   pnpm install

   # Restart Docker
   .\docker-compose-windows.ps1 up
   .\setup-postgres-windows.ps1

   # Try dev again
   cd apps\nestjs-backend
   pnpm dev
   ```

## 📚 Next Steps

Once the server is running:

- Visit http://localhost:3000 to see the application
- Check the Swagger API docs at http://localhost:3000/api-docs (if enabled)
- Make changes to code and watch hot reload in action
