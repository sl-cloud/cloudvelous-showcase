#!/bin/bash

# Cloudvelous Showcase - Repository Setup Script
# This script clones all required repositories for the Cloudvelous system

set -e

echo "🌍 Cloudvelous Showcase - Repository Setup"
echo "=========================================="

# Base directory
BASE_DIR=$(pwd)
REPOS_DIR="$BASE_DIR/repos"

# Create repos directory if it doesn't exist
mkdir -p "$REPOS_DIR"
cd "$REPOS_DIR"

# Repository URLs
declare -A REPOS=(
    ["php-crm-gateway"]="https://github.com/sl-cloud/php-crm-gateway.git"
    ["cloudvelous-aws-sdk"]="https://github.com/sl-cloud/cloudvelous-aws-sdk.git"
    ["aws-cdk-infra"]="https://github.com/sl-cloud/aws-cdk-infra.git"
    ["csharp-lead-processor"]="https://github.com/sl-cloud/csharp-lead-processor.git"
    ["csharp-analytics-api"]="https://github.com/sl-cloud/csharp-analytics-api.git"
    ["python-ai-agent"]="https://github.com/sl-cloud/python-ai-agent.git"
    ["react-dashboard"]="https://github.com/sl-cloud/react-dashboard.git"
    ["shared-contracts"]="https://github.com/sl-cloud/shared-contracts.git"
    ["php-marketing-service"]="https://github.com/sl-cloud/php-marketing-service.git"
    ["csharp-log-processor"]="https://github.com/sl-cloud/csharp-log-processor.git"
    ["local-dev-stack"]="https://github.com/sl-cloud/local-dev-stack.git"
    ["integration-tests"]="https://github.com/sl-cloud/integration-tests.git"
    ["example-data-seeder"]="https://github.com/sl-cloud/example-data-seeder.git"
)

# Clone repositories in dependency order
echo "📥 Cloning repositories..."

for repo in "shared-contracts" "cloudvelous-aws-sdk" "aws-cdk-infra" "php-crm-gateway" "csharp-lead-processor" "csharp-analytics-api" "python-ai-agent" "react-dashboard" "php-marketing-service" "csharp-log-processor" "local-dev-stack" "integration-tests" "example-data-seeder"; do
    if [ -d "$repo" ]; then
        echo "✅ $repo already exists, skipping..."
    else
        echo "📥 Cloning $repo..."
        git clone "${REPOS[$repo]}" "$repo"
        echo "✅ $repo cloned successfully"
    fi
done

echo ""
echo "🎉 All repositories cloned successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Configure environment variables:"
echo "   cp .env.example .env"
echo "   nano .env"
echo ""
echo "2. Start local development:"
echo "   cd repos/local-dev-stack"
echo "   docker-compose up -d"
echo ""
echo "3. Run health check:"
echo "   ./scripts/health-check.sh"
echo ""
echo "📚 For more information, see the documentation in the /docs directory"
