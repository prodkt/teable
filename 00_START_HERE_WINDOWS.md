# 🪟 START HERE - Teable on Windows

> **You're on Windows?** This is your starting point. The Makefile doesn't work on Windows, so we've created special commands for you.

---

## ⚡ 3-Command Quick Start

```powershell
pnpm run docker:up                # 1. Start Docker services
.\setup-postgres-windows.ps1      # 2. Setup database
cd apps\nestjs-backend; pnpm dev  # 3. Start development
```

**Then visit:** http://localhost:3000 🎉

---

## 📋 Daily Commands (Copy & Paste)

### Docker Services

```powershell
pnpm run docker:up        # Start
pnpm run docker:down      # Stop
pnpm run docker:restart   # Restart (after env changes)
pnpm run docker:status    # Check status
```

### Development

```powershell
cd apps\nestjs-backend
pnpm dev
```

---

## 📚 Documentation Index

Choose based on what you need:

| File                                | When to Use              | Time        |
| ----------------------------------- | ------------------------ | ----------- |
| **00_START_HERE_WINDOWS.md** (this) | First time, quick start  | 2 min       |
| **WINDOWS_QUICK_REFERENCE.md**      | Daily commands           | Daily       |
| **FINAL_SETUP_CHECKLIST.md**        | Verify everything works  | 5 min       |
| **WINDOWS_COMPLETE_SETUP.md**       | Understand full setup    | 15 min      |
| **WINDOWS_SETUP.md**                | Detailed troubleshooting | When stuck  |
| **SETUP_SUMMARY.md**                | What was wrong & why     | Curious     |
| **START_DEV_WINDOWS.md**            | Dev server won't start   | When broken |

---

## 🎓 What You Need to Know

### The Makefile Doesn't Work

❌ **Don't use:** `make docker.up`, `make postgres.mode`, etc.

✅ **Use instead:** `pnpm run docker:*` and PowerShell scripts

### One Script to Rule Them All

**`docker-compose-windows.ps1`** is the main script. Everything else calls it.

- Direct use: Interactive (prompts before deleting data)
- Via pnpm: Non-interactive (uses `-Force` flag)

### Where to Run Commands

| Command                        | Directory                                     |
| ------------------------------ | --------------------------------------------- |
| `pnpm run docker:*`            | **Root** (`d:\teable`)                        |
| `.\setup-postgres-windows.ps1` | **Root** (`d:\teable`)                        |
| `pnpm dev`                     | **Backend** (`d:\teable\apps\nestjs-backend`) |

---

## ⚙️ Configuration Quick Reference

### All Passwords = `teable`

```env
# PostgreSQL
User: teable, Password: teable

# Redis
Password: teable

# MinIO
Access Key: teable, Secret Key: teable
```

### Config Files

- `dockers/.env` - Docker services
- `apps/nextjs-app/.env.development` - Application

---

## 🚨 Common Issues - Quick Fixes

### Containers won't start

```powershell
docker network create teablenet
pnpm run docker:up
```

### Dev server crashes

```powershell
# Check config files exist
Test-Path apps\nestjs-backend\next-i18next.config.js
Test-Path apps\nestjs-backend\next.config.js

# If missing
Copy-Item apps\nextjs-app\next-i18next.config.js apps\nestjs-backend\
Copy-Item apps\nextjs-app\next.config.js apps\nestjs-backend\
```

### Port 3000 in use

```powershell
netstat -ano | findstr :3000
# Kill the process shown
```

### Database connection failed

```powershell
pnpm run docker:restart
Start-Sleep -Seconds 20
pnpm run docker:status
```

---

## ✅ Verification

Run these to verify everything works:

```powershell
# 1. Check Docker
pnpm run docker:status
# Should show PostgreSQL and Redis as "(healthy)"

# 2. Check database
docker exec -it teable-postgres psql -U teable -d teable -c "\dt"
# Should list tables

# 3. Check config files
Test-Path apps\nestjs-backend\next-i18next.config.js
Test-Path apps\nestjs-backend\next.config.js
# Both should return: True

# 4. Start dev server
cd apps\nestjs-backend
pnpm dev
# Should start without errors

# 5. Test application
# Visit http://localhost:3000
```

---

## 🎯 Next Steps

1. ✅ **You're set up!** Services are running, database is ready
2. 📖 **Bookmark:** [WINDOWS_QUICK_REFERENCE.md](./WINDOWS_QUICK_REFERENCE.md) for daily use
3. 🚀 **Start coding!** Everything works now

---

## 🆘 Need More Help?

**Commands not working?**

- [WINDOWS_QUICK_REFERENCE.md](./WINDOWS_QUICK_REFERENCE.md)

**Dev server issues?**

- [START_DEV_WINDOWS.md](./START_DEV_WINDOWS.md)

**Want to understand everything?**

- [WINDOWS_COMPLETE_SETUP.md](./WINDOWS_COMPLETE_SETUP.md)

**Deep troubleshooting?**

- [WINDOWS_SETUP.md](./WINDOWS_SETUP.md)

---

**Happy coding! 🎉**
