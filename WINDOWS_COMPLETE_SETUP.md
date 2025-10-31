# Teable Windows Setup - Complete Guide

## 🎯 TL;DR - Start Here

**Windows Users:** The Makefile doesn't work. Use these commands instead:

```powershell
# Start Docker
pnpm run docker:up

# Setup database (first time)
.\setup-postgres-windows.ps1

# Start development
cd apps\nestjs-backend
pnpm dev

# Visit: http://localhost:3000
```

---

## 📚 All Available Commands

### Docker Management (via pnpm - easiest)

```powershell
pnpm run docker:up        # Start services
pnpm run docker:down      # Stop services (keeps data)
pnpm run docker:restart   # Restart services
pnpm run docker:status    # Check status
pnpm run docker:logs      # View logs
```

### Docker Management (via script - interactive)

```powershell
.\docker-compose-windows.ps1 up
.\docker-compose-windows.ps1 down      # Asks about removing data
.\docker-compose-windows.ps1 restart
.\docker-compose-windows.ps1 status
.\docker-compose-windows.ps1 logs [service-name]
.\docker-compose-windows.ps1 clean     # Asks for confirmation
```

### Database Setup

```powershell
# Initial setup or after schema changes
.\setup-postgres-windows.ps1
```

### Development Server

```powershell
# Start (from backend directory)
cd apps\nestjs-backend
pnpm dev

# Stop
# Press Ctrl+C in the terminal
```

---

## 📁 Important Files

### Scripts (in root directory)

| File                         | Purpose                          | Usage                                   |
| ---------------------------- | -------------------------------- | --------------------------------------- |
| `docker-compose-windows.ps1` | Main Docker management           | `.\docker-compose-windows.ps1 <action>` |
| `docker-up.ps1`              | Start services (non-interactive) | Called by `pnpm run docker:up`          |
| `docker-down.ps1`            | Stop services (non-interactive)  | Called by `pnpm run docker:down`        |
| `docker-restart.ps1`         | Restart services                 | Called by `pnpm run docker:restart`     |
| `setup-postgres-windows.ps1` | Database setup                   | `.\setup-postgres-windows.ps1`          |
| `start-dev-debug.ps1`        | Debug dev server issues          | `.\start-dev-debug.ps1`                 |

### Configuration Files

| File                                             | Purpose                | Edit When                                 |
| ------------------------------------------------ | ---------------------- | ----------------------------------------- |
| `dockers/.env`                                   | Docker services config | Changing PostgreSQL/Redis/MinIO passwords |
| `apps/nextjs-app/.env.development`               | App configuration      | Changing database URL, API keys, etc.     |
| `packages/db-main-prisma/prisma/template.prisma` | Database schema        | Adding/modifying tables                   |

### Documentation Files

| File                                      | Read When                        |
| ----------------------------------------- | -------------------------------- |
| **README_WINDOWS.md**                     | First time - quick overview      |
| **WINDOWS_QUICK_REFERENCE.md**            | Daily - command reference        |
| **WINDOWS_COMPLETE_SETUP.md** (this file) | Need full documentation          |
| **WINDOWS_SETUP.md**                      | Detailed setup & troubleshooting |
| **SETUP_SUMMARY.md**                      | Understanding what was fixed     |
| **START_DEV_WINDOWS.md**                  | Server won't start               |

---

## 🔑 All Passwords (Local Dev)

Everything uses `teable`:

```
PostgreSQL: teable / teable
Redis: teable
MinIO: teable / teable
```

**⚠️ Change before deploying anywhere!**

---

## 🛠️ How the Scripts Work

### docker-compose-windows.ps1 (Main Script)

- **Interactive mode:** Prompts before destructive actions
- **Non-interactive mode:** Use `-Force` flag to skip prompts
- **Supports:** up, down, restart, status, logs, clean

### Simple Wrapper Scripts

- `docker-up.ps1`, `docker-down.ps1`, `docker-restart.ps1`
- Call main script with `-Force` flag
- Used by `pnpm run docker:*` commands
- Non-interactive, safe for automation

---

## 🚨 Troubleshooting

### Docker containers won't start

```powershell
# Check Docker Desktop is running
docker version

# Check if network exists
docker network ls | findstr teablenet

# If not, create it
docker network create teablenet

# Try again
pnpm run docker:up
```

### Dev server errors

```powershell
# Check required config files exist
Test-Path apps\nestjs-backend\next-i18next.config.js
Test-Path apps\nestjs-backend\next.config.js

# If missing, copy them
Copy-Item apps\nextjs-app\next-i18next.config.js apps\nestjs-backend\
Copy-Item apps\nextjs-app\next.config.js apps\nestjs-backend\
```

### Prisma errors

```powershell
# Regenerate Prisma Client with Windows support
cd packages\db-main-prisma
pnpm prisma generate --schema ./prisma/postgres/schema.prisma
cd ..\..
```

### bcrypt errors

```powershell
# Approve build scripts
pnpm approve-builds
# Select: bcrypt, @prisma/engines, @swc/core, sharp

# Reinstall
pnpm install
```

### Complete reset

```powershell
# Nuclear option - starts completely fresh
Get-Process node | Stop-Process -Force
.\docker-compose-windows.ps1 clean
pnpm run docker:up
.\setup-postgres-windows.ps1
cd apps\nestjs-backend
pnpm dev
```

---

## 🎓 Understanding the Setup

### Why No Root docker-compose.yml?

The project uses **modular compose files** in `dockers/`:

- `networks.yml` - Network configuration
- `database-postgres.yml` - PostgreSQL
- `cache-redis.yml` - Redis
- `storage-minio.yml` - MinIO

These are combined by the scripts.

### Why Doesn't the Makefile Work?

Lines 99-105 in the Makefile only support Linux and macOS:

```makefile
ifeq ($(UNAME_S),Linux)
    DOCKER_GID ?= $(shell getent group docker | cut -d: -f 3)
else ifeq ($(UNAME_S),Darwin)
    DOCKER_GID ?= $(shell id -g)
else
    $(error Sorry, '${UNAME_S}' is not supported yet)
endif
```

Windows returns a different `uname` value, causing errors.

### Why Copy Config Files?

The backend runs from `apps/nestjs-backend` but Next.js config files are in `apps/nextjs-app`. The `NEXTJS_DIR` env var tells it where to find the Next.js app, but `next-i18next` looks for its config in the working directory, so we copy it.

### Why Prisma Needs Windows Target?

Prisma uses native binaries for database queries. The schema was generated in a Linux Docker container, so only had Linux binaries. We added `"windows"` to `binaryTargets` so it downloads Windows binaries too.

---

## ✅ What's Configured

- [x] Docker network (`teablenet`)
- [x] PostgreSQL database (56 migrations applied)
- [x] Redis cache
- [x] MinIO object storage
- [x] Prisma Client (with Windows binaries)
- [x] Next.js configuration files
- [x] Environment variables
- [x] pnpm scripts for easy management
- [x] PowerShell helper scripts
- [x] Comprehensive documentation

---

## 🚀 You're Ready!

Everything is set up. Just run:

```powershell
pnpm run docker:up
cd apps\nestjs-backend
pnpm dev
```

For daily commands, refer to [WINDOWS_QUICK_REFERENCE.md](./WINDOWS_QUICK_REFERENCE.md).

Happy coding! 🎉
