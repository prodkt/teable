# ✅ Teable Windows Setup - COMPLETE

## 🎊 Your Environment is Ready!

Everything has been configured and tested. You now have a **fully functional Windows development environment** for Teable!

---

## 🚀 How to Use (Start Here Every Time)

### Method 1: Using pnpm (Recommended)

```powershell
# Start Docker services
pnpm run docker:up

# Start development
cd apps\nestjs-backend
pnpm dev

# Visit: http://localhost:3000
```

### Method 2: Using Scripts Directly

```powershell
# Interactive mode (prompts before destructive actions)
.\docker-compose-windows.ps1 up
.\docker-compose-windows.ps1 status

# Non-interactive mode (no prompts)
.\docker-compose-windows.ps1 up -Force
.\docker-compose-windows.ps1 down -Force
```

---

## 📋 All Available Commands

| Action           | pnpm Command              | Direct Script                          |
| ---------------- | ------------------------- | -------------------------------------- |
| Start services   | `pnpm run docker:up`      | `.\docker-compose-windows.ps1 up`      |
| Stop services    | `pnpm run docker:down`    | `.\docker-compose-windows.ps1 down`    |
| Restart services | `pnpm run docker:restart` | `.\docker-compose-windows.ps1 restart` |
| Check status     | `pnpm run docker:status`  | `.\docker-compose-windows.ps1 status`  |
| View logs        | `pnpm run docker:logs`    | `.\docker-compose-windows.ps1 logs`    |
| Clean all data   | N/A                       | `.\docker-compose-windows.ps1 clean`   |

---

## 📁 Script Architecture

### Main Script

**`docker-compose-windows.ps1`** - The single source of truth

- Supports all docker operations
- Interactive by default (prompts before deleting data)
- Add `-Force` flag for non-interactive mode

### Wrapper Scripts (for pnpm)

- `docker-up.ps1` → Calls main script with `-Force`
- `docker-down.ps1` → Calls main script with `-Force`
- `docker-restart.ps1` → Calls main script with `-Force`

### Database Script

**`setup-postgres-windows.ps1`** - Sets up PostgreSQL database

- Generates schema from template
- Runs migrations
- Configures Prisma Client

### Debug Script

**`start-dev-debug.ps1`** - Helps debug dev server issues

- Captures full output to log file
- Checks prerequisites

---

## 🗺️ Documentation Map

### Quick Reference (Bookmark These)

1. **00_START_HERE_WINDOWS.md** - Your entry point
2. **WINDOWS_QUICK_REFERENCE.md** - Daily command cheat sheet

### Comprehensive Guides

3. **WINDOWS_COMPLETE_SETUP.md** - Everything explained
4. **WINDOWS_SETUP.md** - Detailed setup & troubleshooting

### Troubleshooting & History

5. **START_DEV_WINDOWS.md** - Dev server issues
6. **SETUP_SUMMARY.md** - What was wrong & fixed
7. **FINAL_SETUP_CHECKLIST.md** - This checklist

### General Guides (Linux/Mac focused but still useful)

8. **GETTING_STARTED.md** - General guide (has Windows warning)
9. **DEVELOPMENT.md** - Development workflows
10. **DOCKER_SETUP.md** - Docker architecture

---

## 🔧 Configuration Summary

### Docker Services (`dockers/.env`)

```env
POSTGRES_PASSWORD=teable
REDIS_PASSWORD=teable
MINIO_ACCESS_KEY=teable
MINIO_SECRET_KEY=teable
```

### Application (`apps/nextjs-app/.env.development`)

```env
PRISMA_DATABASE_URL=postgresql://teable:teable@127.0.0.1:5432/teable?schema=public&statement_cache_size=1
PUBLIC_ORIGIN=http://localhost:3000
NEXTJS_DIR=D:/teable/apps/nextjs-app
SOCKET_PORT=3001
```

### Prisma (`packages/db-main-prisma/prisma/template.prisma`)

