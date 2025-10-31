# Docker Development Environment

This directory contains modular Docker Compose configurations for local development of Teable.

## Architecture

Instead of a monolithic `docker-compose.yml`, Teable uses **multiple compose files** that are orchestrated together via the Makefile in the root directory.

### Compose Files

- **`networks.yml`** - Defines the shared Docker network (`teablenet`)
- **`database-postgres.yml`** - PostgreSQL database service
- **`cache-redis.yml`** - Redis cache service  
- **`storage-minio.yml`** - MinIO object storage service
- **`integration-test.yml`** - Integration testing configurations

All these files are automatically combined when using Makefile commands.

## Setup

### 1. Configure Environment Variables

Copy the example environment file and customize it:

```bash
cp dockers/.env.example dockers/.env
```

Edit `dockers/.env` and update passwords and secrets as needed.

### 2. Start Services

From the **root directory**, use Makefile commands:

#### Start all services
```bash
make docker.up
```

#### Start specific services
```bash
make docker.up teable-postgres
make docker.up teable-cache
make docker.up teable-storage
```

#### Wait for services to become healthy
```bash
make docker.await teable-postgres teable-cache
```

### 3. Stop Services

```bash
# Stop specific service
make docker.stop teable-postgres

# Stop all services
make docker.down
```

### 4. Check Status

```bash
make docker.status
```

## Database Setup

### Switch Database Mode

Teable supports both SQLite and PostgreSQL. To switch:

```bash
make switch-db-mode
```

Then select:
- `1` or `sqlite` for SQLite (default, lightweight)
- `2`, `postgres`, or `pg` for PostgreSQL (production-ready)

### PostgreSQL Mode Setup

```bash
# Start PostgreSQL
make docker.up teable-postgres

# Wait for it to be healthy
make docker.await teable-postgres

# Generate schema and run migrations
make postgres.mode
```

### SQLite Mode Setup

```bash
# Generate schema and run migrations
make sqlite.mode
```

## Common Workflows

### Local Development with PostgreSQL

```bash
# 1. Start database and cache
make docker.up teable-postgres teable-cache

# 2. Wait for services
make docker.await teable-postgres teable-cache

# 3. Setup database schema
make postgres.mode

# 4. Start your development server (in another terminal)
pnpm dev
```

### With Full Storage Stack

```bash
# Start all infrastructure services
make docker.up teable-postgres teable-cache teable-storage

# Wait for services
make docker.await teable-postgres teable-cache
```

### Integration Testing

```bash
# PostgreSQL integration tests
make postgres.integration.test

# SQLite integration tests
make sqlite.integration.test
```

## Building Docker Images

### Build Main Application Image

```bash
make build.app
```

This builds the `teable:develop` image using `dockers/teable/Dockerfile`.

### Build Database Migration Image

```bash
make build.db-migrate
```

This builds the `teable-db-migrate:develop` image.

### Build for Production (Multi-platform)

The root `docker-bake.hcl` file is used for production builds with Docker Buildx:

```bash
# Build with default settings
docker buildx bake

# Build with custom registry and tag
IMAGE_REGISTRY=ghcr.io IMAGE_TAG=v1.0.0 docker buildx bake --push
```

This builds for both `linux/amd64` and `linux/arm64` platforms.

## Service Details

### PostgreSQL (teable-postgres)
- **Port:** 5432
- **Database:** `teable` (configurable via `.env`)
- **Credentials:** See `.env` file
- **Volume:** `db_data` (persistent)

### Redis (teable-cache)
- **Port:** 6379
- **Password:** See `.env` file
- **Volume:** `cache_data` (persistent)
- **Mode:** AOF persistence enabled

### MinIO (teable-storage)
- **API Port:** 9000
- **Console Port:** 9001
- **Access/Secret Keys:** See `.env` file
- **Volume:** `storage_data` (persistent)
- **Buckets:** Automatically creates `public` and `private` buckets

## Network Configuration

All services connect to a shared network defined in `networks.yml`:

- **Network Name:** `teablenet` (default) or value from `.env`
- **Type:** External network (created by Makefile)

The Makefile automatically creates/removes this network.

## Environment Variables

See `.env.example` for all available configuration options.

**Important:** Update all default passwords before deploying to production!

## Troubleshooting

### Services won't start

Check if network exists:
```bash
docker network ls | grep teable
```

Create it manually if needed:
```bash
make docker.create.network
```

### Database connection issues

Ensure PostgreSQL is healthy:
```bash
make docker.await teable-postgres
```

Check logs:
```bash
docker logs teable-postgres
```

### Reset everything

```bash
make docker.down
docker volume prune  # Warning: deletes all data!
make docker.create.network
make docker.up
```

## Additional Resources

- **Examples:** See `dockers/examples/` for complete deployment examples
  - `standalone/` - Single-server deployment
  - `cluster/` - Multi-server cluster setup
  - `docker-swarm/` - Docker Swarm deployment

- **Makefile Commands:** Run `make help` in the root directory for all available commands

