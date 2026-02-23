# Architecture Guide

## System Overview

The Celonis to Power BI Migration Tool is built on a **3-Agent Architecture** that follows the ETL (Extract, Transform, Load) pattern with modern Python practices.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           USER INTERFACE LAYER                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌─────────────────┐  │
│  │   CLI Tool   │  │  API Server  │  │ Direct Call  │  │ Scheduled Task  │  │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  └─────────────────┘  │
└─────────┼─────────────────┼─────────────────┼───────────────────────────────┘
          │                 │                 │
          └─────────────────┼─────────────────┘
                            ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         ORCHESTRATION LAYER                                  │
│                    ┌───────────────────────┐                                 │
│                    │    src/main.py        │                                 │
│                    │  (Pipeline Controller)│                                 │
│                    └───────────┬───────────┘                                 │
└────────────────────────────────┼────────────────────────────────────────────┘
                                 │
         ┌───────────────────────┼───────────────────────┐
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│    AGENT 1      │    │    AGENT 2      │    │    AGENT 3      │
│   Extractor     │───▶│   Translator    │───▶│   Deployer      │
│                 │    │                 │    │                 │
│ ┌─────────────┐ │    │ ┌─────────────┐ │    │ ┌─────────────┐ │
│ │  Celonis    │ │    │ │  Rule-Based │ │    │ │  Tabular    │ │
│ │  Connector  │ │    │ │  Translator │ │    │ │  Editor     │ │
│ └─────────────┘ │    │ └─────────────┘ │    │ │  Script     │ │
│ ┌─────────────┐ │    │ ┌─────────────┐ │    │ │  Generator  │ │
│ │   KPI       │ │    │ │  LLM Client │ │    │ └─────────────┘ │
│ │ Extractor   │ │    │ │  (Groq)     │ │    │ ┌─────────────┐ │
│ └─────────────┘ │    │ └─────────────┘ │    │ │   DAX File  │ │
│ ┌─────────────┐ │    │ ┌─────────────┐ │    │ │  Generator  │ │
│ │  Output:    │ │    │ │  DAX        │ │    │ └─────────────┘ │
│ │  JSON/CSV   │ │    │ │  Validator  │ │    │ ┌─────────────┐ │
│ └─────────────┘ │    │ └─────────────┘ │    │ │   TMSL      │ │
│                 │    │ ┌─────────────┐ │    │ │   JSON      │ │
│                 │    │ │  Output:    │ │    │ └─────────────┘ │
│                 │    │ │  DAX/SQL    │ │    │                 │
│                 │    │ └─────────────┘ │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
   data/raw/              data/processed/           data/output/
   extracted_kpis.json    translated_kpis.json     deploy_measures.cs
```

## Agent Details

### Agent 1: Celonis Extractor

**Purpose**: Extract KPIs and formulas from Celonis Studio

**Components**:
- **CelonisConnector**: PyCelonis API wrapper with connection pooling
- **CelonisExtractor**: Main extraction logic
- **Models**: Pydantic models for data validation

**Data Flow**:
```
Celonis Cloud API
       │
       ▼
PyCelonis Client
       │
       ▼
Knowledge Model / Analysis
       │
       ▼
Extract KPIs & PQL Formulas
       │
       ▼
Validate & Structure (Pydantic)
       │
       ▼
Save to JSON/CSV
```

**Key Classes**:
```python
class CelonisKPI(BaseModel):
    kpi_id: str
    name: str
    pql_formula: str
    description: str
    record_id: str
    attribute_type: str
    raw_metadata: Dict
    extracted_at: datetime
```

### Agent 2: PQL Translator

**Purpose**: Convert PQL formulas to DAX or T-SQL

**Translation Strategy**:
1. **Rule-Based**: Pattern matching for common PQL functions
2. **LLM Fallback**: Groq API for complex translations
3. **Validation**: DAX syntax checker

**Translation Pipeline**:
```
PQL Input
    │
    ▼
Pattern Matching
    │
    ├── Match? ──Yes──▶ Generate DAX ──▶ Validate ──▶ Output
    │
    No
    │
    ▼
LLM Translation (Groq)
    │
    ▼
Generate DAX
    │
    ▼
Validate
    │
    ▼
