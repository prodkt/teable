# Docker Setup Quick Reference

> **TL;DR**: This project uses **modular Docker Compose files** orchestrated by Make, not a single `docker-compose.yml` in the root.

## Understanding the Setup

### Why No Root `docker-compose.yml`?

Instead of one large docker-compose file, Teable uses **multiple compose files** in the `dockers/` directory:

```
dockers/
├── .env                    # Configuration (passwords, etc.)
├── networks.yml            # Shared network definition
├── database-postgres.yml   # PostgreSQL database
├── cache-redis.yml         # Redis cache
├── storage-minio.yml       # MinIO object storage
└── integration-test.yml    # Test configurations
```

The **Makefile** automatically combines these files when you run commands.

### What About `docker-bake.hcl`?

This file is for **building production images** with Docker Buildx (multi-platform: amd64/arm64). It's not for running local development services.

## Quick Start

### 1. First Time Setup

```bash
# Environment file is already created at dockers/.env
# Edit it if you want to change passwords:
code dockers/.env  # or use your editor

# Create Docker network
make docker.create.network
```

### 2. Start Development with PostgreSQL

```bash
# Start database and cache
make docker.up teable-postgres teable-cache

# Wait for services to be ready
make docker.await teable-postgres teable-cache

# Setup database schema
make postgres.mode

# Start dev server (in another terminal)
pnpm dev
```

### 3. Start Development with SQLite (Lighter)

```bash
# No Docker services needed for SQLite!
make sqlite.mode

# Start dev server
pnpm dev
```

## Common Commands

### Service Management

```bash
# Start all infrastructure
make docker.up teable-postgres teable-cache teable-storage

# Start specific service
make docker.up teable-postgres

# Check status
make docker.status

# Stop specific service
make docker.stop teable-postgres

# Stop everything
make docker.down
```

### Health Checks

```bash
# Wait for service to be healthy (max 300s)
make docker.await teable-postgres

# Wait for multiple services
make docker.await teable-postgres teable-cache
```

### Database Operations

```bash
# Switch between SQLite and PostgreSQL
make switch-db-mode

# Create new migration (both SQLite & PostgreSQL)
make db-migration

# Push schema changes (dev only, no migration)
make db.push

# Setup PostgreSQL mode
make postgres.mode

# Setup SQLite mode
make sqlite.mode
```

### Building Images

```bash
# Build development image
make build.app

# Build migration image
make build.db-migrate

# Build production multi-platform images
docker buildx bake

# Build and push to registry
IMAGE_REGISTRY=ghcr.io IMAGE_TAG=v1.0.0 docker buildx bake --push
```

## Services Reference

### PostgreSQL (`teable-postgres`)

```bash
# Start
make docker.up teable-postgres

# Connection
Host: localhost
Port: 5432
Database: teable (from .env)
User: teable (from .env)
Password: (from .env)

# Volume
db_data (persistent)
```

### Redis (`teable-cache`)

```bash
# Start
make docker.up teable-cache

# Connection
Host: localhost
Port: 6379
Password: (from .env)

# Volume
cache_data (persistent)
```

### MinIO (`teable-storage`)

```bash
# Start
make docker.up teable-storage

# Access
API: http://localhost:9000
Console: http://localhost:9001
Access Key: (from .env)
Secret Key: (from .env)

# Auto-created buckets
- public (public access)
- private (private access)

# Volume
storage_data (persistent)
```

## Using Native Docker Compose (Without Make)

If you prefer to use `docker compose` directly:

```bash
# Set environment variables
export DOCKER_UID=$(id -u)
export DOCKER_GID=$(id -g)
export NETWORK_MODE=teablenet

# Create network
docker network create teablenet

# Start services
docker compose \
  --env-file dockers/.env \
  -f dockers/networks.yml \
  -f dockers/database-postgres.yml \
  -f dockers/cache-redis.yml \
  -f dockers/storage-minio.yml \
  up -d

# Stop services
docker compose \
  --env-file dockers/.env \
  -f dockers/networks.yml \
  -f dockers/database-postgres.yml \
  -f dockers/cache-redis.yml \
  -f dockers/storage-minio.yml \
  down
```

But using `make` is much easier! 😊

## Typical Workflows

### Frontend Development Only

```bash
# Use SQLite - no Docker needed
make sqlite.mode
pnpm dev
```

### Full Stack Development

```bash
# Start infrastructure
make docker.up teable-postgres teable-cache
make docker.await teable-postgres teable-cache

# Setup database
make postgres.mode

# Start development
pnpm dev
```

### With File Storage (Full Stack)

```bash
# Start everything
make docker.up teable-postgres teable-cache teable-storage
make docker.await teable-postgres teable-cache

# Setup
make postgres.mode
pnpm dev
```

### Running Integration Tests

```bash
# PostgreSQL tests
make postgres.integration.test

# SQLite tests
make sqlite.integration.test
```

## Environment Variables

Edit `dockers/.env` to customize:

```bash
# Network
NETWORK_MODE=teablenet

# PostgreSQL
POSTGRES_DB=teable
POSTGRES_USER=teable
POSTGRES_PASSWORD=your_password_here

# Redis
REDIS_PASSWORD=your_redis_password_here

# MinIO
MINIO_ACCESS_KEY=your_access_key
MINIO_SECRET_KEY=your_secret_key

# Timezone
TIMEZONE=UTC
```

**Important**: Change default passwords before deploying anywhere!

## Troubleshooting

### "Network not found"

```bash
make docker.create.network
```

### "Port already in use"

```bash
# Windows: Find what's using port 5432
netstat -ano | findstr :5432

# Stop the service or change port in docker compose file
```

### "Database connection refused"

```bash
# Wait for it to be ready
make docker.await teable-postgres

# Check logs
docker logs teable-postgres

# Reset database
make docker.stop teable-postgres
docker volume rm dockers_db_data
make docker.up teable-postgres
make docker.await teable-postgres
make postgres.mode
```

### Reset Everything

```bash
# Stop all services
make docker.down

# Remove volumes (WARNING: deletes all data!)
docker volume prune

# Start fresh
make docker.create.network
make docker.up teable-postgres teable-cache
make docker.await teable-postgres teable-cache
make postgres.mode
```

## Additional Documentation

- **Detailed Docker Guide**: See [dockers/README.md](./dockers/README.md)
- **Development Guide**: See [DEVELOPMENT.md](./DEVELOPMENT.md)
- **Examples**:
  - Standalone deployment: `dockers/examples/standalone/`
  - Cluster setup: `dockers/examples/cluster/`
  - Docker Swarm: `dockers/examples/docker-swarm/`

## Help Commands

```bash
# Show all Makefile commands
make help

# Show Docker service status
make docker.status

# Show Docker images
make docker.images

# Show logs for a service
docker logs teable-postgres
docker logs -f teable-postgres  # follow logs
```

## Key Takeaways

1. ✅ **No root docker-compose.yml** - use modular files in `dockers/`
2. ✅ **Use Makefile** - simplest way to manage services
3. ✅ **Edit `dockers/.env`** - configure passwords and settings
4. ✅ **SQLite for quick dev** - no Docker needed
5. ✅ **PostgreSQL for prod-like dev** - use Docker services
6. ✅ **`docker-bake.hcl`** - only for building production images

Happy coding! 🚀
