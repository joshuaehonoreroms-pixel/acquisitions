#!/bin/bash

# Docker Setup Script for Acquisitions API
# This script helps you set up the Docker environment for the first time

set -e  # Exit on error

echo "🐳 Acquisitions API - Docker Setup"
echo "===================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored messages
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Check if Docker is installed
echo "Checking prerequisites..."
echo ""

if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed!"
    echo "  Please install Docker Desktop from: https://docs.docker.com/get-docker/"
    exit 1
else
    print_success "Docker is installed"
fi

# Check if Docker is running
if ! docker info &> /dev/null; then
    print_error "Docker is not running!"
    echo "  Please start Docker Desktop and try again."
    exit 1
else
    print_success "Docker is running"
fi

# Check if Docker Compose is available
if ! docker compose version &> /dev/null; then
    print_error "Docker Compose is not available!"
    echo "  Please install Docker Compose or update Docker Desktop."
    exit 1
else
    print_success "Docker Compose is available"
fi

echo ""
echo "Setting up environment files..."
echo ""

# Check and create .env.development
if [ -f ".env.development" ]; then
    print_warning ".env.development already exists (skipping)"
else
    if [ -f ".env.example" ]; then
        cp .env.example .env.development
        
        # Update with development defaults
        sed -i 's|DATABASE_URL=.*|DATABASE_URL=postgres://postgres:postgres@neon-local:5432/main|g' .env.development
        sed -i 's|NODE_ENV=.*|NODE_ENV=development|g' .env.development
        sed -i 's|LOG_LEVEL=.*|LOG_LEVEL=debug|g' .env.development
        sed -i 's|USE_LOCAL_NEON=.*|USE_LOCAL_NEON=true|g' .env.development
        
        print_success "Created .env.development"
    else
        print_error ".env.example not found! Cannot create .env.development"
        exit 1
    fi
fi

# Check and create .env.production
if [ -f ".env.production" ]; then
    print_warning ".env.production already exists (skipping)"
else
    if [ -f ".env.example" ]; then
        cp .env.example .env.production
        
        # Update with production defaults
        sed -i 's|NODE_ENV=.*|NODE_ENV=production|g' .env.production
        sed -i 's|LOG_LEVEL=.*|LOG_LEVEL=info|g' .env.production
        sed -i 's|USE_LOCAL_NEON=.*|USE_LOCAL_NEON=false|g' .env.production
        
        print_success "Created .env.production (needs configuration!)"
        print_warning "You must update .env.production with your Neon Cloud URL and secrets!"
    else
        print_error ".env.example not found! Cannot create .env.production"
        exit 1
    fi
fi

echo ""
echo "Setting up directories..."
echo ""

# Create necessary directories
mkdir -p .neon_local
print_success "Created .neon_local/ directory"

mkdir -p logs
print_success "Created logs/ directory"

# Update .gitignore
if [ -f ".gitignore" ]; then
    if ! grep -q ".neon_local/" .gitignore; then
        echo ".neon_local/" >> .gitignore
        print_success "Added .neon_local/ to .gitignore"
    fi
    
    if ! grep -q "logs/" .gitignore; then
        echo "logs/" >> .gitignore
        print_success "Added logs/ to .gitignore"
    fi
fi

echo ""
echo "Checking Docker images..."
echo ""

# Pull Neon Local image
print_info "Pulling Neon Local image (this may take a few minutes)..."
if docker pull neondatabase/neon_local:latest; then
    print_success "Neon Local image ready"
else
    print_error "Failed to pull Neon Local image"
    exit 1
fi

echo ""
echo "Building application Docker image..."
echo ""

# Build the development image
print_info "Building development image..."
if docker compose -f docker-compose.dev.yml build; then
    print_success "Development image built successfully"
else
    print_error "Failed to build development image"
    exit 1
fi

echo ""
echo "Running database migrations..."
echo ""

# Start containers temporarily to run migrations
print_info "Starting containers to apply migrations..."
docker compose -f docker-compose.dev.yml up -d

# Wait for Neon Local to be ready
print_info "Waiting for Neon Local to be ready..."
sleep 10

# Check if Neon Local is healthy
for i in {1..30}; do
    if docker compose -f docker-compose.dev.yml exec -T neon-local pg_isready -U postgres &> /dev/null; then
        print_success "Neon Local is ready"
        break
    fi
    if [ $i -eq 30 ]; then
        print_error "Neon Local failed to start"
        docker compose -f docker-compose.dev.yml logs neon-local
        exit 1
    fi
    sleep 2
done

# Run migrations
print_info "Applying database migrations..."
if docker compose -f docker-compose.dev.yml exec -T app npm run db:migrate; then
    print_success "Database migrations applied"
else
    print_warning "Migrations failed or no migrations to apply"
fi

# Stop containers
print_info "Stopping containers..."
docker compose -f docker-compose.dev.yml down

echo ""
echo "======================================"
echo -e "${GREEN}✓ Docker setup completed successfully!${NC}"
echo "======================================"
echo ""
echo "Next steps:"
echo ""
echo "1. ${BLUE}Development Mode:${NC}"
echo "   Start with: docker-compose -f docker-compose.dev.yml up"
echo "   Or use:     npm run dev:docker"
echo "   Access at:  http://localhost:3000"
echo ""
echo "2. ${BLUE}Production Mode:${NC}"
echo "   a. Update .env.production with your Neon Cloud URL"
echo "   b. Generate secure JWT_SECRET:"
echo "      node -e \"console.log(require('crypto').randomBytes(32).toString('hex'))\""
echo "   c. Start with: docker-compose -f docker-compose.prod.yml up -d"
echo ""
echo "3. ${BLUE}Useful Commands:${NC}"
echo "   View logs:     docker-compose -f docker-compose.dev.yml logs -f"
echo "   Stop:          docker-compose -f docker-compose.dev.yml down"
echo "   Clean reset:   docker-compose -f docker-compose.dev.yml down -v"
echo ""
echo "4. ${BLUE}Documentation:${NC}"
echo "   Full guide:    See DOCKER_SETUP.md"
echo "   Quick ref:     See DOCKER_QUICK_REFERENCE.md"
echo ""
print_success "Setup complete! Happy coding! 🚀"
