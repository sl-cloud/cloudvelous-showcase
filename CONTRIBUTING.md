# 🤝 Contributing to Cloudvelous

> **Development Standards and Conventions**

## 🎯 Getting Started

### Prerequisites

Before contributing, ensure you have:

- **Git** installed and configured
- **Docker** and **Docker Compose** for local development
- **Node.js 18+** for frontend development
- **PHP 8.2+** for PHP services
- **.NET 8 SDK** for C# services
- **Python 3.11+** for Python services
- **AWS CLI** configured (for deployment testing)

### Development Setup

```bash
# Fork and clone the repository
git clone https://github.com/your-username/cloudvelous-showcase.git
cd cloudvelous-showcase

# Add upstream remote
git remote add upstream https://github.com/sl-cloud/cloudvelous-showcase.git

# Setup development environment
./scripts/setup-dev.sh
```

## 📋 Development Workflow

### 1. Branch Strategy

We follow **GitFlow** workflow:

```bash
# Feature development
git checkout -b feature/your-feature-name
git checkout -b feature/add-user-authentication

# Bug fixes
git checkout -b bugfix/fix-login-issue

# Hotfixes
git checkout -b hotfix/critical-security-fix

# Release preparation
git checkout -b release/v1.2.0
```

### 2. Commit Convention

We use **Conventional Commits**:

```bash
# Format: type(scope): description
feat(auth): add JWT token validation
fix(api): resolve CORS issue in analytics endpoint
docs(readme): update installation instructions
test(integration): add E2E tests for lead processing
refactor(sdk): improve error handling in AWS client
```

**Commit Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

### 3. Pull Request Process

```bash
# 1. Create feature branch
git checkout -b feature/your-feature

# 2. Make changes and commit
git add .
git commit -m "feat(service): add new functionality"

# 3. Push to your fork
git push origin feature/your-feature

# 4. Create Pull Request
# - Use descriptive title
# - Fill out PR template
# - Link related issues
# - Request appropriate reviewers
```

## 🏗️ Code Standards

### C# (.NET 8) Standards

Following the established C# AI Coding Agent conventions:

```csharp
// ✅ Good: Clean Architecture with DI
public class LeadProcessorService(
    ILogger<LeadProcessorService> logger,
    ILeadRepository repository,
    IDateTimeProvider timeProvider)
{
    public async Task<ProcessLeadResult> ProcessLeadAsync(
        ProcessLeadRequest request,
        CancellationToken cancellationToken = default)
    {
        var now = timeProvider.Now.UtcDateTime;
        
        var lead = await repository.GetByIdAsync(request.LeadId, cancellationToken)
            ?? throw new NotFoundException($"Lead {request.LeadId} not found");
            
        logger.LogInformation("Processing lead {LeadId} at {Time}", 
            request.LeadId, now);
            
        return new ProcessLeadResult(lead.Id, lead.Status);
    }
}

// ✅ Good: Async all the way down
public async Task<IActionResult> GetLeadsAsync(
    CancellationToken cancellationToken = default)
{
    var leads = await _leadService.GetLeadsAsync(cancellationToken);
    return Ok(leads);
}

// ❌ Bad: Blocking calls
public IActionResult GetLeads()
{
    var leads = _leadService.GetLeadsAsync().Result; // Don't do this
    return Ok(leads);
}
```

**C# Requirements:**
- Use `async/await` for all I/O operations
- Use `DateTimeOffset` instead of `DateTime`
- Implement proper error handling with meaningful exceptions
- Use dependency injection for all dependencies
- Include XML documentation for public APIs
- Support `CancellationToken` in async methods

### PHP (Laravel/Symfony) Standards

