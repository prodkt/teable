# 🪟 Teable on Windows - Start Here

## ⚡ Quick Start (3 Commands)

```powershell
# 1. Start Docker services
pnpm run docker:up

# 2. Setup database (first time only)
.\setup-postgres-windows.ps1

# 3. Start development
cd apps\nestjs-backend
pnpm dev
```

Visit **http://localhost:3000** 🎉

---

## 📖 Available Commands

### Via pnpm (Recommended)

```powershell
pnpm run docker:up        # Start Docker services
pnpm run docker:down      # Stop Docker services
pnpm run docker:restart   # Restart Docker services
pnpm run docker:status    # Check status
pnpm run docker:logs      # View logs
```

### Via PowerShell Scripts (Interactive)

```powershell
.\docker-compose-windows.ps1 up
.\docker-compose-windows.ps1 down      # Prompts before removing data
.\docker-compose-windows.ps1 restart
.\docker-compose-windows.ps1 status
.\docker-compose-windows.ps1 logs
.\docker-compose-windows.ps1 clean     # Prompts before deleting data
```

---

## 🎓 Documentation Guide

| File                              | Use When                           |
| --------------------------------- | ---------------------------------- |
| **README_WINDOWS.md** (this file) | You want quick commands            |
| **WINDOWS_QUICK_REFERENCE.md**    | Daily development reference        |
| **WINDOWS_SETUP.md**              | First-time setup or detailed guide |
| **SETUP_SUMMARY.md**              | Understanding what was fixed       |
| **START_DEV_WINDOWS.md**          | Troubleshooting problems           |

---

## ⚠️ Important Windows-Specific Notes

1. **Don't use the Makefile** - It doesn't work on Windows
2. **Use pnpm commands** - Easier and non-interactive
3. **Run dev from backend** - `cd apps\nestjs-backend` then `pnpm dev`
4. **Passwords are simple** - All use `teable` for local dev
5. **Prisma needs Windows target** - Already configured in template

---

## 🔧 What's Different from Linux/Mac?

| Linux/Mac            | Windows                        | Why                 |
| -------------------- | ------------------------------ | ------------------- |
| `make docker.up`     | `pnpm run docker:up`           | Makefile uses bash  |
| `make postgres.mode` | `.\setup-postgres-windows.ps1` | Bash commands       |
| Symlinks             | Copied files                   | Admin rights needed |
| UTF-8                | ASCII                          | Encoding issues     |

---

## 📁 Key Files You Might Need to Edit

### Docker Services Configuration

`dockers/.env` - PostgreSQL, Redis, MinIO passwords

### Application Configuration

`apps/nextjs-app/.env.development` - Database URL, API keys, etc.

### Prisma Schema

`packages/db-main-prisma/prisma/template.prisma` - Database schema (includes Windows binary target)

---

## 🎯 Next Steps

1. **Read:** [WINDOWS_QUICK_REFERENCE.md](./WINDOWS_QUICK_REFERENCE.md) for all commands
2. **Start coding:** Services are running, dev server is ready!
3. **Need help?** See [WINDOWS_SETUP.md](./WINDOWS_SETUP.md) for detailed troubleshooting

---

**Pro Tip:** Bookmark this file for quick access to commands! 📌
