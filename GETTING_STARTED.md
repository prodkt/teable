# Getting Started with Teable Development

Welcome! This guide will get you up and running in minutes.

## 🚨 **Windows Users: Read This First!**

**Are you on Windows?** The Makefile doesn't work properly on Windows. Please use the **[Windows Setup Guide](./WINDOWS_SETUP.md)** instead, which provides PowerShell scripts and Windows-specific instructions.

---

## 🎯 What You Need to Know

Your Teable project **doesn't have** a single `docker-compose.yml` in the root. Instead:

- ✅ **Multiple compose files** in `dockers/` directory
- ✅ **Makefile** combines them automatically (Linux/macOS only)
- ✅ **PowerShell scripts** for Windows users
- ✅ **`docker-bake.hcl`** is for building production images (not for local dev)

## 🚀 Quick Start (Choose Your Path)

### Path 1: Fastest - SQLite (No Docker)

Perfect for quick frontend work:

```bash
# Setup database
make sqlite.mode

# Start development server (starts both frontend and backend)
cd apps/nestjs-backend
pnpm dev
```

✅ Done! Open http://localhost:3000

### Path 2: Recommended - PostgreSQL + Docker

For production-like development:

```bash
# 1. Start infrastructure
make docker.up teable-postgres teable-cache
make docker.await teable-postgres teable-cache

# 2. Setup database
make postgres.mode

# 3. Start development (starts both frontend and backend)
cd apps/nestjs-backend
pnpm dev
```

✅ Done! Open http://localhost:3000

### Path 3: Full Stack - With File Storage

For complete feature development:

```bash
# Start all services
make docker.up teable-postgres teable-cache teable-storage
make docker.await teable-postgres teable-cache

# Setup database
make postgres.mode

# Start development (starts both frontend and backend)
cd apps/nestjs-backend
pnpm dev
```

✅ Done! Open http://localhost:3000

## 📋 What Was Setup For You

I've created the following files:

1. **`dockers/.env`** - Docker service configuration (✅ already created)
2. **`dockers/.env.example`** - Template for environment variables
3. **`dockers/README.md`** - Comprehensive Docker documentation
4. **`DEVELOPMENT.md`** - Complete development guide
5. **`DOCKER_SETUP.md`** - Quick Docker reference
6. **`GETTING_STARTED.md`** - This file!

## 🎓 Learn More

### Essential Commands

```bash
# Database
make switch-db-mode          # Switch between SQLite/PostgreSQL
make postgres.mode           # Setup PostgreSQL
make sqlite.mode             # Setup SQLite

# Docker Services
make docker.up <service>     # Start service(s)
make docker.down             # Stop all services
make docker.status           # Check service status
make docker.await <service>  # Wait for service to be healthy

# Development
pnpm dev                     # Start development server
pnpm test                    # Run tests
make postgres.integration.test  # Integration tests with PostgreSQL
```

### Available Services

```bash
teable-postgres   # PostgreSQL database (port 5432)
teable-cache      # Redis cache (port 6379)
teable-storage    # MinIO storage (ports 9000, 9001)
```

### Help

```bash
make help   # Show all Makefile commands
```

## 🔧 Configuration

### Edit Environment Variables

```bash
# Open the configuration file
code dockers/.env  # or use your preferred editor
```

**Important**: Update passwords before deploying anywhere!

### Switch Database

```bash
make switch-db-mode
# Then select: 1 for SQLite, 2 for PostgreSQL
```

## 📚 Documentation Map

| Document                           | Purpose                     | When to Read                                 |
| ---------------------------------- | --------------------------- | -------------------------------------------- |
| **GETTING_STARTED.md** (this file) | Get running fast            | First time setup                             |
| **DOCKER_SETUP.md**                | Docker quick reference      | When you need Docker commands                |
| **DEVELOPMENT.md**                 | Complete dev guide          | For detailed development workflows           |
| **dockers/README.md**              | Deep dive into Docker setup | When you need to understand the architecture |
| **README.md**                      | Project overview            | General information about Teable             |

## ❓ Common Questions

### Q: Where is the docker-compose.yml file?

**A:** There isn't one in the root! The project uses modular compose files in `dockers/` that are combined by the Makefile. This is intentional and provides better organization.

### Q: What is docker-bake.hcl for?

**A:** It's for building production Docker images with multi-platform support (amd64/arm64). You don't need it for local development.

### Q: Do I need Docker for development?

**A:** No! You can use SQLite mode which requires no Docker services. Docker is recommended for production-like development with PostgreSQL.

### Q: How do I reset everything?

```bash
make docker.down              # Stop services
docker volume prune           # Remove data (WARNING: deletes all data!)
make docker.create.network    # Recreate network
make docker.up teable-postgres teable-cache
make postgres.mode            # Re-setup database
```

### Q: Which database should I use?

- **SQLite**: Quick start, lightweight, perfect for UI work
- **PostgreSQL**: Production-like, better for backend work, required for certain features

### Q: Services won't start - what do I do?

```bash
# Check if network exists
docker network ls | grep teable

# If not, create it
make docker.create.network

# Check service status
make docker.status

# Check logs
docker logs teable-postgres
```

## 🎉 You're Ready!

Choose a Quick Start path above and start coding!

Need more details? Check out:

- **DOCKER_SETUP.md** - Docker commands and troubleshooting
- **DEVELOPMENT.md** - Complete development workflows
- **dockers/README.md** - Docker architecture details

Happy coding! 🚀

---

**Pro Tips:**

💡 Use `make help` to see all available commands  
💡 Use `make docker.await <service>` to wait for services to be healthy  
💡 Use `make switch-db-mode` for easy database switching  
💡 Check `dockers/.env` to customize passwords and settings
