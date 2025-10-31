# Teable Windows Setup - Summary

## 🎉 Your System is Now Ready!

Your Teable development environment is set up and running with:

- ✅ Docker containers (PostgreSQL, Redis, MinIO)
- ✅ Database schema deployed (56 migrations applied)
- ✅ Environment files configured
- ✅ Windows-specific helper scripts created

## 📝 What Was Wrong

### Issue 1: Makefile Doesn't Work on Windows

**Problem:** The Makefile uses bash syntax and has OS detection that only supports Linux/macOS (lines 99-105).

**Solution:** Created PowerShell scripts that replicate Makefile functionality:

- `docker-compose-windows.ps1` - Manages Docker services
- `setup-postgres-windows.ps1` - Sets up PostgreSQL database

### Issue 2: Makefile Commands Silently Failed

**Problem:** Running `make docker.up` appeared to work but didn't actually start containers.

**Solution:** Use `docker compose` directly with proper file arguments (now wrapped in PowerShell scripts).

### Issue 3: Missing Environment Files

**Problem:** No `.env` files existed in `apps/nextjs-app/` or correct passwords in `dockers/.env`.

**Solution:** Created:

- `dockers/.env` with password: `teable` (not complex passwords)
- `apps/nextjs-app/.env.development` with matching credentials
- `apps/nextjs-app/.env.test` and `.env.development.local`

### Issue 4: PostgreSQL Volume Had Wrong Password

**Problem:** After fixing `.env`, PostgreSQL kept old password from existing volume.

**Solution:** Removed volumes with `docker compose down -v` to force fresh initialization.

### Issue 5: Windows Dev Drive (VHD) Considerations

**Problem:** Your repos live on a Windows Dev Drive which caused initial concerns about linking.

**Solution:** Docker volumes work normally on Dev Drive. The issue was the Makefile, not the Dev Drive.

## 🚀 How to Use Your Setup

### Daily Development Workflow

```powershell
# Start Docker services
.\docker-compose-windows.ps1 up

# Check they're healthy
.\docker-compose-windows.ps1 status

# Start development server (starts both frontend and backend)
cd apps\nestjs-backend
pnpm dev

# Visit http://localhost:3000
```

### Managing Docker Services

```powershell
# Check status
.\docker-compose-windows.ps1 status

# View logs
.\docker-compose-windows.ps1 logs

# Restart services
.\docker-compose-windows.ps1 restart

# Stop (keeps data)
.\docker-compose-windows.ps1 down

# Remove everything
.\docker-compose-windows.ps1 clean
```

### Database Management

```powershell
# Setup/reset database
.\setup-postgres-windows.ps1

# Access database directly
docker exec -it teable-postgres psql -U teable -d teable
```

## 📁 Files Created/Modified

### New Windows Helper Scripts

- `docker-compose-windows.ps1` - Docker service manager
- `setup-postgres-windows.ps1` - Database setup script

### New Documentation

- `WINDOWS_SETUP.md` - Complete Windows guide
- `README_DOCKER_WINDOWS.md` - Quick Windows reference
- `SETUP_SUMMARY.md` - This file

### Modified Documentation

- `GETTING_STARTED.md` - Added Windows warning at top
- `DEVELOPMENT.md` - General development guide
- `DOCKER_SETUP.md` - Docker reference
- `dockers/README.md` - Docker architecture

### Configuration Files

- `dockers/.env` - Docker credentials (password: `teable`)
- `dockers/.env.example` - Template for Docker env
- `apps/nextjs-app/.env.development` - App config
- `apps/nextjs-app/.env.test` - Test config
- `apps/nextjs-app/.env.development.local` - Local overrides

## 🔑 Important Credentials

All passwords are set to simple `teable` for local development:

```env
# PostgreSQL
User: teable
Password: teable
Database: teable
Port: 5432

# Redis
Password: teable
Port: 6379

# MinIO
Access Key: teable
Secret Key: teable
Ports: 9000 (API), 9001 (Console)
```

**⚠️ Change these before deploying to production!**

## 🎯 Next Steps

1. **Start coding!** Run `pnpm dev` and visit http://localhost:3000
2. **Read Windows Setup** for detailed usage: [WINDOWS_SETUP.md](./WINDOWS_SETUP.md)
3. **Explore the codebase:**
   - `apps/nextjs-app/` - Frontend (Next.js)
   - `apps/nestjs-backend/` - Backend API (NestJS)
   - `packages/` - Shared packages

## 🐛 If Something Breaks

### Containers won't start

```powershell
.\docker-compose-windows.ps1 status
docker logs teable-postgres
```

### Database connection errors

```powershell
# Reset everything
.\docker-compose-windows.ps1 clean
.\docker-compose-windows.ps1 up
.\setup-postgres-windows.ps1
```

### Port conflicts

```powershell
# Check what's using port 5432
netstat -ano | findstr :5432
```

### See [WINDOWS_SETUP.md](./WINDOWS_SETUP.md#common-issues) for more troubleshooting

## 📚 Documentation Index

| File                         | Purpose                                        |
| ---------------------------- | ---------------------------------------------- |
| **WINDOWS_SETUP.md**         | Complete Windows setup guide                   |
| **README_DOCKER_WINDOWS.md** | Quick Windows reference                        |
| **GETTING_STARTED.md**       | General getting started (with Windows warning) |
| **DEVELOPMENT.md**           | Development workflows and patterns             |
| **DOCKER_SETUP.md**          | Docker architecture and commands               |
| **dockers/README.md**        | Docker compose file details                    |

## 🎓 Key Learnings

1. **Makefile ≠ Windows-friendly** - Requires bash and Unix tools
2. **Docker volumes persist** - Need `-v` flag to remove data
3. **dotenv-flow has quirks** - Easier to set env vars directly
4. **PostgreSQL needs fresh volume** - To pick up password changes
5. **Windows Dev Drive works fine** - Issue was Makefile, not VHD

## ✅ Verification Checklist

- [x] Docker network created (`teablenet`)
- [x] PostgreSQL container running and healthy
- [x] Redis container running and healthy
- [x] MinIO container running
- [x] Database migrations applied (56 total)
- [x] Environment files configured
- [x] PowerShell scripts created
- [x] Documentation updated

---

**You're all set! Happy coding! 🚀**

For questions or issues, refer to [WINDOWS_SETUP.md](./WINDOWS_SETUP.md)
