# Commit Messages for RyzenAI PC Support

## Main Commit (All Changes)

```
feat(ryzenai): add comprehensive RyzenAI PC development support

Add full Windows development environment support with PowerShell scripts,
proper environment configuration, and path separator fixes.

Changes:
- Add PowerShell scripts for Docker management (docker-compose-windows.ps1, etc.)
- Add pnpm scripts (docker:up, docker:down, docker:restart, docker:status, docker:logs)
- Add Windows-specific setup script (setup-postgres-windows.ps1)
- Fix Prisma binary targets to include Windows
- Fix path separator issues in avatar upload (use forward slashes for MinIO)
- Add comprehensive Windows documentation (8 guides)
- Add required environment variables (PUBLIC_ORIGIN, NEXTJS_DIR, SOCKET_PORT, BACKEND_STORAGE_*)
- Copy Next.js config files to backend directory for proper resolution

The Makefile doesn't work on Windows due to bash syntax and OS detection.
These changes provide equivalent functionality using PowerShell and pnpm.

Fixes:
- Windows path separators in MinIO object paths (avatar\user → avatar/user)
- Prisma Query Engine missing for Windows runtime
- Next.js config file resolution from backend working directory
- Docker Compose orchestration without Make
- Environment variable configuration for Windows paths

Breaking changes: None
Backward compatible: Yes (Linux/Mac workflows unchanged)
```

---

## Alternative: Split into Multiple Commits

### Commit 1: Docker & Environment Setup

```
feat(windows): add PowerShell scripts for Docker management

Add PowerShell scripts to replace Makefile functionality for Windows users.
The Makefile uses bash syntax and doesn't support Windows (lines 99-105).

Added files:
- docker-compose-windows.ps1 - Main Docker management script
- docker-up.ps1 - Non-interactive wrapper for pnpm
- docker-down.ps1 - Non-interactive wrapper for pnpm
- docker-restart.ps1 - Non-interactive wrapper for pnpm
- setup-postgres-windows.ps1 - Database setup and migration
- dockers/.env - Docker service configuration
- dockers/.env.example - Template for Docker environment

Added pnpm scripts in package.json:
- docker:up - Start Docker services
- docker:down - Stop Docker services
- docker:restart - Restart Docker services
- docker:status - Check service status
- docker:logs - View service logs

All scripts support both interactive (prompts) and non-interactive (-Force flag) modes.
```

### Commit 2: Application Environment Configuration

```
feat(windows): add complete application environment configuration

Add all required environment variables for Windows development with proper
paths and MinIO configuration.

Added files:
- apps/nextjs-app/.env.development - Main development config
- apps/nextjs-app/.env.development.local - Local overrides
- apps/nextjs-app/.env.test - Test configuration

Environment variables added:
- PRISMA_DATABASE_URL - PostgreSQL connection
- PUBLIC_ORIGIN - Application public URL (required by backend)
- NEXTJS_DIR - Absolute path to Next.js app (D:/teable/apps/nextjs-app)
- SOCKET_PORT - WebSocket port for dev mode (3001)
- BACKEND_STORAGE_PROVIDER - Set to 'minio'
- BACKEND_STORAGE_MINIO_* - MinIO connection settings
- NEXT_ENV_IMAGES_ALL_REMOTE - Enable remote image loading

All passwords set to 'teable' for local development.
```

### Commit 3: Prisma Windows Support

```
feat(prisma): add Windows binary target to Prisma schema

Add "windows" to binaryTargets in Prisma schema template to support
Windows development environments.

Modified:
- packages/db-main-prisma/prisma/template.prisma

Changed:
  binaryTargets = ["native", "debian-openssl-3.0.x"]
To:
  binaryTargets = ["native", "debian-openssl-3.0.x", "windows"]

This ensures Prisma downloads Windows query engine binaries when
running on Windows, preventing "Query Engine not found" errors.

Fixes: PrismaClientInitializationError on Windows
```

### Commit 4: Fix Path Separators for MinIO

```
fix(storage): use forward slashes in MinIO object paths for Windows compatibility

Replace path.join() with template literals using forward slashes for MinIO
object paths. path.join() uses backslashes on Windows, but MinIO requires
forward slashes regardless of platform.

Modified files:
- apps/nestjs-backend/src/features/user/user.service.ts
  - updateAvatar() method
  - generateDefaultAvatar() method
  - uploadAvatarByUrl() method
- apps/nestjs-backend/src/features/user/delete-user/delete-user.service.ts
  - updateUserAvatarToDeleted() method

Error fixed:
  Before: avatar\userId (XMinioInvalidObjectName error)
  After: avatar/userId (works correctly)

This ensures avatar uploads work on Windows development environments.

Fixes: Avatar upload failing with "Object name contains unsupported characters"
```

### Commit 5: Next.js Configuration for Backend

```
fix(nextjs): copy Next.js config files to backend directory

Copy next-i18next.config.js and next.config.js to apps/nestjs-backend
to resolve config file lookup issues when running dev server from
backend directory.

Files copied:
- apps/nestjs-backend/next-i18next.config.js (from nextjs-app)
- apps/nestjs-backend/next.config.js (from nextjs-app)

The backend dev server runs from apps/nestjs-backend, but next-i18next
looks for its config in the current working directory. While NEXTJS_DIR
env var points to the correct Next.js app location, the i18n library
specifically needs the config file in the working directory.

Fixes: "next-i18next was unable to find a user config" error
```

