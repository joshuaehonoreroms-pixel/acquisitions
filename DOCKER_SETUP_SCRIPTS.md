# 🚀 Docker Setup Scripts

This document explains the setup scripts available for quickly configuring your Docker environment.

---

## 📜 Available Scripts

### 1. `setup-docker.sh` (Bash - Linux/Mac/Git Bash)

### 2. `setup-docker.ps1` (PowerShell - Windows)

Both scripts perform the same tasks but are optimized for their respective platforms.

---

## 🎯 What the Setup Script Does

The setup script automates the entire Docker environment configuration:

### ✅ Checks Prerequisites

- Verifies Docker is installed
- Confirms Docker is running
- Validates Docker Compose availability

### ✅ Creates Environment Files

- Generates `.env.development` from `.env.example`
- Generates `.env.production` from `.env.example`
- Configures default values for each environment

### ✅ Sets Up Directories

- Creates `.neon_local/` for Neon Local data
- Creates `logs/` for application logs
- Updates `.gitignore` to exclude these directories

### ✅ Prepares Docker Images

- Pulls `neondatabase/neon_local:latest` image
- Builds your application Docker image

### ✅ Initializes Database

- Starts containers temporarily
- Waits for Neon Local to be healthy
- Runs database migrations
- Stops containers after setup

---

## 🏃 How to Run

### On Windows (PowerShell)

**Option 1: Using npm (Recommended)**

```powershell
npm run docker:setup:win
```

**Option 2: Direct execution**

```powershell
powershell -ExecutionPolicy Bypass -File ./setup-docker.ps1
```

**Option 3: If you have Git Bash**

```bash
bash ./setup-docker.sh
```

### On Linux/Mac

**Option 1: Using npm**

```bash
npm run docker:setup
```

**Option 2: Direct execution**

```bash
chmod +x setup-docker.sh
./setup-docker.sh
```

### Using Git Bash on Windows

```bash
bash ./setup-docker.sh
```

---

## 📋 What Happens Step by Step

### 1. Prerequisites Check

```
🐳 Acquisitions API - Docker Setup
====================================

Checking prerequisites...

✓ Docker is installed
✓ Docker is running
✓ Docker Compose is available
```

### 2. Environment Files

```
Setting up environment files...

✓ Created .env.development
✓ Created .env.production (needs configuration!)
⚠ You must update .env.production with your Neon Cloud URL and secrets!
```

### 3. Directory Setup

```
Setting up directories...

✓ Created .neon_local/ directory
✓ Created logs/ directory
✓ Added .neon_local/ to .gitignore
✓ Added logs/ to .gitignore
```

### 4. Docker Images

```
Checking Docker images...

ℹ Pulling Neon Local image (this may take a few minutes)...
✓ Neon Local image ready
```

### 5. Build Application

```
Building application Docker image...

ℹ Building development image...
✓ Development image built successfully
```

### 6. Database Setup

```
Running database migrations...

ℹ Starting containers to apply migrations...
ℹ Waiting for Neon Local to be ready...
✓ Neon Local is ready
ℹ Applying database migrations...
✓ Database migrations applied
ℹ Stopping containers...
```

### 7. Completion

```
======================================
✓ Docker setup completed successfully!
======================================

Next steps:

1. Development Mode:
   Start with: docker-compose -f docker-compose.dev.yml up
   Or use:     npm run dev:docker
   Access at:  http://localhost:3000

2. Production Mode:
   a. Update .env.production with your Neon Cloud URL
   b. Generate secure JWT_SECRET:
      node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
   c. Start with: docker-compose -f docker-compose.prod.yml up -d

3. Useful Commands:
   View logs:     docker-compose -f docker-compose.dev.yml logs -f
   Stop:          docker-compose -f docker-compose.dev.yml down
   Clean reset:   docker-compose -f docker-compose.dev.yml down -v

4. Documentation:
   Full guide:    See DOCKER_SETUP.md
   Quick ref:     See DOCKER_QUICK_REFERENCE.md

✓ Setup complete! Happy coding! 🚀
```

---

## ⚠️ Important Notes

### Environment Files

After running the setup script:

1. **`.env.development`** is ready to use
   - Pre-configured for Neon Local
   - Just add your `ARCJET_KEY`

2. **`.env.production`** needs configuration
   - Replace `DATABASE_URL` with your Neon Cloud URL
   - Generate and set a secure `JWT_SECRET`
   - Add your `ARCJET_KEY`

### First Time Setup

The script is **idempotent** - you can run it multiple times safely:

- Existing files won't be overwritten
- You'll see warnings if files already exist
- Safe to re-run after failed attempts

### What Gets Created

```
acquisitions/
├── .env.development      ← Created (if not exists)
├── .env.production       ← Created (if not exists)
├── .neon_local/          ← Created directory
├── logs/                 ← Created directory
└── .gitignore            ← Updated
```

---

## 🔧 Troubleshooting

### "Docker is not running"

**Solution:**

1. Start Docker Desktop
2. Wait for it to fully start (green indicator)
3. Run the setup script again

### "Failed to pull Neon Local image"

**Possible causes:**

- No internet connection
- Docker Hub is down
- Corporate firewall blocking Docker Hub

**Solution:**

```bash
# Try manually
docker pull neondatabase/neon_local:latest

# Or check Docker Hub status
# https://status.docker.com/
```

### "Neon Local failed to start"

**Solution:**

```bash
# Clean up and try again
docker-compose -f docker-compose.dev.yml down -v
npm run docker:setup:win  # or npm run docker:setup
```

### "Migrations failed"

This is usually OK on first run if:

- No schema changes exist yet
- Migrations were already applied

**To verify:**

```bash
# Check if tables exist
docker-compose -f docker-compose.dev.yml up -d
docker-compose -f docker-compose.dev.yml exec neon-local psql -U postgres -d main -c "\dt"
```

### PowerShell Execution Policy Error

**Error:**

```
cannot be loaded because running scripts is disabled on this system
```

**Solution:**

```powershell
# Run with bypass (one-time)
powershell -ExecutionPolicy Bypass -File ./setup-docker.ps1

# Or change policy permanently (admin required)
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

## 🎯 After Setup

### Start Development

```bash
# Start with Neon Local
docker-compose -f docker-compose.dev.yml up

# Access API
curl http://localhost:3000/health
```

### Configure Production

```bash
# 1. Edit .env.production
# 2. Add your Neon Cloud URL
# 3. Generate JWT secret
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# 4. Start production
docker-compose -f docker-compose.prod.yml up -d
```

---

## 📚 Related Documentation

- **[DOCKER_SETUP.md](./DOCKER_SETUP.md)** - Complete Docker guide
- **[DOCKER_QUICK_REFERENCE.md](./DOCKER_QUICK_REFERENCE.md)** - Quick commands
- **[README.md](./README.md)** - Project overview

---

## 🆘 Need Help?

1. Check the output carefully - errors are color-coded
2. Review [DOCKER_SETUP.md](./DOCKER_SETUP.md) troubleshooting section
3. Ensure Docker Desktop is running
4. Try cleaning up and re-running:
   ```bash
   docker-compose -f docker-compose.dev.yml down -v
   npm run docker:setup:win  # or docker:setup
   ```

---

**The setup script makes getting started with Docker quick and painless! 🎉**
