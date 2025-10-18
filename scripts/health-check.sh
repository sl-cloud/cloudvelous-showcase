#!/bin/bash

# Cloudvelous Showcase - Health Check Script
# This script checks the health of all services in the Cloudvelous system

set -e

echo "🏥 Cloudvelous Showcase - Health Check"
echo "====================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Service URLs
declare -A SERVICES=(
    ["PHP CRM Gateway"]="http://localhost:8000/health"
    ["C# Analytics API"]="http://localhost:5000/health"
    ["Python AI Agent"]="http://localhost:8001/health"
    ["React Dashboard"]="http://localhost:3000"
)

# Database connection test
test_database() {
    echo "🗄️  Testing database connection..."
    if docker-compose exec -T postgres pg_isready -U postgres > /dev/null 2>&1; then
        echo -e "✅ ${GREEN}PostgreSQL: Connected${NC}"
        return 0
    else
        echo -e "❌ ${RED}PostgreSQL: Connection failed${NC}"
        return 1
    fi
}

# Redis connection test
test_redis() {
    echo "🔴 Testing Redis connection..."
    if docker-compose exec -T redis redis-cli ping > /dev/null 2>&1; then
        echo -e "✅ ${GREEN}Redis: Connected${NC}"
        return 0
    else
        echo -e "❌ ${RED}Redis: Connection failed${NC}"
        return 1
    fi
}

# Elasticsearch connection test
test_elasticsearch() {
    echo "🔍 Testing Elasticsearch connection..."
    if curl -s http://localhost:9200/_cluster/health > /dev/null 2>&1; then
        echo -e "✅ ${GREEN}Elasticsearch: Connected${NC}"
        return 0
    else
        echo -e "❌ ${RED}Elasticsearch: Connection failed${NC}"
        return 1
    fi
}

# HTTP service test
test_service() {
    local service_name="$1"
    local url="$2"
    
    echo "🌐 Testing $service_name..."
    
    if curl -s -f "$url" > /dev/null 2>&1; then
        echo -e "✅ ${GREEN}$service_name: Healthy${NC}"
        return 0
    else
        echo -e "❌ ${RED}$service_name: Unhealthy${NC}"
        return 1
    fi
}

# Docker services test
test_docker_services() {
    echo "🐳 Testing Docker services..."
    
    if command -v docker-compose > /dev/null 2>&1; then
        if docker-compose ps | grep -q "Up"; then
            echo -e "✅ ${GREEN}Docker Compose: Services running${NC}"
            return 0
        else
            echo -e "❌ ${RED}Docker Compose: No services running${NC}"
            return 1
        fi
    else
        echo -e "⚠️  ${YELLOW}Docker Compose: Not installed${NC}"
        return 1
    fi
}

# Main health check function
main() {
    local failed_checks=0
    
    echo "Starting health check at $(date)"
    echo ""
    
    # Test Docker services first
    if ! test_docker_services; then
        echo -e "❌ ${RED}Docker services are not running. Please start them first:${NC}"
        echo "   cd local-dev-stack && docker-compose up -d"
        exit 1
    fi
    
    echo ""
    
    # Test infrastructure services
    test_database || ((failed_checks++))
    test_redis || ((failed_checks++))
    test_elasticsearch || ((failed_checks++))
    
    echo ""
    
    # Test application services
    for service in "${!SERVICES[@]}"; do
        test_service "$service" "${SERVICES[$service]}" || ((failed_checks++))
    done
    
    echo ""
    echo "====================================="
    
    if [ $failed_checks -eq 0 ]; then
        echo -e "🎉 ${GREEN}All services are healthy!${NC}"
        echo ""
        echo "📊 Service Status Summary:"
        echo "✅ PHP CRM Gateway: http://localhost:8000"
        echo "✅ C# Analytics API: http://localhost:5000"
        echo "✅ Python AI Agent: http://localhost:8001"
        echo "✅ React Dashboard: http://localhost:3000"
        echo "✅ PostgreSQL: localhost:5432"
        echo "✅ Redis: localhost:6379"
        echo "✅ Elasticsearch: localhost:9200"
        exit 0
    else
        echo -e "⚠️  ${YELLOW}$failed_checks service(s) failed health check${NC}"
        echo ""
        echo "🔧 Troubleshooting steps:"
        echo "1. Check service logs: docker-compose logs [service-name]"
        echo "2. Restart services: docker-compose restart"
        echo "3. Check documentation: ./docs/troubleshooting.md"
        exit 1
    fi
}

# Check if we're in the right directory
if [ ! -f "docker-compose.yml" ] && [ ! -f "local-dev-stack/docker-compose.yml" ]; then
    echo -e "❌ ${RED}Error: docker-compose.yml not found${NC}"
    echo "Please run this script from the project root or local-dev-stack directory"
    exit 1
fi

# Change to local-dev-stack directory if needed
if [ -d "local-dev-stack" ]; then
    cd local-dev-stack
fi

# Run main function
main
