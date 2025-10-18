# 🏗️ Cloudvelous Architecture Overview

> **System Design, Data Flow, and Technical Decisions**

## 🎯 System Architecture

The Cloudvelous Showcase System implements a **cloud-native microservices architecture** with event-driven communication patterns. The system is designed for scalability, maintainability, and observability.

### High-Level Architecture

```mermaid
graph TB
    subgraph "Client Layer"
        WEB[Web Browser]
        MOBILE[Mobile App]
        API_CLIENT[API Clients]
    end
    
    subgraph "Frontend Layer"
        RD[React Dashboard<br/>Port: 3000]
    end
    
    subgraph "API Gateway Layer"
        PCG[PHP CRM Gateway<br/>Laravel API<br/>Port: 8000]
        CAA[C# Analytics API<br/>.NET 8 Web API<br/>Port: 5000]
    end
    
    subgraph "Processing Layer"
        CLP[C# Lead Processor<br/>AWS Lambda]
        PAI[Python AI Agent<br/>FastAPI + Haystack<br/>Port: 8001]
        PMS[PHP Marketing Service<br/>Symfony Worker]
        CLG[C# Log Processor<br/>Central Log Lambda]
    end
    
    subgraph "Data Layer"
        SQS[AWS SQS<br/>Message Queue]
        RDS[AWS RDS<br/>PostgreSQL]
        OS[AWS OpenSearch<br/>Search & Analytics]
        S3[AWS S3<br/>File Storage]
    end
    
    subgraph "Infrastructure Layer"
        VPC[AWS VPC<br/>Network Isolation]
        IAM[AWS IAM<br/>Security & Permissions]
        SEC[AWS Secrets Manager<br/>Credential Storage]
        CW[AWS CloudWatch<br/>Monitoring & Logging]
    end
    
    subgraph "Shared Components"
        SDK[Cloudvelous AWS SDK<br/>C# Library]
        SC[Shared Contracts<br/>JSON Schemas]
    end
    
    %% Client connections
    WEB --> RD
    MOBILE --> RD
    API_CLIENT --> PCG
    API_CLIENT --> CAA
    
    %% Frontend to API
    RD --> CAA
    RD --> PAI
    
    %% API to Processing
    PCG --> SQS
    SQS --> CLP
    CLP --> RDS
    
    %% Analytics flow
    CAA --> RDS
    CAA --> OS
    PAI --> OS
    PAI --> RDS
    
    %% Background processing
    PMS --> RDS
    CLG --> OS
    CLG --> CW
    
    %% Shared dependencies
    CLP -.-> SDK
    CAA -.-> SDK
    CLG -.-> SDK
    PCG -.-> SC
    CLP -.-> SC
    CAA -.-> SC
    PAI -.-> SC
    PMS -.-> SC
```

## 🔄 Data Flow Architecture

### Lead Processing Flow

```mermaid
sequenceDiagram
    participant Client
    participant PCG as PHP CRM Gateway
    participant SQS as AWS SQS
    participant CLP as C# Lead Processor
    participant RDS as AWS RDS
    participant CAA as C# Analytics API
    participant RD as React Dashboard
    
    Client->>PCG: POST /api/leads
    PCG->>PCG: Validate lead data
    PCG->>SQS: Send lead message
    PCG->>Client: 202 Accepted
    
    SQS->>CLP: Trigger Lambda
    CLP->>CLP: Process lead data
    CLP->>RDS: Store lead record
    CLP->>SQS: Delete message
    
    Client->>RD: View dashboard
    RD->>CAA: GET /api/analytics/leads
    CAA->>RDS: Query lead data
    CAA->>RD: Return analytics
    RD->>Client: Display dashboard
```

### AI Processing Flow

```mermaid
sequenceDiagram
    participant CLP as C# Lead Processor
    participant RDS as AWS RDS
    participant PAI as Python AI Agent
    participant OS as AWS OpenSearch
    participant CAA as C# Analytics API
    participant RD as React Dashboard
    
    CLP->>RDS: Store lead with text data
    CLP->>PAI: POST /api/analyze (async)
    
    PAI->>PAI: Sentiment analysis
    PAI->>PAI: Entity extraction
    PAI->>PAI: Classification
    PAI->>OS: Store AI results
    PAI->>RDS: Update lead with AI data
    
    RD->>CAA: GET /api/analytics/sentiment
    CAA->>OS: Query AI results
    CAA->>RD: Return sentiment data
    RD->>RD: Display AI insights
```

## 🏛️ Service Architecture Patterns

### 1. API Gateway Pattern
- **PHP CRM Gateway**: Entry point for lead creation
- **C# Analytics API**: Centralized analytics and reporting
- **Authentication**: JWT tokens with AWS Cognito integration

### 2. Event-Driven Architecture
- **SQS Queues**: Asynchronous message processing
- **Lambda Functions**: Serverless compute for processing
- **Dead Letter Queues**: Error handling and retry logic

### 3. CQRS (Command Query Responsibility Segregation)
- **Commands**: Lead creation, data updates
- **Queries**: Analytics, reporting, dashboard data
- **Event Sourcing**: Audit trail and data lineage

### 4. Microservices Communication
- **Synchronous**: REST APIs for real-time operations
- **Asynchronous**: SQS messages for background processing
- **Service Discovery**: AWS service discovery and load balancing

