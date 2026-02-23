# AGENTS.md - Celonis to Power BI Migration Tool

> **Guide for AI Coding Agents** - This file contains essential information for understanding and working with this codebase.

---

## Project Overview

The **Celonis to Power BI Migration Tool** is a Python-based ETL pipeline that extracts PQL (Process Query Language) formulas from Celonis Studio, translates them to T-SQL/DAX, and deploys them to Power BI. It uses a 3-Agent Architecture:

- **Agent 1 (Extractor)**: Connects to Celonis via PyCelonis API, extracts KPIs and Data Model transformations
- **Agent 2 (Translator)**: Converts PQL formulas to T-SQL using rule-based translation
- **Agent 3 (Deployer)**: Generates deployment artifacts (Tabular Editor scripts, DAX files, TMSL JSON) for Power BI

The project also includes a Flask API for serving translated data and auto-deploys to PythonAnywhere for Power BI connectivity.

---

## Technology Stack

| Component | Technology |
|-----------|------------|
| Language | Python 3.9+ |
| Configuration | Pydantic Settings + python-dotenv |
| Data Validation | Pydantic v2 |
| HTTP Client | requests |
| API Framework | Flask + flask-cors |
| Celonis Integration | PyCelonis (private PyPI) |
| LLM (Optional) | Groq API via langchain-groq |
| Testing | pytest |
| Code Quality | black, flake8 |
| Deployment | PythonAnywhere API |

---

## Project Structure

```
celonis-migration/
├── config/                     # Configuration module
│   ├── __init__.py
│   └── settings.py            # Pydantic Settings class
│
├── data/                       # Data storage
│   ├── raw/                   # Agent 1 outputs
│   │   ├── extracted_kpis.json
│   │   ├── extracted_transformations.json
│   │   └── data_model_sql.json
│   ├── processed/             # Agent 2 outputs
│   │   ├── translated_kpis_sql_flat.json
│   │   ├── powerbi_package_*.json
│   │   └── measures_import.csv
│   └── output/                # Agent 3 outputs
│       ├── deploy_measures.cs
│       ├── celonis_measures.dax
│       ├── celonis_measures_tmsl.json
│       └── DEPLOYMENT_GUIDE.md
│
├── docs/                       # Documentation
│   ├── ARCHITECTURE.md
│   ├── DEPLOYMENT.md
│   ├── API.md
│   ├── PQL_TO_DAX_REFERENCE.md
│   └── TROUBLESHOOTING.md
│
├── logs/                       # Application logs (agent1_*.log)
│
├── src/                        # Source code
│   ├── __init__.py
│   ├── main.py                # Main pipeline orchestrator
│   │
│   ├── agent1/                # Celonis Extractor
│   │   ├── __init__.py
│   │   ├── main.py            # Entry point
│   │   ├── extractor.py       # KPI/Transformation extraction logic
│   │   ├── connectors.py      # PyCelonis API wrapper
│   │   └── models.py          # CelonisKPI, CelonisTransformation, ExtractionResult
│   │
│   ├── agent2/                # PQL to SQL Translator
│   │   ├── __init__.py
│   │   ├── main.py            # PowerBIIntegrationEngine
│   │   ├── translator.py      # PQLtoSQLTranslator class
│   │   ├── models.py          # DAXMeasure, DataModelSchema, PowerBIPackage
│   │   ├── llm_client.py      # Groq LLM integration
│   │   └── validator.py       # SQL validation
│   │
│   ├── agent3/                # Power BI Deployer
│   │   ├── __init__.py
│   │   ├── main.py
│   │   ├── deployer.py        # PowerBIDeployer class
│   │   └── template_generator.py
│   │
│   ├── api/                   # Flask API Server
│   │   ├── main.py            # Flask app with endpoints
│   │   ├── requirements.txt
│   │   └── data/processed/    # API data files
│   │
│   └── utils/                 # Shared utilities
│       ├── __init__.py
│       ├── logger.py          # Logging configuration
│       ├── file_handler.py    # File I/O operations
│       └── dax_formatter.py   # DAX formatting utilities
│
├── TabularEditor/             # Bundled Tabular Editor CLI
│   └── TabularEditor.exe
│
├── tests/                     # Unit tests
│   ├── __init__.py
│   └── test_extractor.py
│
├── .env                       # Environment variables (gitignored)
├── .env.example              # Example environment file
├── requirements.txt          # Python dependencies
├── setup.py                  # Package setup
├── run_all.py                # One-click automation script
├── update_api.py             # PythonAnywhere upload script
└── debug_connection.py       # Connection debugging utility
```

---

## Configuration

The project uses **Pydantic Settings** for configuration management. All settings are loaded from environment variables defined in `.env` file.

### Required Environment Variables

