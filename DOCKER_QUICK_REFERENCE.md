# 🚀 Docker Quick Reference

Quick commands for common Docker operations with the Acquisitions API.

---

## 🏃 Quick Start

### Development (Neon Local)

```bash
# Start everything
docker-compose -f docker-compose.dev.yml up --build

# Run in background
docker-compose -f docker-compose.dev.yml up -d --build

# Run migrations
docker-compose -f docker-compose.dev.yml exec app npm run db:migrate

# View logs
docker-compose -f docker-compose.dev.yml logs -f

# Stop everything
docker-compose -f docker-compose.dev.yml down
```

### Production (Neon Cloud)

```bash
# Start in production mode
docker-compose -f docker-compose.prod.yml up -d --build

# Run migrations
docker-compose -f docker-compose.prod.yml exec app npm run db:migrate

# View logs
docker-compose -f docker-compose.prod.yml logs -f app

# Stop
docker-compose -f docker-compose.prod.yml down
```

---

## 📝 Common Operations

### Logs

```bash
# Follow all logs
docker-compose -f docker-compose.dev.yml logs -f

# Follow app logs only
docker-compose -f docker-compose.dev.yml logs -f app

# Last 100 lines
docker-compose -f docker-compose.dev.yml logs --tail=100 app

# Since timestamp
docker-compose -f docker-compose.dev.yml logs --since 2026-01-27T03:00:00
```

### Restart Services

```bash
# Restart app only
docker-compose -f docker-compose.dev.yml restart app

# Restart all
docker-compose -f docker-compose.dev.yml restart
```

### Shell Access

```bash
# Open shell in app container
docker-compose -f docker-compose.dev.yml exec app sh

# Open shell in Neon Local
docker-compose -f docker-compose.dev.yml exec neon-local psql -U postgres -d main

# Run single command
docker-compose -f docker-compose.dev.yml exec app npm run lint
```

### Database Operations

```bash
# Generate migrations
docker-compose -f docker-compose.dev.yml exec app npm run db:generate

# Run migrations
docker-compose -f docker-compose.dev.yml exec app npm run db:migrate

# Open Drizzle Studio
docker-compose -f docker-compose.dev.yml exec app npm run db:studio

# Push schema (dev only)
docker-compose -f docker-compose.dev.yml exec app npx drizzle-kit push
```

### Clean Up

```bash
# Stop and remove containers (keeps volumes)
docker-compose -f docker-compose.dev.yml down

# Stop and remove everything including data
docker-compose -f docker-compose.dev.yml down -v

# Remove unused Docker resources
docker system prune -a --volumes
```

---

## 🔍 Debugging

### Check Status

```bash
# List running containers
docker-compose -f docker-compose.dev.yml ps

# View resource usage
docker stats

# Inspect container
docker inspect acquisitions-app-dev
```

### Health Checks

```bash
# Test health endpoint
curl http://localhost:3000/health

# Check container health
docker inspect --format='{{.State.Health.Status}}' acquisitions-app-dev
```

### Network Debugging

```bash
# Test connectivity between containers
docker-compose -f docker-compose.dev.yml exec app ping neon-local

# View network details
docker network inspect acquisitions-dev
```

---

## 🛠️ Troubleshooting

### Port Conflicts

**Windows:**

```powershell
# Find process on port 3000
netstat -ano | findstr :3000

# Kill process
taskkill /PID <process_id> /F
```

**Linux/Mac:**

```bash
# Find and kill process
lsof -ti:3000 | xargs kill -9
```

### Cannot Connect to Database

```bash
# Check Neon Local is healthy
docker-compose -f docker-compose.dev.yml exec neon-local pg_isready

# View Neon Local logs
docker-compose -f docker-compose.dev.yml logs neon-local

# Restart database
docker-compose -f docker-compose.dev.yml restart neon-local
```

### Module Not Found

```bash
# Rebuild without cache
docker-compose -f docker-compose.dev.yml build --no-cache app

# Clean rebuild
docker-compose -f docker-compose.dev.yml down -v
docker-compose -f docker-compose.dev.yml up --build
```

