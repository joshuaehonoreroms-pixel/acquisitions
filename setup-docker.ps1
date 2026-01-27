# Docker Setup Script for Acquisitions API (PowerShell)
# This script helps you set up the Docker environment for the first time

$ErrorActionPreference = "Stop"

Write-Host "🐳 Acquisitions API - Docker Setup" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Function to print colored messages
function Print-Success {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor Green
}

function Print-Error {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor Red
}

function Print-Warning {
    param([string]$Message)
    Write-Host "⚠ $Message" -ForegroundColor Yellow
}

function Print-Info {
    param([string]$Message)
    Write-Host "ℹ $Message" -ForegroundColor Blue
}

# Check if Docker is installed
Write-Host "Checking prerequisites..."
Write-Host ""

try {
    $null = docker --version
    Print-Success "Docker is installed"
} catch {
    Print-Error "Docker is not installed!"
    Write-Host "  Please install Docker Desktop from: https://docs.docker.com/get-docker/"
    exit 1
}

# Check if Docker is running
try {
    $null = docker info 2>&1
    Print-Success "Docker is running"
} catch {
    Print-Error "Docker is not running!"
    Write-Host "  Please start Docker Desktop and try again."
    exit 1
}

# Check if Docker Compose is available
try {
    $null = docker compose version
    Print-Success "Docker Compose is available"
} catch {
    Print-Error "Docker Compose is not available!"
    Write-Host "  Please install Docker Compose or update Docker Desktop."
    exit 1
}

Write-Host ""
Write-Host "Setting up environment files..."
Write-Host ""

# Check and create .env.development
if (Test-Path ".env.development") {
    Print-Warning ".env.development already exists (skipping)"
} else {
    if (Test-Path ".env.example") {
        Copy-Item ".env.example" ".env.development"
        
        # Update with development defaults
        (Get-Content ".env.development") `
            -replace 'DATABASE_URL=.*', 'DATABASE_URL=postgres://postgres:postgres@neon-local:5432/main' `
            -replace 'NODE_ENV=.*', 'NODE_ENV=development' `
            -replace 'LOG_LEVEL=.*', 'LOG_LEVEL=debug' `
            -replace 'USE_LOCAL_NEON=.*', 'USE_LOCAL_NEON=true' |
            Set-Content ".env.development"
        
        Print-Success "Created .env.development"
    } else {
        Print-Error ".env.example not found! Cannot create .env.development"
        exit 1
    }
}

# Check and create .env.production
if (Test-Path ".env.production") {
    Print-Warning ".env.production already exists (skipping)"
} else {
    if (Test-Path ".env.example") {
        Copy-Item ".env.example" ".env.production"
        
        # Update with production defaults
        (Get-Content ".env.production") `
            -replace 'NODE_ENV=.*', 'NODE_ENV=production' `
            -replace 'LOG_LEVEL=.*', 'LOG_LEVEL=info' `
            -replace 'USE_LOCAL_NEON=.*', 'USE_LOCAL_NEON=false' |
            Set-Content ".env.production"
        
        Print-Success "Created .env.production (needs configuration!)"
        Print-Warning "You must update .env.production with your Neon Cloud URL and secrets!"
    } else {
        Print-Error ".env.example not found! Cannot create .env.production"
        exit 1
    }
}

Write-Host ""
Write-Host "Setting up directories..."
Write-Host ""

# Create necessary directories
if (-not (Test-Path ".neon_local")) {
    New-Item -ItemType Directory -Path ".neon_local" | Out-Null
}
Print-Success "Created .neon_local/ directory"

if (-not (Test-Path "logs")) {
    New-Item -ItemType Directory -Path "logs" | Out-Null
}
Print-Success "Created logs/ directory"

# Update .gitignore
if (Test-Path ".gitignore") {
    $gitignore = Get-Content ".gitignore" -Raw
    
    if ($gitignore -notmatch ".neon_local/") {
        Add-Content ".gitignore" "`n.neon_local/"
        Print-Success "Added .neon_local/ to .gitignore"
    }
    
    if ($gitignore -notmatch "logs/") {
        Add-Content ".gitignore" "`nlogs/"
        Print-Success "Added logs/ to .gitignore"
    }
}

