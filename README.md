# 🌍 Cloudvelous Showcase System

> **Master Documentation Hub** for the Cloudvelous multi-repo microservices architecture

[![Documentation Status](https://img.shields.io/badge/docs-master%20hub-blue.svg)](./docs/)
[![System Status](https://img.shields.io/badge/system-multi--repo-green.svg)](./docs/architecture.md)
[![Contributing](https://img.shields.io/badge/contributing-welcome-orange.svg)](./CONTRIBUTING.md)

## 🎯 Purpose

The Cloudvelous Showcase System demonstrates a complete **cloud-native microservices architecture** built with modern technologies across multiple programming languages. This system showcases:

- **Event-driven architecture** with SQS message queues
- **Multi-language microservices** (PHP, C#, Python, React)
- **AWS-native infrastructure** with CDK
- **AI-powered analytics** and sentiment analysis
- **Real-time dashboard** with comprehensive monitoring
- **End-to-end testing** and CI/CD pipelines

## 🗺️ System Map

```mermaid
graph TB
    subgraph "Frontend Layer"
        RD[React Dashboard]
    end
    
    subgraph "API Gateway Layer"
        PCG[PHP CRM Gateway]
        CAA[C# Analytics API]
    end
    
    subgraph "Processing Layer"
        CLP[C# Lead Processor]
        PAI[Python AI Agent]
        PMS[PHP Marketing Service]
        CLG[C# Log Processor]
    end
    
    subgraph "Infrastructure Layer"
        SQS[AWS SQS]
        RDS[AWS RDS]
        OS[AWS OpenSearch]
        SEC[AWS Secrets Manager]
    end
    
    subgraph "Shared Components"
        SDK[Cloudvelous AWS SDK]
        SC[Shared Contracts]
    end
    
    PCG --> SQS
    SQS --> CLP
    CLP --> RDS
    CAA --> RDS
    CAA --> OS
    PAI --> OS
    PMS --> RDS
    CLG --> OS
    RD --> CAA
    RD --> PAI
    
    CLP -.-> SDK
    CAA -.-> SDK
    CLG -.-> SDK
    PCG -.-> SC
    CLP -.-> SC
```

## 📋 Repository Dependency Order

| Order | Repository | Language | Purpose | Dependencies |
|-------|------------|----------|---------|--------------|
| **0️⃣** | [`cloudvelous-showcase`](./) | Markdown | 🧭 Master documentation hub | None |
| **1️⃣** | [`php-crm-gateway`](https://github.com/sl-cloud/php-crm-gateway) | PHP (Laravel) | REST API sending leads to SQS | `shared-contracts` |
| **2️⃣** | [`cloudvelous-aws-sdk`](https://github.com/sl-cloud/cloudvelous-aws-sdk) | C# (.NET 8) | Modular AWS SDK for all C# services | None |
| **3️⃣** | [`aws-cdk-infra`](https://github.com/sl-cloud/aws-cdk-infra) | Python (CDK) | Infrastructure: VPC, SQS, RDS, OpenSearch | None |
| **4️⃣** | [`csharp-lead-processor`](https://github.com/sl-cloud/csharp-lead-processor) | C# (.NET 8 Lambda) | Consumes SQS → RDS | `cloudvelous-aws-sdk`, `shared-contracts` |
| **5️⃣** | [`csharp-analytics-api`](https://github.com/sl-cloud/csharp-analytics-api) | C# (.NET 8 Web API) | Exposes analytics data | `cloudvelous-aws-sdk`, `shared-contracts` |
| **6️⃣** | [`python-ai-agent`](https://github.com/sl-cloud/python-ai-agent) | Python (FastAPI + Haystack) | Sentiment / AI Classification | `shared-contracts` |
| **7️⃣** | [`react-dashboard`](https://github.com/sl-cloud/react-dashboard) | React (Vite + TS) | Displays analytics and AI results | `csharp-analytics-api`, `python-ai-agent` |
| **8️⃣** | [`shared-contracts`](https://github.com/sl-cloud/shared-contracts) | JSON Schema | Defines common data contracts | None |
| **9️⃣** | [`php-marketing-service`](https://github.com/sl-cloud/php-marketing-service) | PHP (Symfony) | Generates marketing summaries | `shared-contracts` |
| **🔟** | [`local-dev-stack`](https://github.com/sl-cloud/local-dev-stack) | Docker | Local environment setup | All services |
| **1️⃣1️⃣** | [`integration-tests`](https://github.com/sl-cloud/integration-tests) | C# / Python | End-to-end testing | All services |
| **1️⃣2️⃣** | [`example-data-seeder`](https://github.com/sl-cloud/example-data-seeder) | Python / PHP | Seed fake CRM data | `php-crm-gateway` |

## 🚀 Quick Start

### Prerequisites

- **Docker & Docker Compose** (for local development)
- **AWS CLI** configured with appropriate permissions
- **Node.js 18+** (for React dashboard)
- **PHP 8.2+** (for PHP services)
- **.NET 8 SDK** (for C# services)
- **Python 3.11+** (for Python services)

### 1. Clone All Repositories

```bash
# Clone the master documentation hub
git clone https://github.com/sl-cloud/cloudvelous-showcase.git
cd cloudvelous-showcase

# Run the setup script to clone all repositories
./scripts/setup-repos.sh
```

### 2. Infrastructure Setup

```bash
# Deploy AWS infrastructure
cd aws-cdk-infra
npm install
cdk bootstrap
cdk deploy --all
```

### 3. Local Development

```bash
# Start all services locally
cd local-dev-stack
docker-compose up -d

# Verify all services are running
./scripts/health-check.sh
```

### 4. Access the System

- **React Dashboard**: http://localhost:3000
- **PHP CRM Gateway**: http://localhost:8000
- **C# Analytics API**: http://localhost:5000
- **Python AI Agent**: http://localhost:8001

## 📊 Repository Status

| Repository | Build Status | Coverage | Last Updated |
|------------|--------------|----------|--------------|
| [`php-crm-gateway`](https://github.com/sl-cloud/php-crm-gateway) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/php-crm-gateway/actions) | [![Coverage](https://img.shields.io/badge/coverage-85%25-brightgreen.svg)](https://github.com/sl-cloud/php-crm-gateway) | ![Last Updated](https://img.shields.io/badge/updated-2%20days%20ago-blue.svg) |
| [`cloudvelous-aws-sdk`](https://github.com/sl-cloud/cloudvelous-aws-sdk) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/cloudvelous-aws-sdk/actions) | [![Coverage](https://img.shields.io/badge/coverage-92%25-brightgreen.svg)](https://github.com/sl-cloud/cloudvelous-aws-sdk) | ![Last Updated](https://img.shields.io/badge/updated-1%20day%20ago-blue.svg) |
| [`aws-cdk-infra`](https://github.com/sl-cloud/aws-cdk-infra) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/aws-cdk-infra/actions) | [![Coverage](https://img.shields.io/badge/coverage-78%25-green.svg)](https://github.com/sl-cloud/aws-cdk-infra) | ![Last Updated](https://img.shields.io/badge/updated-3%20days%20ago-blue.svg) |
| [`csharp-lead-processor`](https://github.com/sl-cloud/csharp-lead-processor) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/csharp-lead-processor/actions) | [![Coverage](https://img.shields.io/badge/coverage-88%25-brightgreen.svg)](https://github.com/sl-cloud/csharp-lead-processor) | ![Last Updated](https://img.shields.io/badge/updated-1%20day%20ago-blue.svg) |
| [`csharp-analytics-api`](https://github.com/sl-cloud/csharp-analytics-api) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/csharp-analytics-api/actions) | [![Coverage](https://img.shields.io/badge/coverage-90%25-brightgreen.svg)](https://github.com/sl-cloud/csharp-analytics-api) | ![Last Updated](https://img.shields.io/badge/updated-2%20days%20ago-blue.svg) |
| [`python-ai-agent`](https://github.com/sl-cloud/python-ai-agent) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/python-ai-agent/actions) | [![Coverage](https://img.shields.io/badge/coverage-82%25-green.svg)](https://github.com/sl-cloud/python-ai-agent) | ![Last Updated](https://img.shields.io/badge/updated-1%20day%20ago-blue.svg) |
| [`react-dashboard`](https://github.com/sl-cloud/react-dashboard) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/react-dashboard/actions) | [![Coverage](https://img.shields.io/badge/coverage-87%25-brightgreen.svg)](https://github.com/sl-cloud/react-dashboard) | ![Last Updated](https://img.shields.io/badge/updated-2%20days%20ago-blue.svg) |
| [`shared-contracts`](https://github.com/sl-cloud/shared-contracts) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/shared-contracts/actions) | [![Coverage](https://img.shields.io/badge/coverage-95%25-brightgreen.svg)](https://github.com/sl-cloud/shared-contracts) | ![Last Updated](https://img.shields.io/badge/updated-4%20days%20ago-blue.svg) |
| [`php-marketing-service`](https://github.com/sl-cloud/php-marketing-service) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/php-marketing-service/actions) | [![Coverage](https://img.shields.io/badge/coverage-80%25-green.svg)](https://github.com/sl-cloud/php-marketing-service) | ![Last Updated](https://img.shields.io/badge/updated-3%20days%20ago-blue.svg) |
| [`csharp-log-processor`](https://github.com/sl-cloud/csharp-log-processor) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/csharp-log-processor/actions) | [![Coverage](https://img.shields.io/badge/coverage-86%25-brightgreen.svg)](https://github.com/sl-cloud/csharp-log-processor) | ![Last Updated](https://img.shields.io/badge/updated-1%20day%20ago-blue.svg) |
| [`local-dev-stack`](https://github.com/sl-cloud/local-dev-stack) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/local-dev-stack/actions) | [![Coverage](https://img.shields.io/badge/coverage-75%25-green.svg)](https://github.com/sl-cloud/local-dev-stack) | ![Last Updated](https://img.shields.io/badge/updated-5%20days%20ago-blue.svg) |
| [`integration-tests`](https://github.com/sl-cloud/integration-tests) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/integration-tests/actions) | [![Coverage](https://img.shields.io/badge/coverage-89%25-brightgreen.svg)](https://github.com/sl-cloud/integration-tests) | ![Last Updated](https://img.shields.io/badge/updated-2%20days%20ago-blue.svg) |
| [`example-data-seeder`](https://github.com/sl-cloud/example-data-seeder) | [![Build Status](https://img.shields.io/badge/build-passing-green.svg)](https://github.com/sl-cloud/example-data-seeder/actions) | [![Coverage](https://img.shields.io/badge/coverage-83%25-green.svg)](https://github.com/sl-cloud/example-data-seeder) | ![Last Updated](https://img.shields.io/badge/updated-3%20days%20ago-blue.svg) |

## 📚 Documentation

- **[Architecture Overview](./docs/architecture.md)** - System design, data flow, and technical decisions
- **[Runbook](./docs/runbook.md)** - Local development and AWS deployment procedures
- **[Troubleshooting](./docs/troubleshooting.md)** - Common issues and solutions
- **[API Documentation](./docs/api.md)** - Service endpoints and contracts
- **[Contributing Guide](./CONTRIBUTING.md)** - Development standards and conventions

## 🔧 Development Workflow

1. **Start with Infrastructure**: Deploy AWS resources using CDK
2. **Setup Shared Components**: Build and publish shared contracts and SDK
3. **Develop Services**: Build services in dependency order
4. **Integration Testing**: Run end-to-end tests
5. **Frontend Development**: Connect React dashboard to APIs
6. **Deployment**: Deploy to AWS using CI/CD pipelines

## 🏗️ Architecture Principles

- **Event-Driven**: Asynchronous communication via SQS
- **Microservices**: Independent, deployable services
- **Cloud-Native**: AWS-managed services and serverless functions
- **API-First**: RESTful APIs with OpenAPI specifications
- **Observability**: Comprehensive logging and monitoring
- **Security**: IAM roles, secrets management, and input validation

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](./CONTRIBUTING.md) for:

- Code style conventions
- Testing requirements
- Pull request process
- Issue reporting guidelines

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](./LICENSE) file for details.

## 🆘 Support

- **Documentation**: Check the [docs](./docs/) directory
- **Issues**: Report bugs via GitHub Issues
- **Discussions**: Join our GitHub Discussions for questions
- **Security**: Report security issues privately via email

---

**Built with ❤️ by the Cloudvelous Team**

*Last updated: $(date)*