### Migrations Fail

```bash
# Check database connection
docker-compose -f docker-compose.dev.yml exec app node -e "require('./src/config/database.js')"

# Force push schema (dev only)
docker-compose -f docker-compose.dev.yml exec app npx drizzle-kit push
```

---

## 📊 Monitoring

### Resource Usage

```bash
# Live resource stats
docker stats acquisitions-app-dev acquisitions-neon-local

# One-time stats
docker stats --no-stream
```

### Health Monitoring

```bash
# Continuous health checks
watch -n 5 'curl -s http://localhost:3000/health | jq'

# Container health status
docker inspect --format='{{json .State.Health}}' acquisitions-app-dev | jq
```

---

## 🧪 Testing

### Run Tests

```bash
# All tests
docker-compose -f docker-compose.dev.yml exec app npm test

# With coverage
docker-compose -f docker-compose.dev.yml exec app npm test -- --coverage

# Watch mode
docker-compose -f docker-compose.dev.yml exec app npm test -- --watch
```

### API Testing

```bash
# Sign up
curl -X POST http://localhost:3000/api/auth/sign-up \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","email":"test@test.com","password":"password123"}'

# Sign in (save cookie)
curl -X POST http://localhost:3000/api/auth/sign-in \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"password123"}' \
  -c cookies.txt

# Get users (authenticated)
curl http://localhost:3000/api/users -b cookies.txt
```

---

## 🔐 Security

### Update Secrets

```bash
# Generate new JWT secret
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Update .env.production with new secret
# Then rebuild and restart
docker-compose -f docker-compose.prod.yml up -d --build
```

### Check Security

```bash
# Verify non-root user
docker-compose -f docker-compose.dev.yml exec app whoami

# Check exposed ports
docker port acquisitions-app-dev
```

---

## 📦 Backup & Restore

### Database Backup (Neon Local)

```bash
# Backup database
docker-compose -f docker-compose.dev.yml exec neon-local pg_dump -U postgres main > backup.sql

# Restore database
docker-compose -f docker-compose.dev.yml exec -T neon-local psql -U postgres main < backup.sql
```

### Volume Backup

```bash
# Backup logs volume
docker run --rm -v acquisitions_logs:/data -v $(pwd):/backup alpine tar czf /backup/logs-backup.tar.gz /data

# Restore logs volume
docker run --rm -v acquisitions_logs:/data -v $(pwd):/backup alpine tar xzf /backup/logs-backup.tar.gz -C /
```

---

## 🎯 Production Deployment

### Pre-Deployment Checklist

- [ ] Update `.env.production` with real credentials
- [ ] Generate strong JWT_SECRET
- [ ] Test migrations on staging
- [ ] Build production image
- [ ] Run health checks
- [ ] Setup monitoring

### Deploy

```bash
# Pull latest code
git pull origin main

# Build production image
docker-compose -f docker-compose.prod.yml build

# Run migrations
docker-compose -f docker-compose.prod.yml run --rm app npm run db:migrate

# Start production
docker-compose -f docker-compose.prod.yml up -d

# Verify deployment
curl http://localhost:3000/health
```

### Zero-Downtime Deployment

```bash
# Scale up new version
docker-compose -f docker-compose.prod.yml up -d --scale app=2 --no-recreate

# Wait for health checks
sleep 30

# Stop old containers
docker stop acquisitions-app-prod-old

# Remove old containers
docker rm acquisitions-app-prod-old
```

---

## 📚 Additional Resources

- [Full Docker Setup Guide](./DOCKER_SETUP.md)
- [Docker Documentation](https://docs.docker.com)
- [Docker Compose Reference](https://docs.docker.com/compose/compose-file/)
- [Neon Local Docs](https://neon.com/docs/local/neon-local)

---

**For detailed explanations, see [DOCKER_SETUP.md](./DOCKER_SETUP.md)**