## 🔧 Technology Stack

### Backend Services

| Service | Language | Framework | Purpose | Database |
|---------|----------|-----------|---------|----------|
| PHP CRM Gateway | PHP 8.2+ | Laravel 10 | Lead ingestion | None (SQS) |
| C# Lead Processor | C# 12 | .NET 8 Lambda | Lead processing | AWS RDS |
| C# Analytics API | C# 12 | .NET 8 Web API | Analytics & reporting | AWS RDS |
| Python AI Agent | Python 3.11+ | FastAPI + Haystack | AI processing | AWS OpenSearch |
| PHP Marketing Service | PHP 8.2+ | Symfony 6 | Background tasks | AWS RDS |

### Frontend & Infrastructure

| Component | Technology | Purpose |
|-----------|------------|---------|
| React Dashboard | React 18 + TypeScript | User interface |
| Infrastructure | AWS CDK (Python) | Infrastructure as Code |
| Local Development | Docker Compose | Development environment |
| Testing | Jest, PHPUnit, xUnit | Unit & integration tests |

### AWS Services

| Service | Purpose | Configuration |
|---------|---------|---------------|
| **VPC** | Network isolation | Private subnets, NAT Gateway |
| **RDS** | Relational database | PostgreSQL 15, Multi-AZ |
| **SQS** | Message queuing | Standard queues, DLQ |
| **Lambda** | Serverless compute | .NET 8 runtime |
| **OpenSearch** | Search & analytics | Managed cluster |
| **Secrets Manager** | Credential storage | Automatic rotation |
| **CloudWatch** | Monitoring & logging | Custom metrics, alarms |

## 🔒 Security Architecture

### Authentication & Authorization
- **JWT Tokens**: Stateless authentication
- **AWS IAM**: Service-to-service authorization
- **API Keys**: External client authentication
- **RBAC**: Role-based access control

### Data Protection
- **Encryption at Rest**: RDS, S3, OpenSearch
- **Encryption in Transit**: TLS 1.3 for all communications
- **Secrets Management**: AWS Secrets Manager
- **Input Validation**: Schema validation, sanitization

### Network Security
- **VPC Isolation**: Private subnets for services
- **Security Groups**: Restrictive firewall rules
- **WAF**: Web Application Firewall for APIs
- **DDoS Protection**: AWS Shield

## 📊 Observability & Monitoring

### Logging Strategy
- **Structured Logging**: JSON format across all services
- **Centralized Logging**: AWS CloudWatch Logs
- **Log Aggregation**: OpenSearch for log analysis
- **Correlation IDs**: Request tracing across services

### Metrics & Monitoring
- **Application Metrics**: Custom business metrics
- **Infrastructure Metrics**: AWS CloudWatch metrics
- **Performance Monitoring**: APM with AWS X-Ray
- **Alerting**: CloudWatch alarms with SNS notifications

### Health Checks
- **Service Health**: HTTP endpoints for each service
- **Database Health**: Connection and query performance
- **Queue Health**: Message processing rates
- **Dependency Health**: External service availability

## 🚀 Deployment Architecture

### Environment Strategy
- **Development**: Local Docker Compose
- **Staging**: AWS with limited resources
- **Production**: AWS with full HA configuration

### CI/CD Pipeline
- **Source Control**: GitHub with branch protection
- **Build**: Multi-language build pipelines
- **Testing**: Automated unit and integration tests
- **Deployment**: Blue-green deployments
- **Rollback**: Automated rollback capabilities

### Infrastructure as Code
- **AWS CDK**: Type-safe infrastructure definitions
- **Environment Variables**: Configuration management
- **Secrets**: Automated secret rotation
- **Backup**: Automated database backups

## 🔄 Scalability & Performance

### Horizontal Scaling
- **Auto Scaling Groups**: EC2 instances for APIs
- **Lambda Concurrency**: Automatic scaling for functions
- **RDS Read Replicas**: Read scaling for database
- **OpenSearch Scaling**: Cluster scaling policies

### Performance Optimization
- **Caching**: Redis for frequently accessed data
- **CDN**: CloudFront for static assets
- **Database Optimization**: Indexing, query optimization
- **Connection Pooling**: Database connection management

### Load Balancing
- **Application Load Balancer**: HTTP/HTTPS traffic
- **Network Load Balancer**: TCP traffic
- **Health Checks**: Automatic unhealthy instance removal
- **SSL Termination**: Centralized SSL certificate management

## 🛠️ Development Architecture

### Code Organization
- **Monorepo Strategy**: Shared contracts and SDK
- **Service Boundaries**: Clear service responsibilities
- **API Versioning**: Semantic versioning for APIs
- **Documentation**: OpenAPI specifications

### Testing Strategy
- **Unit Tests**: Service-level testing
- **Integration Tests**: Cross-service testing
- **End-to-End Tests**: Full system testing
- **Performance Tests**: Load and stress testing

### Development Workflow
- **Feature Branches**: GitFlow workflow
- **Code Review**: Mandatory peer review
- **Automated Testing**: CI/CD pipeline integration
- **Documentation**: Automated API documentation

---

*This architecture document is maintained by the Cloudvelous team and updated with each major system change.*
