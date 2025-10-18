# 🔧 Cloudvelous Troubleshooting Guide

> **Common Issues and Solutions**

## 🚨 Quick Diagnostics

### Health Check Commands

```bash
# Check all services
./scripts/health-check.sh

# Check individual services
curl -f http://localhost:8000/health  # PHP CRM Gateway
curl -f http://localhost:5000/health  # C# Analytics API
curl -f http://localhost:8001/health  # Python AI Agent
curl -f http://localhost:3000         # React Dashboard

# Check infrastructure
docker-compose ps
docker-compose logs
```

### System Status Dashboard

| Service | Status | Port | Health Endpoint |
|---------|--------|------|-----------------|
| PHP CRM Gateway | ✅ Running | 8000 | `/health` |
| C# Analytics API | ✅ Running | 5000 | `/health` |
| Python AI Agent | ✅ Running | 8001 | `/health` |
| React Dashboard | ✅ Running | 3000 | `/` |
| PostgreSQL | ✅ Running | 5432 | Connection test |
| Redis | ✅ Running | 6379 | `PING` |
| Elasticsearch | ✅ Running | 9200 | `/_cluster/health` |

## 🐛 Common Issues & Solutions

### 1. Service Startup Issues

#### Problem: Services fail to start

**Symptoms:**
- Docker containers exit immediately
- Port conflicts
- Missing environment variables

**Diagnosis:**
```bash
# Check container logs
docker-compose logs service-name

# Check port usage
netstat -tulpn | grep :8000
lsof -i :8000

# Check environment variables
docker-compose config
```

**Solutions:**

**Port Conflicts:**
```bash
# Kill process using port
sudo kill -9 $(lsof -t -i:8000)

# Change port in docker-compose.yml
services:
  php-crm-gateway:
    ports:
      - "8001:8000"  # Change host port
```

**Missing Environment Variables:**
```bash
# Check .env file exists
ls -la .env

# Copy from template
cp .env.example .env

# Verify variables are set
grep -v "^#" .env | grep -v "^$"
```

**Docker Issues:**
```bash
# Restart Docker daemon
sudo systemctl restart docker

# Clean up containers
docker-compose down
docker system prune -f
docker-compose up -d
```

### 2. Database Connection Issues

#### Problem: Cannot connect to database

**Symptoms:**
- Connection timeout errors
- Authentication failures
- Database not found errors

**Diagnosis:**
```bash
# Test database connection
psql -h localhost -U postgres -d cloudvelous_dev

# Check database status
docker-compose exec postgres psql -U postgres -c "\l"

# Check network connectivity
docker-compose exec php-crm-gateway ping postgres
```

**Solutions:**

**Connection Timeout:**
```bash
# Check if PostgreSQL is running
docker-compose ps postgres

# Restart PostgreSQL
docker-compose restart postgres

# Wait for startup
sleep 10
docker-compose logs postgres
```

**Authentication Failure:**
```bash
# Reset PostgreSQL password
docker-compose exec postgres psql -U postgres -c "ALTER USER postgres PASSWORD 'new_password';"

# Update .env file
echo "DB_PASSWORD=new_password" >> .env
docker-compose restart php-crm-gateway
```

**Database Not Found:**
```bash
# Create database
docker-compose exec postgres createdb -U postgres cloudvelous_dev

# Run migrations
cd php-crm-gateway
php artisan migrate
```

### 3. API Endpoint Issues

#### Problem: API endpoints returning errors

**Symptoms:**
- 404 Not Found
- 500 Internal Server Error
- CORS errors
- Authentication failures

**Diagnosis:**
```bash
# Test API endpoints
curl -v http://localhost:8000/api/leads
curl -v http://localhost:5000/api/analytics/leads

# Check API logs
docker-compose logs php-crm-gateway
docker-compose logs csharp-analytics-api

# Test with different methods
curl -X POST http://localhost:8000/api/leads \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","email":"test@example.com"}'
```

**Solutions:**

**404 Not Found:**
```bash
# Check routes
cd php-crm-gateway
php artisan route:list

# Clear route cache
php artisan route:clear
php artisan config:clear
```

**500 Internal Server Error:**
```bash
# Check application logs
tail -f storage/logs/laravel.log

# Check PHP errors
docker-compose exec php-crm-gateway php -l app/Http/Controllers/LeadController.php

# Restart service
docker-compose restart php-crm-gateway
```

**CORS Errors:**
```bash
# Add CORS headers
# In Laravel: config/cors.php
'allowed_origins' => ['http://localhost:3000'],

# In .NET: Program.cs
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowReactApp", policy =>
        policy.WithOrigins("http://localhost:3000"));
});
```

### 4. Queue Processing Issues

#### Problem: Messages not being processed

**Symptoms:**
- Messages stuck in queue
- Lambda functions not triggering
- Dead letter queue filling up

**Diagnosis:**
```bash
# Check SQS queue status (AWS)
aws sqs get-queue-attributes \
  --queue-url https://sqs.us-east-1.amazonaws.com/account/queue-name \
  --attribute-names All

# Check Lambda function logs
aws logs describe-log-groups --log-group-name-prefix "/aws/lambda/"

# Check local queue (if using RabbitMQ)
docker-compose exec rabbitmq rabbitmqctl list_queues
```

**Solutions:**