```prisma
generator client {
  provider      = "prisma-client-js"
  binaryTargets = ["native", "debian-openssl-3.0.x", "windows"]
}
```

### Next.js Config (copied to backend)

- `apps/nestjs-backend/next-i18next.config.js` ← Copied
- `apps/nestjs-backend/next.config.js` ← Copied

---

## ✅ What's Configured & Working

- [x] Docker network (`teablenet`)
- [x] PostgreSQL 15.4 (port 5432, healthy)
- [x] Redis 7.2.4 (port 6379, healthy)
- [x] MinIO object storage (ports 9000-9001)
- [x] Database schema (56 migrations applied)
- [x] Prisma Client (with Windows binaries)
- [x] Native modules (bcrypt, @swc/core, sharp)
- [x] Environment variables (all required vars set)
- [x] Next.js configuration files
- [x] pnpm scripts (`docker:*`)
- [x] PowerShell helper scripts
- [x] Comprehensive Windows documentation

---

## 🎯 Makefile → Windows Command Mapping

| Makefile (doesn't work) | Windows Command (works!)                       |
| ----------------------- | ---------------------------------------------- |
| `make docker.up`        | `pnpm run docker:up`                           |
| `make docker.down`      | `pnpm run docker:down`                         |
| `make docker.status`    | `pnpm run docker:status`                       |
| `make docker.await`     | `pnpm run docker:status` (check for "healthy") |
| `make postgres.mode`    | `.\setup-postgres-windows.ps1`                 |
| `make sqlite.mode`      | Not needed on Windows (just run `pnpm dev`)    |

---

## 🔄 Common Workflows

### Daily Development

```powershell
# Morning
pnpm run docker:up
cd apps\nestjs-backend
pnpm dev

# Work on your code...

# Evening
# Ctrl+C to stop dev server
pnpm run docker:down
```

### After Changing Environment Variables

```powershell
# 1. Edit dockers/.env or apps/nextjs-app/.env.development
# 2. Restart services
pnpm run docker:restart

# 3. Restart dev server
# Ctrl+C then
cd apps\nestjs-backend
pnpm dev
```

### After Database Schema Changes

```powershell
# 1. Edit packages/db-main-prisma/prisma/template.prisma
# 2. Run setup script
.\setup-postgres-windows.ps1

# 3. Restart dev server
```

---

## 🐛 Troubleshooting Quick Fixes

### "Cannot find module bcrypt"

```powershell
pnpm approve-builds  # Select: bcrypt, @prisma/engines, @swc/core, sharp
pnpm install
```

### "PUBLIC_ORIGIN required"

Already fixed in `.env.development`

### "next-i18next config not found"

```powershell
Copy-Item apps\nextjs-app\next-i18next.config.js apps\nestjs-backend\
Copy-Item apps\nextjs-app\next.config.js apps\nestjs-backend\
```

### "Prisma Query Engine not found for Windows"

Already fixed in `template.prisma` (includes `"windows"` binary target)

### Port 3000 already in use

```powershell
netstat -ano | findstr :3000
Stop-Process -Id <PID> -Force
```

### Everything is broken

```powershell
# Nuclear reset
Get-Process node | Stop-Process -Force
.\docker-compose-windows.ps1 clean -Force
pnpm run docker:up
.\setup-postgres-windows.ps1
cd apps\nestjs-backend
pnpm dev
```

---

## 📖 Need More Info?

**Quick commands?** → [WINDOWS_QUICK_REFERENCE.md](./WINDOWS_QUICK_REFERENCE.md)

**Full setup guide?** → [WINDOWS_COMPLETE_SETUP.md](./WINDOWS_COMPLETE_SETUP.md)

**Something broken?** → [START_DEV_WINDOWS.md](./START_DEV_WINDOWS.md)

---

## ✨ You're Done!

Everything is set up and documented. Just run:

```powershell
pnpm run docker:up
cd apps\nestjs-backend
pnpm dev
```

**Happy coding! 🚀**
