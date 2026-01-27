# 🐳 Docker Setup Guide - Acquisitions API

Complete guide for running the Acquisitions API with Docker in **development** (using Neon Local) and **production** (using Neon Cloud Database).

---

## 📋 Table of Contents

- [Prerequisites](#prerequisites)
- [Architecture Overview](#architecture-overview)
- [Quick Start](#quick-start)
- [Development Setup](#development-setup-neon-local)
- [Production Setup](#production-setup-neon-cloud)
- [Environment Variables](#environment-variables)
- [Database Migrations](#database-migrations)
- [Troubleshooting](#troubleshooting)
- [Best Practices](#best-practices)

---

## Prerequisites

- **Docker**: v20.10+ → [Install Docker](https://docs.docker.com/get-docker/)
- **Docker Compose**: v2.0+ (included with Docker Desktop)
- **Git**: For version control

---

## Architecture Overview

### Development (Neon Local)

```
┌──────────────────────────────────────┐
│     docker-compose.dev.yml           │
│  ┌────────────┐    ┌──────────────┐  │
│  │    App     │───→│  Neon Local  │  │
│  │  Node.js   │    │  PostgreSQL  │  │
│  │ Port: 3000 │    │  Port: 5432  │  │
│  └────────────┘    └──────────────┘  │
│  Network: acquisitions-dev           │
└──────────────────────────────────────┘
```

### Production (Neon Cloud)

```
┌──────────────────────────────────────┐
│     docker-compose.prod.yml          │
│  ┌────────────┐                      │
│  │    App     │──────────────────┐   │
│  │  Node.js   │                  │   │
│  │ Port: 3000 │                  │   │
│  └────────────┘                  │   │
│  Network: acquisitions-prod      │   │
└──────────────────────────────────┼───┘
                                   │
                                   ▼
                    ┌──────────────────────┐
                    │  Neon Cloud Database │
                    │   (Serverless PG)    │
                    └──────────────────────┘
```

---

## Quick Start

### Development

```bash
# Start with Neon Local
docker-compose -f docker-compose.dev.yml up --build

# Run migrations
docker-compose -f docker-compose.dev.yml exec app npm run db:migrate

# Access app at http://localhost:3000
```

### Production

```bash
# Start with Neon Cloud
docker-compose -f docker-compose.prod.yml up --build -d

# Run migrations
docker-compose -f docker-compose.prod.yml exec app npm run db:migrate

# Access app at http://localhost:3000
```

---

## Development Setup (Neon Local)

### What is Neon Local?

**Neon Local** is a Docker container that provides a local PostgreSQL database with Neon-like features:

- ✅ Fast local development
- ✅ No cloud dependencies
- ✅ Database branching support
- ✅ Free and offline-capable

Learn more: [Neon Local Docs](https://neon.com/docs/local/neon-local)

### Step-by-Step Setup

#### 1. Clone Repository

```bash
git clone https://github.com/adrianhajdin/acquisitions.git
cd acquisitions
```

#### 2. Configure Development Environment

The `.env.development` file should look like this:

```env
# Server Configuration
PORT=3000
NODE_ENV=development
LOG_LEVEL=debug

# Database - Neon Local
DATABASE_URL=postgres://postgres:postgres@neon-local:5432/main
USE_LOCAL_NEON=true

# Security
JWT_SECRET=dev-secret-key-change-in-production
ARCJET_KEY=your_arcjet_key_here
```

**Important**: Replace `ARCJET_KEY` with your actual key from [Arcjet](https://jsm.dev/dops25-arcjet).

#### 3. Start Development Environment

```bash
# Build and start (foreground)
docker-compose -f docker-compose.dev.yml up --build

# Or start in background (detached mode)
docker-compose -f docker-compose.dev.yml up -d --build
```

**What happens:**

1. Neon Local container starts on port `5432`
2. Waits for Neon Local health check to pass
3. App container starts and connects to Neon Local
4. Source code is mounted for hot reload

#### 4. Run Database Migrations

```bash
# Inside the running container
docker-compose -f docker-compose.dev.yml exec app npm run db:migrate

# Or generate new migrations
docker-compose -f docker-compose.dev.yml exec app npm run db:generate
```

#### 5. Access Your Application

- **API**: http://localhost:3000
- **Health Check**: http://localhost:3000/health
- **API Root**: http://localhost:3000/api
- **Database**: `localhost:5432` (user: `postgres`, password: `postgres`)

#### 6. View Logs

```bash
# All services
docker-compose -f docker-compose.dev.yml logs -f

# App only
docker-compose -f docker-compose.dev.yml logs -f app

# Neon Local only
docker-compose -f docker-compose.dev.yml logs -f neon-local
```

#### 7. Stop Development Environment

```bash
# Stop containers (keeps data)
docker-compose -f docker-compose.dev.yml down

# Stop and remove all data
docker-compose -f docker-compose.dev.yml down -v
```

### Development Features

✅ **Hot Reload**: Code changes automatically restart the server  
✅ **Volume Mounts**: Edit code on your machine, runs in container  
✅ **Debug Logging**: `LOG_LEVEL=debug` for detailed output  
✅ **Local Database**: No internet required after initial setup  
✅ **Git Branch Tracking**: Neon Local syncs with your git branches

---

## Production Setup (Neon Cloud)

### Step-by-Step Setup

#### 1. Get Neon Cloud Database

1. Sign up at [Neon](https://jsm.dev/dops25-neon)
2. Create a new project
3. Copy your connection string:
   ```
   postgresql://user:pass@ep-xxx.region.aws.neon.tech/dbname?sslmode=require
   ```

#### 2. Configure Production Environment

Edit `.env.production`:

```env
# Server Configuration
PORT=3000
NODE_ENV=production
LOG_LEVEL=info

# Database - Neon Cloud
DATABASE_URL=postgresql://neondb_owner:npg_xxx@ep-delicate-darkness-xxx.eu-west-2.aws.neon.tech/neondb?sslmode=require&channel_binding=require
USE_LOCAL_NEON=false

# Security (CHANGE THESE!)
JWT_SECRET=GENERATE_SECURE_RANDOM_STRING_HERE
ARCJET_KEY=your_arcjet_key_here
```

**🔒 Security Warning**: Never commit `.env.production` to Git!

#### 3. Generate Secure JWT Secret

```bash
# Generate a secure random string (Node.js)
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Or use OpenSSL
openssl rand -hex 32
```

Copy the output to `JWT_SECRET` in `.env.production`.

#### 4. Run Migrations (Before Starting App)

Option A - From your machine:

```bash
# Temporarily set production DATABASE_URL
$env:DATABASE_URL="your-neon-cloud-url"
npm run db:migrate
```

Option B - From Docker container (after starting):

```bash
docker-compose -f docker-compose.prod.yml exec app npm run db:migrate
```

#### 5. Start Production Environment

```bash
# Build and start (detached)
docker-compose -f docker-compose.prod.yml up --build -d

# View logs
docker-compose -f docker-compose.prod.yml logs -f
```

**What happens:**

1. Production-optimized Docker image is built
2. App connects to Neon Cloud database
3. Health checks monitor app status
4. Resource limits prevent memory/CPU overuse

#### 6. Verify Deployment

```bash
# Check container status
docker-compose -f docker-compose.prod.yml ps

# Test health endpoint
curl http://localhost:3000/health

# View resource usage
docker stats acquisitions-app-prod
```

Expected health response:

```json
{
  "status": "OK",
  "timestamp": "2026-01-27T...",
  "uptime": 123.45
}
```

#### 7. Stop Production Environment

```bash
docker-compose -f docker-compose.prod.yml down
```

### Production Features

✅ **Optimized Build**: Multi-stage Docker for smaller images  
✅ **Resource Limits**: 512MB RAM, 0.5 CPU max  
✅ **Health Monitoring**: Automatic health checks every 30s  
✅ **Non-Root User**: Runs as `nodejs:1001` for security  
✅ **Auto-Restart**: `restart: unless-stopped` policy  
✅ **Minimal Logs**: Only info-level logging

---

## Environment Variables

### Complete Reference

| Variable         | Dev Value     | Prod Value    | Description             |
| ---------------- | ------------- | ------------- | ----------------------- |
| `NODE_ENV`       | `development` | `production`  | Runtime environment     |
| `PORT`           | `3000`        | `3000`        | HTTP server port        |
| `LOG_LEVEL`      | `debug`       | `info`        | Winston log verbosity   |
| `DATABASE_URL`   | Neon Local    | Neon Cloud    | PostgreSQL connection   |
| `USE_LOCAL_NEON` | `true`        | `false`       | Enable Neon Local proxy |
| `JWT_SECRET`     | Dev key       | Secure random | JWT signing key         |
| `ARCJET_KEY`     | Your key      | Your key      | API security service    |

### Database URL Formats

**Development (Neon Local):**

```
postgres://postgres:postgres@neon-local:5432/main
```

- Host: `neon-local` (Docker service name)
- Port: `5432`
- User: `postgres`
- Password: `postgres`
- Database: `main`

**Production (Neon Cloud):**

```
postgresql://user:password@ep-xxx.region.aws.neon.tech/dbname?sslmode=require
```

- Host: Neon serverless endpoint
- SSL: Required
- Connection pooling: Enabled by default

---

## Database Migrations

### Using Drizzle ORM

#### Generate Migration

```bash
# Development
docker-compose -f docker-compose.dev.yml exec app npm run db:generate

# Production
docker-compose -f docker-compose.prod.yml exec app npm run db:generate
```

This creates SQL migration files in `drizzle/` based on schema changes in `src/models/`.

#### Apply Migration

```bash
# Development
docker-compose -f docker-compose.dev.yml exec app npm run db:migrate

# Production
docker-compose -f docker-compose.prod.yml exec app npm run db:migrate
```

#### Push Schema Directly (Dev Only)

```bash
# Skip migration files, push schema directly
docker-compose -f docker-compose.dev.yml exec app npx drizzle-kit push
```

⚠️ **Warning**: Only use `push` in development. Always generate migrations for production.

### Drizzle Studio

Access visual database interface:

```bash
# Development
docker-compose -f docker-compose.dev.yml exec app npm run db:studio
# Open http://localhost:4983

# Production (careful!)
docker-compose -f docker-compose.prod.yml exec app npm run db:studio
```

---

## Troubleshooting

### Issue: "Cannot connect to neon-local"

**Symptoms:**

```
Error: connect ECONNREFUSED neon-local:5432
```

**Solutions:**

```bash
# 1. Check if Neon Local is running
docker-compose -f docker-compose.dev.yml ps

# 2. Check Neon Local logs
docker-compose -f docker-compose.dev.yml logs neon-local

# 3. Restart Neon Local
docker-compose -f docker-compose.dev.yml restart neon-local

# 4. Rebuild everything
docker-compose -f docker-compose.dev.yml down -v
docker-compose -f docker-compose.dev.yml up --build
```

### Issue: "Port already in use"

**Symptoms:**

```
Error: bind: address already in use
```

**Solutions:**

Windows:

```powershell
# Find process using port 3000
netstat -ano | findstr :3000

# Kill process (replace PID)
taskkill /PID <process_id> /F
```

Linux/Mac:

```bash
# Find and kill process
lsof -ti:3000 | xargs kill -9
```

Or change port in `.env`:

```env
PORT=3001
```

### Issue: "Database migrations fail"

**Symptoms:**

```
Error: relation "users" does not exist
```

**Solutions:**

```bash
# 1. Verify database connection
docker-compose -f docker-compose.dev.yml exec app node -e "require('./src/config/database.js')"

# 2. Check if migrations exist
ls drizzle/

# 3. Generate migrations if missing
docker-compose -f docker-compose.dev.yml exec app npm run db:generate

# 4. Apply migrations
docker-compose -f docker-compose.dev.yml exec app npm run db:migrate

# 5. Or push schema directly (dev only)
docker-compose -f docker-compose.dev.yml exec app npx drizzle-kit push
```

### Issue: "Module not found" errors

**Symptoms:**

```
Error: Cannot find module '@config/logger.js'
```

**Solutions:**

```bash
# Rebuild without cache
docker-compose -f docker-compose.dev.yml build --no-cache

# Remove volumes and rebuild
docker-compose -f docker-compose.dev.yml down -v
docker-compose -f docker-compose.dev.yml up --build
```

### Issue: Production app can't connect to Neon Cloud

**Symptoms:**

```
Error: getaddrinfo ENOTFOUND
```

**Checklist:**

1. ✅ Verify `DATABASE_URL` in `.env.production`
2. ✅ Confirm `USE_LOCAL_NEON=false`
3. ✅ Check Neon project is active
4. ✅ Verify SSL requirements (`?sslmode=require`)
5. ✅ Test connection from host machine first:
   ```bash
   psql "postgresql://user:pass@host.neon.tech/db?sslmode=require"
   ```

---

## Best Practices

### Development

✅ **Do:**

- Use Neon Local for fast iterations
- Enable debug logging
- Mount source code for hot reload
- Keep `.env.development` in Git (no secrets)
- Run migrations after schema changes
- Use `docker-compose down -v` for clean slate

❌ **Don't:**

- Use production database in development
- Commit `.env` files with real credentials
- Skip migrations
- Run app as root user

### Production

✅ **Do:**

- Use strong JWT secrets (32+ characters, random)
- Set resource limits (memory, CPU)
- Enable health checks
- Use HTTPS with reverse proxy (nginx/Caddy)
- Monitor logs and metrics
- Inject secrets via CI/CD, not files
- Test migrations on staging first
- Use connection pooling
- Set `NODE_ENV=production`

❌ **Don't:**

- Commit `.env.production` to Git
- Use default passwords
- Disable health checks
- Run without resource limits
- Expose database ports publicly
- Use development secrets

### Security Checklist

- [ ] Change default JWT_SECRET
- [ ] Use strong passwords
- [ ] Enable SSL for database
- [ ] Run container as non-root
- [ ] Set resource limits
- [ ] Enable Arcjet protection
- [ ] Use HTTP-only cookies
- [ ] Validate all inputs (Zod)
- [ ] Enable CORS properly
- [ ] Keep dependencies updated

---

## Useful Commands

### Docker Compose

```bash
# Start services
docker-compose -f docker-compose.dev.yml up
docker-compose -f docker-compose.prod.yml up -d

# Rebuild images
docker-compose -f docker-compose.dev.yml up --build

# View logs (follow)
docker-compose -f docker-compose.dev.yml logs -f

# View logs (last 100 lines)
docker-compose -f docker-compose.dev.yml logs --tail=100

# Execute command in running container
docker-compose -f docker-compose.dev.yml exec app sh

# Run one-off command
docker-compose -f docker-compose.dev.yml run --rm app npm test

# Stop services
docker-compose -f docker-compose.dev.yml down

# Stop and remove volumes
docker-compose -f docker-compose.dev.yml down -v

# Restart specific service
docker-compose -f docker-compose.dev.yml restart app
```

### Docker

```bash
# List running containers
docker ps

# View logs
docker logs acquisitions-app-dev -f

# Execute shell in container
docker exec -it acquisitions-app-dev sh

# View resource usage
docker stats

# Inspect container
docker inspect acquisitions-app-dev

# Remove unused images
docker image prune -a

# Remove unused volumes
docker volume prune
```

### Application

```bash
# Run tests
docker-compose -f docker-compose.dev.yml exec app npm test

# Lint code
docker-compose -f docker-compose.dev.yml exec app npm run lint

# Format code
docker-compose -f docker-compose.dev.yml exec app npm run format

# Database studio
docker-compose -f docker-compose.dev.yml exec app npm run db:studio
```

---

## Testing the Setup

### 1. Health Check

```bash
curl http://localhost:3000/health
```

Expected:

```json
{
  "status": "OK",
  "timestamp": "2026-01-27T03:58:16.000Z",
  "uptime": 45.678
}
```

### 2. Sign Up

```bash
curl -X POST http://localhost:3000/api/auth/sign-up \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "email": "john@example.com",
    "password": "password123",
    "role": "user"
  }'
```

### 3. Sign In

```bash
curl -X POST http://localhost:3000/api/auth/sign-in \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }' \
  -c cookies.txt
```

### 4. Get Users (Authenticated)

```bash
curl http://localhost:3000/api/users \
  -b cookies.txt
```

---

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Deploy Production

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v3

      - name: Create .env.production
        run: |
          echo "NODE_ENV=production" >> .env.production
          echo "DATABASE_URL=${{ secrets.DATABASE_URL }}" >> .env.production
          echo "JWT_SECRET=${{ secrets.JWT_SECRET }}" >> .env.production
          echo "ARCJET_KEY=${{ secrets.ARCJET_KEY }}" >> .env.production
          echo "USE_LOCAL_NEON=false" >> .env.production

      - name: Build production image
        run: docker-compose -f docker-compose.prod.yml build

      - name: Run migrations
        run: docker-compose -f docker-compose.prod.yml run --rm app npm run db:migrate

      - name: Start production
        run: docker-compose -f docker-compose.prod.yml up -d

      - name: Health check
        run: |
          sleep 10
          curl -f http://localhost:3000/health || exit 1
```

---

## Additional Resources

- [Neon Documentation](https://neon.tech/docs)
- [Neon Local Guide](https://neon.com/docs/local/neon-local)
- [Docker Compose Docs](https://docs.docker.com/compose/)
- [Drizzle ORM](https://orm.drizzle.team/)
- [Express Best Practices](https://expressjs.com/en/advanced/best-practice-performance.html)

---

## Need Help?

1. Check [Troubleshooting](#troubleshooting) section
2. Review container logs: `docker-compose logs -f`
3. Join [Discord Community](https://discord.com/invite/n6EdbFJ)
4. Open [GitHub Issue](https://github.com/adrianhajdin/acquisitions/issues)

---

**Happy Dockerizing! 🐳🚀**