```env
# Celonis Configuration (for Agent 1)
CELONIS_URL=https://your-team.celonis.cloud
CELONIS_API_TOKEN=your-api-token
CELONIS_KEY_TYPE=USER_KEY
KNOWLEDGE_MODEL_ID=your-km-id
DATA_MODEL_ID=your-dm-id

# Groq LLM Configuration (optional, for Agent 2)
GROQ_API_KEY=your-groq-key

# Power BI Configuration (optional, for Agent 3 API deployment)
PBI_ACCESS_TOKEN=your-pbi-token
PBI_WORKSPACE_ID=your-workspace-id

# Output Configuration
OUTPUT_DIR=./data/raw
LOG_LEVEL=INFO
```

### Configuration Class

Located in `config/settings.py`:

```python
class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="allow",
    )
    
    celonis_url: str
    celonis_api_token: str
    knowledge_model_id: Optional[str]
    data_model_id: Optional[str]
    groq_api_key: Optional[str]
    output_dir: Path = Field(default=Path("./data/raw"))
    log_dir: Path = Field(default=Path("./logs"))
```

---

## Build and Run Commands

### Full Pipeline (Recommended)

```bash
python run_all.py
```

Runs: Agent 1 → Agent 2 → Prepare API Data → Upload to PythonAnywhere

### Individual Components

```bash
# Agent 1 only - Extract from Celonis
python -m src.agent1.main

# Agent 2 only - Translate PQL to SQL
python -m src.agent2.main

# Full pipeline with options
python -m src.main --run-all
python -m src.main --extract-only
python -m src.main --translate-only
python -m src.main --deploy-only --mode api
python -m src.main --deploy-only --mode pbit

# API server locally
python src/api/main.py

# Upload to PythonAnywhere
python update_api.py

# Debug Celonis connection
python debug_connection.py
```

### Installation

```bash
# Create virtual environment
python -m venv venv
venv\Scripts\activate  # Windows

# Install dependencies
pip install -r requirements.txt

# Copy and edit environment file
copy .env.example .env
# Edit .env with your credentials
```

---

## Code Style Guidelines

### Python Style

- **Formatter**: black (line length 88)
- **Linter**: flake8
- **Type Hints**: Use for function signatures
- **Docstrings**: Google-style docstrings

### Example Code Pattern

```python
"""
Module description.
"""
from datetime import datetime
from typing import Dict, List, Optional
from pydantic import BaseModel, Field


class MyModel(BaseModel):
    """
    Model description.
    
    Attributes:
        field1: Description of field1
        field2: Description of field2
    """
    field1: str = Field(..., description="Required field")
    field2: Optional[int] = Field(default=None, description="Optional field")
    created_at: datetime = Field(default_factory=datetime.now)


def process_data(data: List[Dict], limit: int = 100) -> List[MyModel]:
    """
    Process data and return list of models.
    
    Args:
        data: Input data dictionaries
        limit: Maximum items to process
        
    Returns:
        List of processed MyModel instances
        
    Raises:
        ValueError: If data is empty
    """
    if not data:
        raise ValueError("Data cannot be empty")
    
    return [MyModel(**item) for item in data[:limit]]
```

### File Organization

- One class per file for major components
- Group related functionality in modules
- Use `__init__.py` for clean exports
- Keep functions under 50 lines when possible

---

## Testing Instructions

### Run Tests

```bash
# Run all tests
pytest

# Run with coverage
pytest --cov=src tests/

# Run specific test file
pytest tests/test_extractor.py -v

# Run with verbose output
pytest -v
```

### Test Structure

Tests are in `tests/` directory using pytest:

```python
# tests/test_extractor.py
import pytest
from src.agent1.models import CelonisKPI, ExtractionResult


class TestCelonisKPI:
    """Test KPI model."""
    
    def test_kpi_creation(self):
        kpi = CelonisKPI(
            kpi_id="test-123",
            name="Test KPI",
            pql_formula="AVG(\"Column\")",
            record_id="record-1",
            attribute_type="KPI"
        )
        assert kpi.kpi_id == "test-123"
```

### Adding New Tests

1. Create test class for each module/class being tested
2. Use descriptive test method names
3. Test both success and failure cases
4. Use pytest fixtures for shared setup

---

## Data Flow Architecture

### Agent 1 → Agent 2 → Agent 3 Pipeline

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Agent 1   │────▶│   Agent 2   │────▶│   Agent 3   │
│  Extractor  │     │  Translator │     │  Deployer   │
└─────────────┘     └─────────────┘     └─────────────┘
       │                   │                   │
       ▼                   ▼                   ▼
data/raw/           data/processed/      data/output/
  - extracted_kpis.json   - translated_kpis_sql_flat.json  - deploy_measures.cs
  - extracted_transformations.json  - powerbi_package_*.json  - celonis_measures.dax
  - data_model_sql.json   - measures_import.csv     - DEPLOYMENT_GUIDE.md
```

### Translation Pipeline (Agent 2)

```
PQL Input
    │
    ▼
Pattern Matching (Rule-based)
    │
    ├── Match? ──Yes──▶ Generate SQL ──▶ Validate ──▶ Output
    │
    No
    │
    ▼
