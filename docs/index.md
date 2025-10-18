# 🏠 Cloudvelous Showcase

Welcome to the **Cloudvelous Showcase System** - a comprehensive demonstration of modern cloud-native microservices architecture.

## 🎯 What is Cloudvelous?

Cloudvelous is a complete **multi-repo microservices system** that showcases:

- **Event-driven architecture** with AWS SQS message queues
- **Multi-language microservices** (PHP, C#, Python, React)
- **AI-powered analytics** and sentiment analysis
- **Real-time dashboard** with comprehensive monitoring
- **End-to-end testing** and CI/CD pipelines
- **Infrastructure as Code** with AWS CDK

## 🚀 Quick Start

Get up and running in minutes:

```bash
# Clone the master repository
git clone https://github.com/sl-cloud/cloudvelous-showcase.git
cd cloudvelous-showcase

# Setup all repositories
./scripts/setup-repos.sh

# Start local development
cd local-dev-stack
docker-compose up -d

# Access the system
open http://localhost:3000  # React Dashboard
```

## 📚 Documentation

Explore our comprehensive documentation:

- **[Architecture Overview](architecture.md)** - System design and technical decisions
- **[API Documentation](api.md)** - Service endpoints and data contracts
- **[Runbook](runbook.md)** - Local development and AWS deployment
- **[Troubleshooting](troubleshooting.md)** - Common issues and solutions
- **[Contributing Guide](../CONTRIBUTING.md)** - Development standards and conventions

## 🏗️ System Overview

```mermaid
graph TB
    subgraph "Frontend"
        RD[React Dashboard]
    end
    
    subgraph "APIs"
        PCG[PHP CRM Gateway]
        CAA[C# Analytics API]
    end
    
    subgraph "Processing"
        CLP[C# Lead Processor]
        PAI[Python AI Agent]
    end
    
    subgraph "Infrastructure"
        SQS[AWS SQS]
        RDS[AWS RDS]
        OS[AWS OpenSearch]
    end
    
    RD --> CAA
    PCG --> SQS
    SQS --> CLP
    CLP --> RDS
    CAA --> RDS
    PAI --> OS
```

## 🔧 Technology Stack

| Layer | Technology | Purpose |
|-------|------------|---------|
| **Frontend** | React 18 + TypeScript | User interface |
| **APIs** | PHP Laravel, C# .NET 8 | REST APIs |
| **Processing** | AWS Lambda, Python FastAPI | Background processing |
| **AI/ML** | Python + Haystack | Sentiment analysis |
| **Infrastructure** | AWS CDK (Python) | Infrastructure as Code |
| **Data** | PostgreSQL, OpenSearch | Data storage and search |

## 📊 Repository Status

All repositories are actively maintained with comprehensive CI/CD pipelines:

| Repository | Status | Coverage | Last Updated |
|------------|--------|----------|--------------|
| php-crm-gateway | ✅ Active | 85% | 2 days ago |
| cloudvelous-aws-sdk | ✅ Active | 92% | 1 day ago |
| csharp-analytics-api | ✅ Active | 90% | 2 days ago |
| python-ai-agent | ✅ Active | 82% | 1 day ago |
| react-dashboard | ✅ Active | 87% | 2 days ago |

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](../CONTRIBUTING.md) for:

- Development setup instructions
- Code style conventions
- Testing requirements
- Pull request process

## 📞 Support

- **Documentation**: Browse the `/docs` directory
- **Issues**: Report bugs via GitHub Issues
- **Discussions**: Join our GitHub Discussions
- **Security**: Report security issues privately

---

**Built with ❤️ by the Cloudvelous Team**
