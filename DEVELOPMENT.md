# Teable Development Guide

This guide explains how to set up and run Teable for local development.

## Quick Start

### Prerequisites

- Node.js 20.9.0 or higher
- pnpm (enabled via corepack)
- Docker & Docker Compose
- Make (for running Makefile commands)

### 1. Install Dependencies

```bash
pnpm install
```

### 2. Choose Your Database

Teable supports SQLite (lightweight) and PostgreSQL (production-grade).

#### Option A: SQLite (Recommended for Quick Start)

```bash
# Generate schema and run migrations
make sqlite.mode

# Start development server
pnpm dev
```

#### Option B: PostgreSQL (Recommended for Production-like Development)

```bash
# 1. Configure Docker services
cp dockers/.env.example dockers/.env

# 2. Start PostgreSQL and Redis
make docker.up teable-postgres teable-cache

# 3. Wait for services to be ready
make docker.await teable-postgres teable-cache

# 4. Setup database schema
make postgres.mode

# 5. Start development server
pnpm dev
```

### 3. Access the Application

- **Frontend:** http://localhost:3000
- **Backend API:** http://localhost:3000/api

## Docker Services

The project uses modular Docker Compose files located in `dockers/`. See [dockers/README.md](./dockers/README.md) for details.

### Available Services

- `teable-postgres` - PostgreSQL database
- `teable-cache` - Redis cache
- `teable-storage` - MinIO object storage

### Common Commands

```bash
# Start specific services
make docker.up teable-postgres teable-cache

# Check service status
make docker.status

# View logs
docker logs teable-postgres

# Stop services
make docker.stop teable-postgres

# Remove all services and network
make docker.down
```

## Database Management

### Switch Database

```bash
make switch-db-mode
```

Then select SQLite (1) or PostgreSQL (2).

### Create Database Migration

```bash
make db-migration
# Enter migration name when prompted
```

This creates migrations for both SQLite and PostgreSQL.

### Push Schema Changes (Development Only)

```bash
make db.push
```

**Warning:** This syncs your Prisma schema directly to the database without creating migrations. Only use during development.

## Building Docker Images

### Development Images

```bash
# Build main application image
make build.app

# Build database migration image
make build.db-migrate
```

### Production Multi-platform Images

```bash
# Using docker-bake.hcl
docker buildx bake

# With custom registry and tag
IMAGE_REGISTRY=ghcr.io IMAGE_TAG=v1.2.3 docker buildx bake --push
```

## Running Tests

### Unit Tests

```bash
pnpm test
```

### Integration Tests

```bash
# SQLite integration tests
make sqlite.integration.test

# PostgreSQL integration tests
make postgres.integration.test
```

### E2E Tests

```bash
pnpm g:test-e2e
```

## Project Structure

```
teable/
├── apps/
│   ├── nextjs-app/          # Next.js frontend
│   └── nestjs-backend/      # NestJS backend API
├── packages/
│   ├── core/                # Core business logic
│   ├── sdk/                 # SDK for plugins
│   ├── db-main-prisma/      # Database layer
│   ├── openapi/             # OpenAPI types
│   └── ...
├── plugins/                 # Plugin system
├── dockers/                 # Docker compose files
│   ├── .env                 # Docker environment config
│   ├── networks.yml         # Network configuration
│   ├── database-postgres.yml
│   ├── cache-redis.yml
│   └── storage-minio.yml
├── docker-bake.hcl          # Multi-platform build config
├── Makefile                 # Development commands
└── scripts/                 # Build and utility scripts
```

## Development Workflow

### Typical Development Flow

1. **Start infrastructure**

   ```bash
   make docker.up teable-postgres teable-cache
   make docker.await teable-postgres teable-cache
   ```

2. **Setup database** (first time or after schema changes)

   ```bash
   make postgres.mode
   ```

3. **Start development server**

   ```bash
   pnpm dev
   ```

4. **Make your changes** in `apps/`, `packages/`, or `plugins/`

5. **Run tests**
   ```bash
   pnpm test
   ```

### Working with Database Schema

1. **Edit Prisma schema**

   ```bash
   # Edit packages/db-main-prisma/prisma/template.prisma
   ```

2. **Generate schema files**

   ```bash
   make gen-prisma-schema
   ```

3. **Create migration**

   ```bash
   make db-migration
   ```

4. **Apply migration**
   ```bash
   make postgres.mode  # or make sqlite.mode
   ```

## Environment Variables

### Application Environment

The application looks for environment variables in:

- `apps/nextjs-app/.env.development`
- `apps/nextjs-app/.env.test`

The Makefile can auto-configure these:

```bash
# Switch database URL in env files
make switch.prisma.env RUN_DB_MODE=postgres
# or
make switch.prisma.env RUN_DB_MODE=sqlite
```

### Docker Environment

Docker services use:

- `dockers/.env` - Service configuration (Postgres, Redis, MinIO credentials)

## Makefile Commands

Run `make help` to see all available commands:

```bash
make help
```

### Key Commands

- `make docker.up <service>` - Start service(s)
- `make docker.down` - Stop all services
- `make docker.await <service>` - Wait for service to be healthy
- `make docker.status` - Show service status
- `make sqlite.mode` - Setup SQLite database
- `make postgres.mode` - Setup PostgreSQL database
- `make switch-db-mode` - Interactive database switcher
- `make db-migration` - Create new migration
- `make build.app` - Build Docker image
- `make postgres.integration.test` - Run integration tests with PostgreSQL
- `make sqlite.integration.test` - Run integration tests with SQLite

## Troubleshooting

### Port Conflicts

If ports 3000, 5432, or 6379 are in use:

```bash
# Check what's using the port (Windows)
netstat -ano | findstr :3000

# Stop the service or change ports in docker compose files
```

### Database Connection Failed

```bash
# Ensure PostgreSQL is running and healthy
make docker.await teable-postgres

# Check PostgreSQL logs
docker logs teable-postgres

# Reset PostgreSQL
make docker.stop teable-postgres
docker volume rm dockers_db_data
make docker.up teable-postgres
make postgres.mode
```

### Module Not Found Errors

```bash
# Reinstall dependencies
pnpm install

# Rebuild packages
pnpm -F "./packages/**" run build
```

### Docker Network Issues

```bash
# Recreate network
make docker.rm.network
make docker.create.network
```

## Additional Resources

- **Production Deployment:** See `dockers/examples/standalone/` for standalone deployment
- **Cluster Deployment:** See `dockers/examples/cluster/` for multi-server setup
- **Docker Swarm:** See `dockers/examples/docker-swarm/` for swarm deployment

## Contributing

When contributing:

1. Create migrations for database changes
2. Run integration tests before submitting PR
3. Update documentation if adding new features
4. Follow the existing code style

See [CONTRIBUTING.md](./CONTRIBUTING.md) for detailed guidelines.