```php
<?php

// ✅ Good: Laravel Controller with proper validation
class LeadController extends Controller
{
    public function __construct(
        private LeadService $leadService,
        private LoggerInterface $logger
    ) {}

    public function store(StoreLeadRequest $request): JsonResponse
    {
        try {
            $lead = $this->leadService->createLead($request->validated());
            
            $this->logger->info('Lead created', [
                'lead_id' => $lead->id,
                'email' => $lead->email
            ]);
            
            return response()->json($lead, 201);
        } catch (ValidationException $e) {
            return response()->json(['errors' => $e->errors()], 422);
        }
    }
}

// ✅ Good: Service with proper error handling
class LeadService
{
    public function createLead(array $data): Lead
    {
        DB::beginTransaction();
        
        try {
            $lead = Lead::create($data);
            
            // Send to queue
            dispatch(new ProcessLeadJob($lead));
            
            DB::commit();
            return $lead;
        } catch (Exception $e) {
            DB::rollBack();
            throw new LeadCreationException('Failed to create lead', 0, $e);
        }
    }
}
```

**PHP Requirements:**
- Use type hints for all parameters and return types
- Implement proper exception handling
- Use dependency injection
- Follow PSR-12 coding standards
- Use Eloquent relationships properly
- Implement proper validation using Form Requests

### Python (FastAPI) Standards

```python
# ✅ Good: FastAPI with proper typing and error handling
from fastapi import FastAPI, HTTPException, Depends
from pydantic import BaseModel
from typing import List, Optional
import logging

logger = logging.getLogger(__name__)

class LeadAnalysisRequest(BaseModel):
    lead_id: str
    text_content: str

class LeadAnalysisResponse(BaseModel):
    lead_id: str
    sentiment: str
    confidence: float
    entities: List[str]

class LeadAnalysisService:
    def __init__(self, ai_client: AIClient):
        self.ai_client = ai_client
    
    async def analyze_lead(
        self, 
        request: LeadAnalysisRequest
    ) -> LeadAnalysisResponse:
        try:
            result = await self.ai_client.analyze_sentiment(
                request.text_content
            )
            
            logger.info(f"Analyzed lead {request.lead_id}")
            
            return LeadAnalysisResponse(
                lead_id=request.lead_id,
                sentiment=result.sentiment,
                confidence=result.confidence,
                entities=result.entities
            )
        except AIClientException as e:
            logger.error(f"AI analysis failed for lead {request.lead_id}: {e}")
            raise HTTPException(status_code=500, detail="Analysis failed")

@app.post("/api/analyze", response_model=LeadAnalysisResponse)
async def analyze_lead(
    request: LeadAnalysisRequest,
    service: LeadAnalysisService = Depends(get_analysis_service)
):
    return await service.analyze_lead(request)
```

**Python Requirements:**
- Use type hints for all functions and variables
- Follow PEP 8 style guidelines
- Use async/await for I/O operations
- Implement proper error handling with custom exceptions
- Use Pydantic models for data validation
- Include comprehensive docstrings

### React (TypeScript) Standards

```typescript
// ✅ Good: React component with proper typing and error handling
interface Lead {
  id: string;
  name: string;
  email: string;
  status: LeadStatus;
  createdAt: string;
}

interface LeadListProps {
  leads: Lead[];
  onLeadSelect: (lead: Lead) => void;
  loading?: boolean;
}

export const LeadList: React.FC<LeadListProps> = ({
  leads,
  onLeadSelect,
  loading = false
}) => {
  const [error, setError] = useState<string | null>(null);

  const handleLeadClick = useCallback((lead: Lead) => {
    try {
      onLeadSelect(lead);
    } catch (err) {
      setError('Failed to select lead');
      console.error('Lead selection error:', err);
    }
  }, [onLeadSelect]);

  if (loading) {
    return <LoadingSpinner />;
  }

  if (error) {
    return <ErrorMessage message={error} onRetry={() => setError(null)} />;
  }

  return (
    <div className="lead-list">
      {leads.map((lead) => (
        <LeadCard
          key={lead.id}
          lead={lead}
          onClick={() => handleLeadClick(lead)}
        />
      ))}
    </div>
  );
};

// ✅ Good: Custom hook with proper error handling
export const useLeads = () => {
  const [leads, setLeads] = useState<Lead[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchLeads = useCallback(async () => {
    setLoading(true);
    setError(null);
    
    try {
      const response = await api.get<Lead[]>('/api/leads');
      setLeads(response.data);
    } catch (err) {
      setError('Failed to fetch leads');
      console.error('Fetch leads error:', err);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchLeads();
  }, [fetchLeads]);

  return { leads, loading, error, refetch: fetchLeads };
};
```

