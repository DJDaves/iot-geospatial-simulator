cat > scripts/install.sh << 'EOF'
#!/bin/bash
# install.sh - Complete IoT Simulator Installer

set -e

echo "🚀 IoT Geospatial Simulator - Complete Installer"
echo "================================================"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check dependencies
check_deps() {
    echo "🔍 Checking dependencies..."
    
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}✗ Docker not installed${NC}"
        echo "Install Docker from: https://docs.docker.com/get-docker/"
        exit 1
    fi
    echo -e "${GREEN}✓ Docker OK${NC}"
    
    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        echo -e "${RED}✗ Docker Compose not found${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓ Docker Compose OK${NC}"
}

# Create .env file
create_env() {
    echo "⚙️  Creating configuration..."
    
    if [ -f ".env" ]; then
        echo -e "${YELLOW}⚠ .env already exists${NC}"
        read -p "Overwrite? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            return
        fi
    fi
    
    # Generate secure passwords
    DB_PASSWORD=$(openssl rand -base64 32 | tr -dc 'a-zA-Z0-9' | head -c 16)
    SECRET_KEY=$(openssl rand -base64 48)
    
    cat > .env << EOF
# IoT Geospatial Simulator Configuration
# Generated on $(date)

# Ports
WEB_UI_PORT=8080
N8N_PORT=5678
POSTGRES_PORT=5432
GRAFANA_PORT=3000

# Database
POSTGRES_PASSWORD=${DB_PASSWORD}
DB_HOST=postgres
DB_PORT=5432
DB_NAME=iot_geospatial
DB_USER=postgres

# Web Application
SECRET_KEY=${SECRET_KEY}
FLASK_ENV=production

# n8n
N8N_PROTOCOL=http

# Security
ADMIN_EMAIL=djdavesc@gmail.com
EOF
    
    echo -e "${GREEN}✓ Configuration created${NC}"
    echo "🔐 Database password generated"
    echo "📁 Check .env file for all credentials"
}

# Start services
start_services() {
    echo "🚀 Starting Docker services..."
    
    # Use docker-compose or docker compose
    if command -v docker-compose &> /dev/null; then
        COMPOSE_CMD="docker-compose"
    else
        COMPOSE_CMD="docker compose"
    fi
    
    $COMPOSE_CMD up -d
    
    echo -e "${GREEN}✓ Services started${NC}"
}

# Wait for services
wait_for_services() {
    echo "⏳ Waiting for services to be ready..."
    
    # Wait for PostgreSQL
    for i in {1..30}; do
        if docker-compose exec postgres pg_isready -U postgres > /dev/null 2>&1; then
            echo -e "${GREEN}✓ PostgreSQL ready${NC}"
            break
        fi
        echo -n "."
        sleep 2
    done
    
    # Initialize database
    echo "🗄️  Initializing database..."
    docker-compose exec -T postgres psql -U postgres -d iot_geospatial -f /docker-entrypoint-initdb.d/init-db.sql
}

# Show summary
show_summary() {
    echo -e "${GREEN}"
    echo "╔══════════════════════════════════════════════════╗"
    echo "║           INSTALLATION COMPLETED!               ║"
    echo "╠══════════════════════════════════════════════════╣"
    echo "║                                                  ║"
    echo "║  🌐 Access URLs:                                 ║"
    echo "║                                                  ║"
    echo "║     • Web UI:      http://localhost:8080        ║"
    echo "║     • n8n:         http://localhost:5678        ║"
    echo "║     • PostgreSQL:  localhost:5432               ║"
    echo "║                                                  ║"
    echo "║  🔑 Credentials saved in: .env                   ║"
    echo "║                                                  ║"
    echo "║  🛠️  Management commands:                         ║"
    echo "║                                                  ║"
    echo "║     ./scripts/start.sh    - Start services       ║"
    echo "║     ./scripts/stop.sh     - Stop services       ║"
    echo "║     ./scripts/status.sh   - Check status        ║"
    echo "║     ./scripts/logs.sh     - View logs           ║"
    echo "║                                                  ║"
    echo "╚══════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Main execution
main() {
    check_deps
    create_env
    start_services
    wait_for_services
    show_summary
}

main "$@"
EOF
chmod +x scripts/install.sh
