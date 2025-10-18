# 📋 Cloudvelous Runbook

> **Local Development and AWS Deployment Procedures**

## 🏠 Local Development Setup

### Prerequisites

Ensure you have the following installed:

```bash
# Check versions
docker --version          # Docker 20.10+
docker-compose --version  # Docker Compose 2.0+
node --version           # Node.js 18+
php --version            # PHP 8.2+
dotnet --version         # .NET 8 SDK
python --version         # Python 3.11+
aws --version            # AWS CLI 2.0+
```

### 1. Repository Setup

```bash
# Clone the master repository
git clone https://github.com/sl-cloud/cloudvelous-showcase.git
cd cloudvelous-showcase

# Clone all sub-repositories
./scripts/setup-repos.sh

# Verify all repositories are cloned
ls -la
```

### 2. Environment Configuration

```bash
# Copy environment templates
cp .env.example .env
cp local-dev-stack/.env.example local-dev-stack/.env

# Configure local environment variables
nano .env
```

**Required Environment Variables:**

```bash
# AWS Configuration
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=your_access_key
AWS_SECRET_ACCESS_KEY=your_secret_key

# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_NAME=cloudvelous_dev
DB_USER=postgres
DB_PASSWORD=dev_password

# Service URLs
CRM_GATEWAY_URL=http://localhost:8000
ANALYTICS_API_URL=http://localhost:5000
AI_AGENT_URL=http://localhost:8001
DASHBOARD_URL=http://localhost:3000
```

### 3. Local Infrastructure Setup

```bash
# Start local infrastructure
cd local-dev-stack
docker-compose up -d

# Verify services are running
docker-compose ps

# Check logs
docker-compose logs -f
```

**Expected Services:**
- PostgreSQL (port 5432)
- Redis (port 6379)
- Elasticsearch (port 9200)
- RabbitMQ (port 5672)

### 4. Service Development Setup

#### PHP CRM Gateway

```bash
cd php-crm-gateway

# Install dependencies
composer install

# Setup database
php artisan migrate
php artisan db:seed

# Start development server
php artisan serve --port=8000
```

#### C# Analytics API

```bash
cd csharp-analytics-api

# Restore packages
dotnet restore

# Run database migrations
dotnet ef database update

# Start development server
dotnet run --urls="http://localhost:5000"
```

#### Python AI Agent

```bash
cd python-ai-agent

# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Start development server
uvicorn main:app --host 0.0.0.0 --port 8001 --reload
```

#### React Dashboard

```bash
cd react-dashboard

# Install dependencies
npm install

# Start development server
npm run dev
```

### 5. Health Check

```bash
# Run health check script
./scripts/health-check.sh

# Expected output:
# ✅ PHP CRM Gateway: http://localhost:8000/health
# ✅ C# Analytics API: http://localhost:5000/health
# ✅ Python AI Agent: http://localhost:8001/health
# ✅ React Dashboard: http://localhost:3000
```

## ☁️ AWS Deployment

### 1. AWS Prerequisites

```bash
# Configure AWS CLI
aws configure

# Verify AWS credentials
aws sts get-caller-identity

# Set default region
export AWS_DEFAULT_REGION=us-east-1
```

### 2. Infrastructure Deployment

```bash
# Deploy infrastructure
cd aws-cdk-infra

# Install dependencies
npm install

# Bootstrap CDK (first time only)
cdk bootstrap

# Deploy all stacks
cdk deploy --all

# Verify deployment
aws cloudformation list-stacks --stack-status-filter CREATE_COMPLETE
```

**Deployed Resources:**
- VPC with public/private subnets
- RDS PostgreSQL instance
- SQS queues and dead letter queues
- OpenSearch cluster
- Lambda functions
- IAM roles and policies
- Secrets Manager secrets

### 3. Service Deployment

#### Deploy C# Services

```bash
# Deploy Lead Processor Lambda
cd csharp-lead-processor
dotnet lambda deploy-function LeadProcessorFunction

# Deploy Analytics API
cd csharp-analytics-api
dotnet publish -c Release
# Deploy to AWS App Runner or ECS
```

#### Deploy PHP Services

```bash
# Deploy CRM Gateway
cd php-crm-gateway
# Deploy to AWS App Runner or ECS
```

#### Deploy Python Services

```bash
# Deploy AI Agent
cd python-ai-agent
# Deploy to AWS App Runner or ECS
```

#### Deploy React Dashboard

```bash
# Build and deploy dashboard
cd react-dashboard
npm run build
# Deploy to AWS S3 + CloudFront
```

### 4. Configuration Management

```bash
# Update secrets in AWS Secrets Manager
aws secretsmanager update-secret \
  --secret-id "cloudvelous/database" \
  --secret-string '{"host":"rds-endpoint","password":"new-password"}'

# Update environment variables
aws lambda update-function-configuration \
  --function-name LeadProcessorFunction \
  --environment Variables='{DB_HOST=rds-endpoint,DB_PASSWORD=secret}'
```