**React Requirements:**
- Use TypeScript for all components and hooks
- Implement proper error boundaries
- Use React.memo for performance optimization
- Follow functional component patterns
- Use custom hooks for business logic
- Implement proper loading and error states

## 🧪 Testing Standards

### Test Structure

All services must include:

```bash
# Unit Tests
tests/unit/
├── test_services/
├── test_controllers/
├── test_models/
└── test_utilities/

# Integration Tests
tests/integration/
├── test_api_endpoints/
├── test_database/
└── test_external_services/

# End-to-End Tests
tests/e2e/
├── test_user_flows/
└── test_cross_service/
```

### Test Requirements

**C# Tests:**
```csharp
[Test]
public async Task ProcessLeadAsync_ValidLead_ReturnsSuccessResult()
{
    // Arrange
    var request = new ProcessLeadRequest { LeadId = "test-id" };
    var expectedLead = new Lead { Id = "test-id", Status = "Processed" };
    
    _repository.Setup(r => r.GetByIdAsync("test-id", It.IsAny<CancellationToken>()))
        .ReturnsAsync(expectedLead);
    
    // Act
    var result = await _service.ProcessLeadAsync(request);
    
    // Assert
    result.Should().NotBeNull();
    result.LeadId.Should().Be("test-id");
    result.Status.Should().Be("Processed");
}
```

**PHP Tests:**
```php
public function test_create_lead_with_valid_data()
{
    // Arrange
    $leadData = [
        'name' => 'John Doe',
        'email' => 'john@example.com',
        'phone' => '+1234567890'
    ];
    
    // Act
    $lead = $this->leadService->createLead($leadData);
    
    // Assert
    $this->assertInstanceOf(Lead::class, $lead);
    $this->assertEquals('John Doe', $lead->name);
    $this->assertEquals('john@example.com', $lead->email);
    $this->assertDatabaseHas('leads', $leadData);
}
```

**Python Tests:**
```python
@pytest.mark.asyncio
async def test_analyze_lead_success():
    # Arrange
    request = LeadAnalysisRequest(
        lead_id="test-id",
        text_content="This is a positive review"
    )
    
    mock_result = AnalysisResult(
        sentiment="positive",
        confidence=0.95,
        entities=["review"]
    )
    
    ai_client.analyze_sentiment.return_value = mock_result
    
    # Act
    result = await service.analyze_lead(request)
    
    # Assert
    assert result.lead_id == "test-id"
    assert result.sentiment == "positive"
    assert result.confidence == 0.95
```

**React Tests:**
```typescript
describe('LeadList', () => {
  it('renders leads correctly', () => {
    const mockLeads: Lead[] = [
      { id: '1', name: 'John Doe', email: 'john@example.com', status: 'new', createdAt: '2024-01-01' }
    ];
    
    render(<LeadList leads={mockLeads} onLeadSelect={jest.fn()} />);
    
    expect(screen.getByText('John Doe')).toBeInTheDocument();
    expect(screen.getByText('john@example.com')).toBeInTheDocument();
  });
  
  it('calls onLeadSelect when lead is clicked', () => {
    const mockOnSelect = jest.fn();
    const mockLead: Lead = { id: '1', name: 'John Doe', email: 'john@example.com', status: 'new', createdAt: '2024-01-01' };
    
    render(<LeadList leads={[mockLead]} onLeadSelect={mockOnSelect} />);
    
    fireEvent.click(screen.getByText('John Doe'));
    
    expect(mockOnSelect).toHaveBeenCalledWith(mockLead);
  });
});
```

### Test Coverage Requirements

- **Unit Tests**: Minimum 80% code coverage
- **Integration Tests**: Cover all API endpoints
- **E2E Tests**: Cover critical user flows
- **Performance Tests**: For high-traffic endpoints