LLM Translation (Groq - optional)
    │
    ▼
Generate SQL
    │
    ▼
Output with validation status
```

---

## API Endpoints

The Flask API in `src/api/main.py` provides these endpoints:

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Service info and available endpoints |
| `/health` | GET | Health check with Agent 1/2 status |
| `/translate` | POST | Translate single PQL to SQL |
| `/kpis` | GET | Get all translated KPIs |
| `/data-model` | GET | Get semantic data model |
| `/tables` | GET | Get list of available tables |
| `/powerbi/connect` | GET | Power BI connection instructions |
| `/powerbi/measures` | GET | Get measures formatted for Power BI |
| `/powerbi/measures.csv` | GET | Download measures as CSV |
| `/powerbi/tmsl` | GET | Get TMSL script for SSAS |
| `/sync` | POST | Trigger re-processing of Agent 1 outputs |

---

## Adding New PQL Translation Patterns

To add support for new PQL functions, edit `src/agent2/translator.py`:

```python
def _translate_to_sql(self, pql: str, kpi_name: str = "") -> str:
    # ... existing patterns ...
    
    # Add new pattern (place before fallback)
    new_pattern = r'NEW_FUNC\s*\(\s*"([^"]+)"\s*\)'
    match = re.search(new_pattern, pql_clean, re.IGNORECASE)
    if match:
        param = match.group(1)
        return f"NEW_SQL_FUNC([{param}])"
    
    # Fallback - return as-is with comment
    return f"/* PQL: {pql_clean} */ {pql_clean}"
```

Patterns are matched in order, so place more specific patterns before generic ones.

---

## Security Considerations

### API Credentials

- `.env` file is gitignored - never commit credentials
- API tokens are validated on startup
- No credentials in logs (sanitized)

### Data Storage

- All extracted data stays local in `data/` directory
- No external transmission except:
  - Celonis API (required for extraction)
  - Groq API (optional, for LLM translation)
  - PythonAnywhere (configured deployment target)

### Best Practices

- Rotate API tokens regularly
- Use environment-specific `.env` files
- Review generated DAX/SQL before deployment
- Keep Tabular Editor scripts in version control (no secrets)

---

## Common Tasks

### Adding a New Output Format

Extend `PowerBIDeployer` in `src/agent3/deployer.py`:

```python
def _generate_files(self, measures: List[Dict]) -> Dict:
    # ... existing files ...
    
    # Add new format
    custom_file = self._create_custom_format(measures, output_dir)
    files_created['custom'] = str(custom_file)
    
    return {...}

def _create_custom_format(self, measures: List[Dict], output_dir: Path) -> Path:
    """Create custom format file."""
    custom_file = output_dir / "custom_format.txt"
    
    with open(custom_file, 'w', encoding='utf-8') as f:
        for m in measures:
            f.write(f"{m['kpi_name']}: {m['dax_code']}\n")
    
    return custom_file
```

### Modifying the API

Add new endpoints in `src/api/main.py`:

```python
@app.route('/new-endpoint', methods=['GET'])
def new_endpoint():
    """Description of endpoint."""
    data = load_some_data()
    return jsonify({
        "status": "success",
        "data": data
    })
```

### Extending Data Models

Add new fields to Pydantic models in `src/agent1/models.py` or `src/agent2/models.py`:

```python
class CelonisKPI(BaseModel):
    # ... existing fields ...
    
    new_field: Optional[str] = Field(
        default=None, 
        description="Description of new field"
    )
```

---

## Troubleshooting

### Common Issues

1. **PyCelonis Import Error**: Ensure you have access to Celonis private PyPI
2. **Connection Failed**: Check CELONIS_URL and CELONIS_API_TOKEN in .env
3. **Translation Failures**: Check logs in `logs/` directory
4. **Tabular Editor Not Found**: Use bundled version at `TabularEditor\TabularEditor.exe`

### Debug Mode

```bash
# Enable debug logging
LOG_LEVEL=DEBUG python -m src.agent1.main

# Test Celonis connection
python debug_connection.py
```

---

## File Naming Conventions

- **Source files**: lowercase_with_underscores.py
- **Test files**: test_*.py
- **Data files**: lowercase_with_underscores.json
- **Output files**: snake_case with timestamps where applicable
- **Log files**: agent{1|2}_YYYYMMDD_HHMMSS.log

---

## Dependencies

Key dependencies from `requirements.txt`:

```
# Core
pycelonis>=2.0.0  # Requires Celonis private PyPI
pandas>=2.0.0
pydantic>=2.0.0
pydantic-settings>=2.0.0
python-dotenv>=1.0.0
requests>=2.31.0
tqdm>=4.65.0

# API
flask
flask-cors

# LLM (optional)
langchain-groq>=0.1.0
langchain-core>=0.1.0

# Development
pytest>=7.4.0
black>=23.0.0
flake8>=6.0.0
```

---

*Last Updated: 2026-02-16*
*Project: Celonis to Power BI Migration Tool*