Write-Host ""
Write-Host "Checking Docker images..."
Write-Host ""

# Pull Neon Local image
Print-Info "Pulling Neon Local image (this may take a few minutes)..."
try {
    docker pull neondatabase/neon_local:latest | Out-Null
    Print-Success "Neon Local image ready"
} catch {
    Print-Error "Failed to pull Neon Local image"
    exit 1
}

Write-Host ""
Write-Host "Building application Docker image..."
Write-Host ""

# Build the development image
Print-Info "Building development image..."
try {
    docker compose -f docker-compose.dev.yml build
    Print-Success "Development image built successfully"
} catch {
    Print-Error "Failed to build development image"
    exit 1
}

Write-Host ""
Write-Host "Running database migrations..."
Write-Host ""

# Start containers temporarily to run migrations
Print-Info "Starting containers to apply migrations..."
docker compose -f docker-compose.dev.yml up -d

# Wait for Neon Local to be ready
Print-Info "Waiting for Neon Local to be ready..."
Start-Sleep -Seconds 10

# Check if Neon Local is healthy
$maxAttempts = 30
$ready = $false

for ($i = 1; $i -le $maxAttempts; $i++) {
    try {
        $result = docker compose -f docker-compose.dev.yml exec -T neon-local pg_isready -U postgres 2>&1
        if ($LASTEXITCODE -eq 0) {
            Print-Success "Neon Local is ready"
            $ready = $true
            break
        }
    } catch {}
    
    if ($i -eq $maxAttempts) {
        Print-Error "Neon Local failed to start"
        docker compose -f docker-compose.dev.yml logs neon-local
        exit 1
    }
    Start-Sleep -Seconds 2
}

# Run migrations
Print-Info "Applying database migrations..."
try {
    docker compose -f docker-compose.dev.yml exec -T app npm run db:migrate
    Print-Success "Database migrations applied"
} catch {
    Print-Warning "Migrations failed or no migrations to apply"
}

# Stop containers
Print-Info "Stopping containers..."
docker compose -f docker-compose.dev.yml down

Write-Host ""
Write-Host "======================================" -ForegroundColor Green
Write-Host "✓ Docker setup completed successfully!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:"
Write-Host ""
Write-Host "1. " -NoNewline
Write-Host "Development Mode:" -ForegroundColor Blue
Write-Host "   Start with: docker-compose -f docker-compose.dev.yml up"
Write-Host "   Or use:     npm run dev:docker"
Write-Host "   Access at:  http://localhost:3000"
Write-Host ""
Write-Host "2. " -NoNewline
Write-Host "Production Mode:" -ForegroundColor Blue
Write-Host "   a. Update .env.production with your Neon Cloud URL"
Write-Host "   b. Generate secure JWT_SECRET:"
Write-Host "      node -e `"console.log(require('crypto').randomBytes(32).toString('hex'))`""
Write-Host "   c. Start with: docker-compose -f docker-compose.prod.yml up -d"
Write-Host ""
Write-Host "3. " -NoNewline
Write-Host "Useful Commands:" -ForegroundColor Blue
Write-Host "   View logs:     docker-compose -f docker-compose.dev.yml logs -f"
Write-Host "   Stop:          docker-compose -f docker-compose.dev.yml down"
Write-Host "   Clean reset:   docker-compose -f docker-compose.dev.yml down -v"
Write-Host ""
Write-Host "4. " -NoNewline
Write-Host "Documentation:" -ForegroundColor Blue
Write-Host "   Full guide:    See DOCKER_SETUP.md"
Write-Host "   Quick ref:     See DOCKER_QUICK_REFERENCE.md"
Write-Host ""
Print-Success "Setup complete! Happy coding! 🚀"