## 📝 Documentation Standards

### API Documentation

All APIs must include:

```yaml
# OpenAPI Specification
openapi: 3.0.0
info:
  title: Cloudvelous Analytics API
  version: 1.0.0
  description: Analytics and reporting API for Cloudvelous system

paths:
  /api/analytics/leads:
    get:
      summary: Get lead analytics
      description: Retrieve analytics data for leads
      parameters:
        - name: date_from
          in: query
          schema:
            type: string
            format: date
      responses:
        '200':
          description: Successful response
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/LeadAnalytics'
```

### Code Documentation

```csharp
/// <summary>
/// Processes lead data and stores it in the database.
/// </summary>
/// <param name="request">The lead processing request containing lead data.</param>
/// <param name="cancellationToken">Token to cancel the operation.</param>
/// <returns>A task representing the lead processing result.</returns>
/// <exception cref="NotFoundException">Thrown when the lead is not found.</exception>
/// <exception cref="ValidationException">Thrown when the lead data is invalid.</exception>
public async Task<ProcessLeadResult> ProcessLeadAsync(
    ProcessLeadRequest request,
    CancellationToken cancellationToken = default)
```

## 🔍 Code Review Process

### Review Checklist

**Before Submitting:**
- [ ] Code follows style guidelines
- [ ] All tests pass
- [ ] Documentation is updated
- [ ] No console.log/debug statements
- [ ] Error handling is implemented
- [ ] Security considerations addressed

**Review Criteria:**
- **Functionality**: Does the code work as intended?
- **Performance**: Are there any performance issues?
- **Security**: Are there any security vulnerabilities?
- **Maintainability**: Is the code easy to understand and modify?
- **Testing**: Are there adequate tests?

### Review Process

1. **Self Review**: Review your own code before submitting
2. **Peer Review**: At least one team member must review
3. **Automated Checks**: All CI/CD checks must pass
4. **Approval**: At least one approval required for merge

## 🚀 Deployment Standards

### Pre-Deployment Checklist

- [ ] All tests pass
- [ ] Code review approved
- [ ] Documentation updated
- [ ] Environment variables configured
- [ ] Database migrations ready
- [ ] Rollback plan prepared

### Deployment Process

```bash
# 1. Create release branch
git checkout -b release/v1.2.0

# 2. Update version numbers
# Update package.json, composer.json, etc.

# 3. Run full test suite
./scripts/run-all-tests.sh

# 4. Deploy to staging
./scripts/deploy-staging.sh

# 5. Run E2E tests
./scripts/run-e2e-tests.sh

# 6. Deploy to production
./scripts/deploy-production.sh
```

## 🐛 Issue Reporting

### Bug Reports

Use the bug report template:

```markdown
## Bug Description
Brief description of the bug.

## Steps to Reproduce
1. Go to '...'
2. Click on '....'
3. Scroll down to '....'
4. See error

## Expected Behavior
What you expected to happen.

## Actual Behavior
What actually happened.

## Environment
- OS: [e.g. Windows 10, macOS 12, Ubuntu 20.04]
- Browser: [e.g. Chrome 91, Firefox 89]
- Version: [e.g. 1.2.0]

## Additional Context
Any other context about the problem.
```

### Feature Requests

Use the feature request template:

```markdown
## Feature Description
Brief description of the feature.

## Use Case
Why is this feature needed?

## Proposed Solution
How would you like this feature to work?

## Alternatives
Any alternative solutions you've considered?

## Additional Context
Any other context about the feature request.
```

## 📞 Getting Help

### Resources

- **Documentation**: Check the `/docs` directory
- **Issues**: Search existing GitHub issues
- **Discussions**: Use GitHub Discussions for questions
- **Slack**: Join our development Slack channel

### Contact

- **Technical Questions**: Create a GitHub Discussion
- **Bug Reports**: Create a GitHub Issue
- **Security Issues**: Email security@cloudvelous.com
- **General Questions**: Email dev@cloudvelous.com

---

*This contributing guide is maintained by the Cloudvelous team and updated with each process change.*
