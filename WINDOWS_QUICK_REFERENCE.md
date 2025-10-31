# Teable Windows Quick Reference

## 🚀 Essential Commands

### Docker Services

```powershell
# Start all Docker services
pnpm run docker:up

# Stop Docker services (keeps data)
pnpm run docker:down

# Restart Docker services (to reload env changes)
pnpm run docker:restart

# Check status
pnpm run docker:status

# View logs
pnpm run docker:logs
```

### Development Server

```powershell
# Start development (from root directory)
cd apps\nestjs-backend
pnpm dev

# Then visit: http://localhost:3000
```

### Alternative: Direct Script Usage

```powershell
# Interactive mode (prompts before removing data)
.\docker-compose-windows.ps1 up
.\docker-compose-windows.ps1 down
.\docker-compose-windows.ps1 restart
.\docker-compose-windows.ps1 status
.\docker-compose-windows.ps1 logs
.\docker-compose-windows.ps1 clean    # Removes all data!

# Specific service
.\docker-compose-windows.ps1 logs teable-postgres
```

## 📋 Complete Startup Sequence

```powershell
# 1. Start Docker services
pnpm run docker:up

# 2. Wait ~20 seconds for services to be healthy
pnpm run docker:status

# 3. Start development server
cd apps\nestjs-backend
pnpm dev

# 4. Visit http://localhost:3000
```

## 🔧 Configuration Files

### Docker Environment

**Location:** `dockers/.env`

```env
POSTGRES_DB=teable
POSTGRES_USER=teable
POSTGRES_PASSWORD=teable
REDIS_PASSWORD=teable
MINIO_ACCESS_KEY=teable
MINIO_SECRET_KEY=teable
```

### Application Environment

**Location:** `apps/nextjs-app/.env.development`

```env
PRISMA_DATABASE_URL=postgresql://teable:teable@127.0.0.1:5432/teable?schema=public&statement_cache_size=1
PUBLIC_ORIGIN=http://localhost:3000
NEXTJS_DIR=D:/teable/apps/nextjs-app
SOCKET_PORT=3001
REDIS_HOST=127.0.0.1
REDIS_PORT=6379
REDIS_PASSWORD=teable
STORAGE_PREFIX=http://127.0.0.1:9000
MINIO_ACCESS_KEY=teable
MINIO_SECRET_KEY=teable
```

## ⚙️ Service Ports

| Service       | Port | URL                   |
| ------------- | ---- | --------------------- |
| Teable App    | 3000 | http://localhost:3000 |
| WebSocket     | 3001 | ws://localhost:3001   |
| PostgreSQL    | 5432 | localhost:5432        |
| Redis         | 6379 | localhost:6379        |
| MinIO API     | 9000 | http://localhost:9000 |
| MinIO Console | 9001 | http://localhost:9001 |

## 🐛 Common Issues & Solutions

### Issue: Containers won't stop

```powershell
# Force stop all teable containers
docker stop $(docker ps -q --filter "name=teable-")
docker rm $(docker ps -aq --filter "name=teable-")
```

### Issue: Port already in use

```powershell
# Find what's using port 3000
netstat -ano | findstr :3000

# Kill the process (replace PID with actual number)
Stop-Process -Id <PID> -Force
```

### Issue: Database connection failed

```powershell
# Check PostgreSQL is healthy
pnpm run docker:status

# View PostgreSQL logs
.\docker-compose-windows.ps1 logs teable-postgres

# Restart PostgreSQL
docker restart teable-postgres
```

### Issue: Need to reload environment variables

```powershell
# After changing dockers/.env
pnpm run docker:restart
```

### Issue: Dev server won't start

```powershell
# Kill all node processes
Get-Process node | Stop-Process -Force

# Restart dev server
cd apps\nestjs-backend
pnpm dev
```

## 🗂️ Project Structure

```
teable/
├── apps/
│   ├── nextjs-app/           # Frontend (Next.js)
│   │   └── .env.development  # App configuration
│   └── nestjs-backend/       # Backend (NestJS)
│       └── pnpm dev          # Run from here!
├── dockers/
│   ├── .env                  # Docker service config
│   ├── database-postgres.yml
│   ├── cache-redis.yml
│   └── storage-minio.yml
├── packages/
│   └── db-main-prisma/       # Database schemas & migrations
└── docker-compose-windows.ps1 # Main Docker management script
```

## 📚 Documentation Files

| File                                  | Purpose         | When to Use          |
| ------------------------------------- | --------------- | -------------------- |
| **WINDOWS_QUICK_REFERENCE.md** (this) | Quick commands  | Daily reference      |
| **WINDOWS_SETUP.md**                  | Complete guide  | First-time setup     |
| **SETUP_SUMMARY.md**                  | What was fixed  | Understanding issues |
| **START_DEV_WINDOWS.md**              | Troubleshooting | When things break    |

## 🎯 Daily Workflow

### Morning - Start Development

```powershell
# 1. Start services
pnpm run docker:up

# 2. Wait for healthy status
pnpm run docker:status

# 3. Start dev server
cd apps\nestjs-backend
pnpm dev

# 4. Code away!
```

### Evening - Stop Everything

```powershell
# 1. Stop dev server (Ctrl+C in terminal)

# 2. Stop Docker services
pnpm run docker:down
```

## 🔄 After Changing Environment

```powershell
# 1. Edit dockers/.env or apps/nextjs-app/.env.development

# 2. Restart Docker services
pnpm run docker:restart

# 3. Restart dev server
# Ctrl+C to stop
cd apps\nestjs-backend
pnpm dev
```

## 🧹 Clean Up

```powershell
# Remove all containers and data (DESTRUCTIVE!)
.\docker-compose-windows.ps1 clean

# Or manually
docker compose --env-file ./dockers/.env -f ./dockers/networks.yml -f ./dockers/database-postgres.yml -f ./dockers/cache-redis.yml -f ./dockers/storage-minio.yml down -v
```

## ✅ Verification Checklist

Before starting dev server, ensure:

- [ ] Docker Desktop is running
- [ ] Services are up: `pnpm run docker:status`
- [ ] PostgreSQL shows "(healthy)"
- [ ] Redis shows "(healthy)"
- [ ] Config files exist in `apps/nestjs-backend/`:
  - [ ] `next-i18next.config.js`
  - [ ] `next.config.js`

## 💡 Pro Tips

1. **Use pnpm commands** - Easier than running scripts directly
2. **Check status often** - `pnpm run docker:status`
3. **View logs** - `.\docker-compose-windows.ps1 logs <service-name>`
4. **Restart to reload env** - `pnpm run docker:restart`
5. **Keep terminals organized** - One for Docker logs, one for dev server

## 🆘 Emergency Reset

If everything is broken:

```powershell
# 1. Stop all node processes
Get-Process node | Stop-Process -Force

# 2. Clean Docker
.\docker-compose-windows.ps1 clean

# 3. Restart fresh
pnpm run docker:up
.\setup-postgres-windows.ps1
cd apps\nestjs-backend
pnpm dev
```

## 📖 More Help

- Detailed setup: [WINDOWS_SETUP.md](./WINDOWS_SETUP.md)
- What was fixed: [SETUP_SUMMARY.md](./SETUP_SUMMARY.md)
- Troubleshooting: [START_DEV_WINDOWS.md](./START_DEV_WINDOWS.md)