## 🔄 CI/CD Pipeline Setup

### 1. GitHub Actions Configuration

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy to AWS

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run tests
        run: ./scripts/run-tests.sh

  deploy:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v3
      - name: Deploy to AWS
        run: ./scripts/deploy-aws.sh
        env:
          AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
```

### 2. Deployment Scripts

Create `scripts/deploy-aws.sh`:

```bash
#!/bin/bash
set -e

echo "🚀 Starting AWS deployment..."

# Deploy infrastructure
cd aws-cdk-infra
cdk deploy --all --require-approval never

# Deploy services
cd ../csharp-lead-processor
dotnet lambda deploy-function LeadProcessorFunction

cd ../csharp-analytics-api
dotnet publish -c Release
# Deploy to AWS App Runner

echo "✅ Deployment completed successfully!"
```

## 🔍 Monitoring & Observability

### 1. CloudWatch Setup

```bash
# Create custom metrics
aws cloudwatch put-metric-data \
  --namespace "Cloudvelous/Application" \
  --metric-data MetricName=LeadProcessed,Value=1,Unit=Count

# Set up alarms
aws cloudwatch put-metric-alarm \
  --alarm-name "HighErrorRate" \
  --alarm-description "High error rate detected" \
  --metric-name ErrorRate \
  --namespace "Cloudvelous/Application" \
  --statistic Average \
  --period 300 \
  --threshold 5.0 \
  --comparison-operator GreaterThanThreshold
```

### 2. Log Aggregation

```bash
# Configure log groups
aws logs create-log-group --log-group-name "/aws/lambda/LeadProcessorFunction"
aws logs create-log-group --log-group-name "/aws/apprunner/AnalyticsAPI"

# Set retention policy
aws logs put-retention-policy \
  --log-group-name "/aws/lambda/LeadProcessorFunction" \
  --retention-in-days 30
```

### 3. Health Monitoring

```bash
# Create health check endpoints
curl -f http://your-analytics-api.com/health || exit 1
curl -f http://your-crm-gateway.com/health || exit 1
curl -f http://your-ai-agent.com/health || exit 1
```

## 🧪 Testing Procedures

### 1. Unit Testing

```bash
# Run C# tests
cd csharp-analytics-api
dotnet test

# Run PHP tests
cd php-crm-gateway
php artisan test

# Run Python tests
cd python-ai-agent
pytest

# Run React tests
cd react-dashboard
npm test
```

### 2. Integration Testing

```bash
# Run integration tests
cd integration-tests
./run-integration-tests.sh

# Test API endpoints
curl -X POST http://localhost:8000/api/leads \
  -H "Content-Type: application/json" \
  -d '{"name":"Test Lead","email":"test@example.com"}'
```

### 3. End-to-End Testing

```bash
# Run E2E tests
cd integration-tests
npm run test:e2e

# Test complete flow
./scripts/test-complete-flow.sh
```

## 🔧 Maintenance Procedures

### 1. Database Maintenance

```bash
# Backup database
pg_dump -h localhost -U postgres cloudvelous_dev > backup.sql

# Restore database
psql -h localhost -U postgres cloudvelous_dev < backup.sql

# Run migrations
php artisan migrate
dotnet ef database update
```

### 2. Service Updates

```bash
# Update service dependencies
composer update
npm update
dotnet restore
pip install -r requirements.txt --upgrade

# Restart services
docker-compose restart
```

### 3. Security Updates

```bash
# Update system packages
sudo apt update && sudo apt upgrade

# Update Docker images
docker-compose pull
docker-compose up -d

# Scan for vulnerabilities
npm audit
composer audit
dotnet list package --vulnerable
```

## 🚨 Emergency Procedures

### 1. Service Outage Response

```bash
# Check service status
./scripts/health-check.sh

# Restart failed services
docker-compose restart service-name

# Check logs for errors
docker-compose logs service-name

# Rollback to previous version
git checkout previous-stable-tag
./scripts/deploy-aws.sh
```

### 2. Database Recovery

```bash
# Connect to database
psql -h localhost -U postgres cloudvelous_dev

# Check database status
SELECT * FROM pg_stat_activity;

# Restore from backup
psql -h localhost -U postgres cloudvelous_dev < latest-backup.sql
```

### 3. Queue Recovery

```bash
# Check SQS queue status
aws sqs get-queue-attributes \
  --queue-url https://sqs.us-east-1.amazonaws.com/account/queue-name \
  --attribute-names All

# Purge dead letter queue
aws sqs purge-queue \
  --queue-url https://sqs.us-east-1.amazonaws.com/account/dlq-name
```

---

*This runbook is maintained by the Cloudvelous team and updated with each deployment procedure change.*