**Messages Stuck in Queue:**
```bash
# Purge queue
aws sqs purge-queue --queue-url https://sqs.us-east-1.amazonaws.com/account/queue-name

# Check Lambda function status
aws lambda get-function --function-name LeadProcessorFunction

# Restart Lambda function
aws lambda update-function-code \
  --function-name LeadProcessorFunction \
  --zip-file fileb://function.zip
```

**Lambda Not Triggering:**
```bash
# Check SQS trigger configuration
aws lambda list-event-source-mappings

# Test Lambda function
aws lambda invoke \
  --function-name LeadProcessorFunction \
  --payload '{"test":"message"}' \
  response.json
```

### 5. Frontend Issues

#### Problem: React dashboard not loading

**Symptoms:**
- Blank page
- JavaScript errors
- API connection failures
- Build failures

**Diagnosis:**
```bash
# Check build process
cd react-dashboard
npm run build

# Check development server
npm run dev

# Check browser console
# Open Developer Tools (F12)
```

**Solutions:**

**Build Failures:**
```bash
# Clear node modules
rm -rf node_modules package-lock.json
npm install

# Check Node.js version
node --version  # Should be 18+

# Update dependencies
npm update
```

**API Connection Failures:**
```bash
# Check API endpoints
curl http://localhost:5000/api/analytics/leads

# Update API base URL
# In src/config/api.ts
export const API_BASE_URL = 'http://localhost:5000';
```

**JavaScript Errors:**
```bash
# Check TypeScript compilation
npm run type-check

# Fix linting issues
npm run lint:fix

# Clear browser cache
# Hard refresh: Ctrl+Shift+R
```

### 6. AWS Deployment Issues

#### Problem: AWS services not working

**Symptoms:**
- CDK deployment failures
- Lambda function errors
- RDS connection issues
- SQS queue problems

**Diagnosis:**
```bash
# Check AWS credentials
aws sts get-caller-identity

# Check CDK status
cd aws-cdk-infra
cdk list
cdk diff

# Check CloudFormation stacks
aws cloudformation describe-stacks --stack-name CloudvelousInfra
```

**Solutions:**

**CDK Deployment Failures:**
```bash
# Bootstrap CDK
cdk bootstrap

# Deploy with verbose output
cdk deploy --all --verbose

# Check IAM permissions
aws iam get-user
aws iam list-attached-user-policies --user-name your-username
```

**Lambda Function Errors:**
```bash
# Check function logs
aws logs describe-log-groups --log-group-name-prefix "/aws/lambda/"

# Update function code
dotnet lambda deploy-function LeadProcessorFunction

# Test function
aws lambda invoke --function-name LeadProcessorFunction response.json
```

**RDS Connection Issues:**
```bash
# Check RDS instance status
aws rds describe-db-instances --db-instance-identifier cloudvelous-db

# Check security groups
aws ec2 describe-security-groups --group-ids sg-xxxxxxxxx

# Test connection
psql -h your-rds-endpoint.amazonaws.com -U postgres -d cloudvelous
```

## 🔍 Debugging Tools

### 1. Log Analysis

```bash
# Real-time log monitoring
docker-compose logs -f --tail=100

# Search logs for errors
docker-compose logs | grep -i error
docker-compose logs | grep -i exception

# Export logs
docker-compose logs > logs.txt
```

### 2. Performance Monitoring

```bash
# Check resource usage
docker stats

# Check database performance
docker-compose exec postgres psql -U postgres -c "
SELECT query, mean_time, calls 
FROM pg_stat_statements 
ORDER BY mean_time DESC 
LIMIT 10;"

# Check API response times
curl -w "@curl-format.txt" -o /dev/null -s http://localhost:8000/api/leads
```

### 3. Network Diagnostics

```bash
# Test network connectivity
docker-compose exec php-crm-gateway ping postgres
docker-compose exec php-crm-gateway nslookup postgres

# Check port connectivity
telnet localhost 5432
telnet localhost 8000

# Monitor network traffic
docker-compose exec php-crm-gateway netstat -tulpn
```

## 🆘 Emergency Recovery

### 1. Complete System Reset

```bash
# Stop all services
docker-compose down

# Remove all containers and volumes
docker-compose down -v
docker system prune -f

# Restart from scratch
docker-compose up -d
```

### 2. Database Recovery

```bash
# Backup current database
docker-compose exec postgres pg_dump -U postgres cloudvelous_dev > backup.sql

# Restore from backup
docker-compose exec postgres psql -U postgres cloudvelous_dev < backup.sql

# Reset to clean state
docker-compose exec postgres psql -U postgres -c "DROP DATABASE cloudvelous_dev;"
docker-compose exec postgres psql -U postgres -c "CREATE DATABASE cloudvelous_dev;"
```

### 3. Service Rollback

```bash
# Rollback to previous version
git checkout previous-stable-tag

# Restart services
docker-compose restart

# Verify functionality
./scripts/health-check.sh
```

## 📞 Support Contacts

### Internal Team
- **DevOps Team**: devops@cloudvelous.com
- **Backend Team**: backend@cloudvelous.com
- **Frontend Team**: frontend@cloudvelous.com

### External Support
- **AWS Support**: AWS Support Center
- **Docker Support**: Docker Community Forums
- **GitHub Support**: GitHub Support

### Escalation Procedures
1. **Level 1**: Check this troubleshooting guide
2. **Level 2**: Contact internal team
3. **Level 3**: Escalate to external support
4. **Level 4**: Emergency on-call rotation

---

*This troubleshooting guide is maintained by the Cloudvelous team and updated with each issue resolution.*