Output
```

**Supported PQL → DAX Mappings**:

| PQL Function | DAX Equivalent |
|--------------|----------------|
| `COUNT()` | `COUNT()` |
| `COUNT(DISTINCT ...)` | `DISTINCTCOUNT()` |
| `SUM()` | `SUM()` |
| `AVG()` | `AVERAGE()` |
| `KPI("name")` | `[name]` (measure reference) |
| `FILTER KPI` | `IF()` with measure condition |
| `CASE WHEN` | `SWITCH()` or `IF()` |
| `TODAY()` | `TODAY()` |

### Agent 3: Power BI Deployer

**Purpose**: Generate deployment artifacts for Power BI

**Output Formats**:
1. **Tabular Editor Script** (`.cs`): C# script for automated deployment
2. **DAX File** (`.dax`): Plain DAX for manual copy-paste
3. **TMSL JSON**: For SSMS/Power BI Premium XMLA endpoints
4. **Deployment Guide**: Markdown with step-by-step instructions

**Tabular Editor Script Structure**:
```csharp
// Generated C# Script
foreach(var measureInfo in new[] {
    new { Name = "KPI Name", DAX = "DAX Formula", Description = "..." },
    // ... more measures
}) {
    var measure = table.AddMeasure(measureInfo.Name);
    measure.Expression = measureInfo.DAX;
    measure.Description = measureInfo.Description;
}
```

## Data Models

### Pydantic Models

All data models use Pydantic for:
- **Validation**: Automatic type checking
- **Serialization**: JSON export/import
- **Documentation**: Self-documenting field descriptions

### Model Hierarchy

```
BaseModel (Pydantic)
    │
    ├── CelonisKPI (Agent 1)
    │   ├── kpi_id: str
    │   ├── name: str
    │   ├── pql_formula: str
    │   └── ...
    │
    ├── ExtractionResult (Agent 1)
    │   ├── kpis: List[CelonisKPI]
    │   ├── total_count: int
    │   └── ...
    │
    ├── DAXMeasure (Agent 2)
    │   ├── kpi_id: str
    │   ├── kpi_name: str
    │   ├── original_pql: str
    │   ├── dax_code: str
    │   └── ...
    │
    └── TranslationResult (Agent 2)
        ├── measures: List[DAXMeasure]
        ├── total_count: int
        └── ...
```

## Configuration Management

### Pydantic Settings

Configuration is managed through `pydantic-settings` with environment variable support:

```python
class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
    )
    
    celonis_url: str
    celonis_api_token: str
    # ... more fields
```

**Validation Features**:
- URL format validation
- Directory auto-creation
- Required field checking
- Type coercion

## Error Handling

### Strategy

1. **Fail Fast**: Validate inputs early
2. **Graceful Degradation**: Continue pipeline even if some KPIs fail
3. **Detailed Logging**: Full traceability in `logs/` directory
4. **User-Friendly Messages**: Clear error descriptions

### Error Flow

```
Error Occurs
    │
    ▼
Catch at Agent Level
    │
    ▼
Log Full Stack Trace (DEBUG)
    │
    ▼
Display User-Friendly Message
    │
    ▼
Continue with Next Item / Stop Pipeline
```

## Extensibility

### Adding New PQL Functions

1. **Agent 2**: Add pattern in `translator.py`
```python
# In translate_pql_to_dax()
if 'NEW_FUNCTION' in pql_upper:
    return self._translate_new_function(pql_formula)
```

2. **API**: Add endpoint in `api/main.py`
```python
@app.route('/new-endpoint')
def new_endpoint():
    # Implementation
```

### Adding New Output Formats

Extend `PowerBIDeployer` in `src/agent3/deployer.py`:
```python
def generate_custom_format(self, measures: List[Dict]) -> str:
    # Custom format logic
    return formatted_output
```

## Security Considerations

### API Credentials
- `.env` file is gitignored
- API tokens validated on startup
- No credentials in logs

### Data Storage
- All data stays local in `data/` directory
- No external data transmission except:
  - Celonis API (required for extraction)
  - Groq API (optional, for LLM translation)

### Best Practices
- Rotate API tokens regularly
- Use environment-specific `.env` files
- Review generated DAX before deployment

## Performance

### Optimization Strategies

1. **Batch Processing**: Process KPIs in batches for large datasets
2. **Caching**: Cache Celonis connection
3. **Lazy Loading**: Load data only when needed
4. **Async Support**: Ready for async implementation

### Benchmarks

| Operation | ~Duration |
|-----------|-----------|
| Connect to Celonis | 2-3 seconds |
| Extract 100 KPIs | 5-10 seconds |
| Translate 100 KPIs | 10-30 seconds (rule-based) |
| Generate deployment files | 1-2 seconds |

## Testing Strategy

### Unit Tests
- Model validation
- Translation logic
- Configuration loading

### Integration Tests
- Celonis connection
- End-to-end pipeline
- API endpoints

### Test Coverage
Target: 80%+ code coverage

```bash
pytest --cov=src tests/
```