### Commit 6: Documentation

```
docs(windows): add comprehensive RyzenAI PC setup documentation

Add extensive Windows-specific documentation with setup guides,
troubleshooting, and command references.

Added documentation:
- 00_START_HERE_WINDOWS.md - Entry point for Windows users
- WINDOWS_QUICK_REFERENCE.md - Daily command reference
- WINDOWS_COMPLETE_SETUP.md - Complete setup guide
- WINDOWS_SETUP.md - Detailed setup and troubleshooting
- README_WINDOWS.md - Quick Windows overview
- SETUP_SUMMARY.md - What was fixed and why
- SETUP_COMPLETE.md - Final setup summary
- FINAL_SETUP_CHECKLIST.md - Verification checklist
- START_DEV_WINDOWS.md - Dev server troubleshooting
- start-dev-debug.ps1 - Debug helper script

Modified documentation:
- GETTING_STARTED.md - Added Windows warning at top
- DEVELOPMENT.md - Updated with Windows notes
- DOCKER_SETUP.md - Added Windows information
- dockers/README.md - Added Windows sections

The Makefile doesn't work on Windows. These guides provide complete
documentation for Windows users using PowerShell scripts instead.
```

---

## Recommended Approach

I recommend **one comprehensive commit** (the first option) because:

1. ✅ All changes are related to Windows support
2. ✅ Changes work together as a complete feature
3. ✅ Easier to review as a single PR
4. ✅ Easier to revert if needed
5. ✅ Clear atomic feature addition

## Git Commands

```powershell
# Stage all changes
git add .

# Option 1: Commit with short message, will open editor for full message
git commit

# Then paste the full message from below in your editor

# Option 2: Simple one-liner (recommended for quick commit)
git commit -m "feat(ryzenai): add comprehensive RyzenAI PC development support" -m "Add PowerShell scripts, fix path separators, add documentation"

# Option 3: Multi-line message in PowerShell
git commit -m "feat(ryzenai): add comprehensive RyzenAI PC development support" `
  -m "" `
  -m "Add full RyzenAI PC development environment support with PowerShell scripts," `
  -m "proper environment configuration, and path separator fixes." `
  -m "" `
  -m "Changes:" `
  -m "- Add PowerShell scripts for Docker management" `
  -m "- Add pnpm scripts (docker:up, docker:down, docker:restart, etc.)" `
  -m "- Fix Prisma binary targets to include Windows" `
  -m "- Fix path separator issues in avatar upload" `
  -m "- Add comprehensive Windows documentation" `
  -m "" `
  -m "Fixes: Windows path separators, Prisma Query Engine, Next.js config resolution"
```

---

## Full Commit Message (Copy to Editor)

```
feat(ryzenai): add comprehensive RyzenAI PC development support

Add full Windows development environment support with PowerShell scripts,
proper environment configuration, and path separator fixes.

Changes:
- Add PowerShell scripts for Docker management (docker-compose-windows.ps1, etc.)
- Add pnpm scripts (docker:up, docker:down, docker:restart, docker:status, docker:logs)
- Add Windows-specific setup script (setup-postgres-windows.ps1)
- Fix Prisma binary targets to include Windows
- Fix path separator issues in avatar upload (use forward slashes for MinIO)
- Add comprehensive Windows documentation (8 guides)
- Add required environment variables (PUBLIC_ORIGIN, NEXTJS_DIR, SOCKET_PORT, BACKEND_STORAGE_*)
- Copy Next.js config files to backend directory for proper resolution

The Makefile doesn't work on Windows due to bash syntax and OS detection.
These changes provide equivalent functionality using PowerShell and pnpm.

Fixes:
- Windows path separators in MinIO object paths (avatar\user → avatar/user)
- Prisma Query Engine missing for Windows runtime
- Next.js config file resolution from backend working directory
- Docker Compose orchestration without Make
- Environment variable configuration for Windows paths

Breaking changes: None
Backward compatible: Yes (Linux/Mac workflows unchanged)
```

---

## Files Changed Summary

**PowerShell Scripts (6 files):**

- docker-compose-windows.ps1
- docker-up.ps1
- docker-down.ps1
- docker-restart.ps1
- setup-postgres-windows.ps1
- start-dev-debug.ps1

**Configuration (5 files):**

- dockers/.env
- dockers/.env.example
- apps/nextjs-app/.env.development
- apps/nextjs-app/.env.development.local
- apps/nextjs-app/.env.test

**Code Fixes (3 files):**

- packages/db-main-prisma/prisma/template.prisma
- apps/nestjs-backend/src/features/user/user.service.ts
- apps/nestjs-backend/src/features/user/delete-user/delete-user.service.ts

**Copied Files (2 files):**

- apps/nestjs-backend/next-i18next.config.js
- apps/nestjs-backend/next.config.js

**Documentation (11 files):**

- 00_START_HERE_WINDOWS.md
- WINDOWS_QUICK_REFERENCE.md
- WINDOWS_COMPLETE_SETUP.md
- WINDOWS_SETUP.md
- README_WINDOWS.md
- SETUP_SUMMARY.md
- SETUP_COMPLETE.md
- FINAL_SETUP_CHECKLIST.md
- START_DEV_WINDOWS.md
- GETTING_STARTED.md (modified)
- dockers/README.md (added)

**Package Configuration (1 file):**

- package.json

**Total: 29 files changed** (6 scripts, 5 config, 3 code, 2 copied, 1 package, 12 documentation)
