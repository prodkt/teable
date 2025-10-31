# ✅ Teable Windows Setup - Final Checklist

## 🎉 Congratulations!

Your Teable development environment is fully set up and working on Windows!

---

## ✅ What's Been Fixed

- [x] **Makefile doesn't work on Windows** → Created PowerShell scripts
- [x] **Docker services not starting** → Created `pnpm run docker:*` commands
- [x] **Missing environment files** → Created all `.env` files with correct passwords
- [x] **PostgreSQL password mismatch** → Reset volumes with correct password `teable`
- [x] **Database not migrated** → Applied all 56 migrations successfully
- [x] **bcrypt native module error** → Approved build scripts
- [x] **Prisma missing Windows binaries** → Added `"windows"` to binaryTargets
- [x] **PUBLIC_ORIGIN required** → Added to env files
- [x] **NEXTJS_DIR path wrong** → Set to absolute path `D:/teable/apps/nextjs-app`
- [x] **SOCKET_PORT missing** → Set to 3001 for WebSocket
- [x] **next-i18next config not found** → Copied config files to backend directory
- [x] **pnpm docker commands hanging** → Added `-Force` flag for non-interactive mode

---

## 📋 Your Working Commands

### Recommended (pnpm commands)

```powershell
pnpm run docker:up        # Start Docker services
pnpm run docker:down      # Stop Docker services
pnpm run docker:restart   # Restart services
pnpm run docker:status    # Check status
```

### Alternative (direct scripts)

```powershell
.\docker-compose-windows.ps1 up      # Interactive
.\docker-compose-windows.ps1 down    # Interactive (prompts)
.\docker-compose-windows.ps1 status
.\setup-postgres-windows.ps1          # Database setup
```

### Development

```powershell
cd apps\nestjs-backend
pnpm dev
# Visit: http://localhost:3000
```

---

## 📁 Files Created

### PowerShell Scripts

- ✅ `docker-compose-windows.ps1` - Main Docker management (supports -Force flag)
- ✅ `docker-up.ps1` - Non-interactive wrapper for pnpm
- ✅ `docker-down.ps1` - Non-interactive wrapper for pnpm
- ✅ `docker-restart.ps1` - Non-interactive wrapper for pnpm
- ✅ `setup-postgres-windows.ps1` - Database setup & migration
- ✅ `start-dev-debug.ps1` - Debug helper

### Documentation

- ✅ `README_WINDOWS.md` - Start here
- ✅ `WINDOWS_QUICK_REFERENCE.md` - Daily command reference
- ✅ `WINDOWS_COMPLETE_SETUP.md` - Complete guide (this file)
- ✅ `WINDOWS_SETUP.md` - Detailed setup & troubleshooting
- ✅ `SETUP_SUMMARY.md` - What was wrong & how we fixed it
- ✅ `START_DEV_WINDOWS.md` - Dev server troubleshooting
- ✅ `FINAL_SETUP_CHECKLIST.md` - This checklist

### Configuration

- ✅ `dockers/.env` - Docker service credentials
- ✅ `dockers/.env.example` - Template
- ✅ `apps/nextjs-app/.env.development` - App configuration
- ✅ `apps/nextjs-app/.env.development.local` - Local overrides
- ✅ `apps/nextjs-app/.env.test` - Test configuration

### Modified Files

- ✅ `package.json` - Added `docker:*` scripts
- ✅ `packages/db-main-prisma/prisma/template.prisma` - Added Windows binary target
- ✅ `apps/nestjs-backend/next-i18next.config.js` - Copied from nextjs-app
- ✅ `apps/nestjs-backend/next.config.js` - Copied from nextjs-app

---

## 🎯 Daily Workflow

```powershell
# Morning
pnpm run docker:up           # Start services
cd apps\nestjs-backend
pnpm dev                     # Start development

# During development
# - Code in your IDE
# - Hot reload works automatically
# - Check http://localhost:3000

# Evening
# Ctrl+C to stop dev server
pnpm run docker:down         # Stop services
```

---

## 🔄 After Environment Changes

When you update `dockers/.env`:

```powershell
pnpm run docker:restart
```

When you update `apps/nextjs-app/.env.development`:

```powershell
# Restart dev server (Ctrl+C then)
cd apps\nestjs-backend
pnpm dev
```

---

## 📖 Documentation Roadmap

**Just starting?**

1. Read [README_WINDOWS.md](./README_WINDOWS.md) - 2 minutes

**Need commands?** 2. Bookmark [WINDOWS_QUICK_REFERENCE.md](./WINDOWS_QUICK_REFERENCE.md) - Daily use

**Want to understand it all?** 3. Read [WINDOWS_COMPLETE_SETUP.md](./WINDOWS_COMPLETE_SETUP.md) - This file

**Having issues?** 4. Check [START_DEV_WINDOWS.md](./START_DEV_WINDOWS.md) - Troubleshooting

**Curious what was wrong?** 5. Read [SETUP_SUMMARY.md](./SETUP_SUMMARY.md) - The whole story

---

## 🎓 Key Learnings

1. **Windows Dev Drive works fine** - Your VHD setup is not the problem
2. **Makefile is Linux/macOS only** - Use PowerShell scripts instead
3. **pnpm commands are easiest** - Non-interactive, simple
4. **All passwords are "teable"** - For local development
5. **Run dev from backend** - It starts both backend and frontend
6. **Prisma needs Windows target** - Now configured in template
7. **Config files need copying** - Due to working directory differences

---

## 🎁 Bonus Scripts

All scripts support the `-Force` flag for non-interactive use:

```powershell
# Direct usage with Force flag (no prompts)
.\docker-compose-windows.ps1 down -Force
.\docker-compose-windows.ps1 clean -Force
```

---

## 🆘 Get Help

**Still stuck?** Check these in order:

1. [WINDOWS_QUICK_REFERENCE.md](./WINDOWS_QUICK_REFERENCE.md) - Quick commands
2. [START_DEV_WINDOWS.md](./START_DEV_WINDOWS.md) - Common errors
3. [WINDOWS_SETUP.md](./WINDOWS_SETUP.md) - Detailed troubleshooting

---

## ✨ Final Notes

- **Makefile commands → pnpm commands** mapping:

  - `make docker.up` → `pnpm run docker:up`
  - `make docker.down` → `pnpm run docker:down`
  - `make docker.status` → `pnpm run docker:status`
  - `make postgres.mode` → `.\setup-postgres-windows.ps1`

- **Scripts are in the root** - Run them from `d:\teable`

- **Dev server location** - Always `cd apps\nestjs-backend` first

- **Port 3000 = app, Port 3001 = WebSocket** - Both needed for hot reload

---

**You're all set! Start coding! 🚀**
