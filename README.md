# Celonis to Power BI Migration Tool

> **Extract PQL from Celonis → Translate to SQL → Serve via API → Consume in Power BI**

---

## Architecture Overview

![Architecture](architecture.png)

**Workflow:**
1. **Agent 1** extracts PQL formulas from Celonis Knowledge Model → `data/raw/extracted_kpis.json`
2. **Agent 2** translates PQL to T-SQL → `data/processed/translated_kpis_sql.json`
3. **Flask API** (`src/api/main.py`) serves the SQL data via REST endpoints
4. **PythonAnywhere** hosts the API publicly
5. **Power BI** connects to the API URL and imports the data as a table
6. **Auto-update**: Changes trigger automatic upload and web app reload

---

## Quick Start

### One-Command Run

```bash
python run_all.py
```

This executes:
1. Agent 1: Extract PQL from Celonis
2. Agent 2: Convert PQL to SQL
3. Auto-upload to PythonAnywhere
4. Reload web app
5. Output Power BI URL

**Output:**
```
🎉 ALL DONE! PowerBI is ready!
URL: https://r01arora.pythonanywhere.com/table
```

---

## Detailed Usage

### Step 1: Extract from Celonis (Agent 1)

```bash
python -m src.agent1.main
```

**Input:** Celonis Knowledge Model (configured in `.env`)
**Output:** `data/raw/extracted_kpis.json`

**What it does:**
- Connects to Celonis via PyCelonis API
- Extracts KPIs and Filters from Knowledge Model
- Saves PQL formulas, names, descriptions, metadata

### Step 2: Translate to SQL (Agent 2)

```bash
python -m src.agent2.main
```

**Input:** `data/raw/extracted_kpis.json`
**Output:** `data/processed/translated_kpis_sql.json`

**Translation Examples:**

| PQL | SQL |
|-----|-----|
| `COUNT(CASE WHEN "MARD"."LABST" > 0 THEN "MARD"."MATNR" END)` | `COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END)` |
| `KPI("kpi_excess_stock")*100` | `([kpi_excess_stock] * 100)` |
| `FILTER KPI("kpi_excess_stock_value") > 0;` | `CASE WHEN [kpi_excess_stock_value] > 0 THEN 1 ELSE 0 END` |
| `COUNT(DISTINCT "MARC"."MATNR")` | `COUNT(DISTINCT [MARC].[MATNR])` |

### Step 3: Upload to PythonAnywhere

```bash
python update_api.py
```

**What it does:**
- Uploads `translated_kpis_sql.json` to PythonAnywhere
- Reloads the web application
- Makes new data available immediately

### Step 4: Connect Power BI

1. Open Power BI Desktop
2. Get Data → Web
3. Enter URL: `https://r01arora.pythonanywhere.com/table`
4. The table loads with columns: `kpi_id`, `kpi_name`, `original_pql`, `sql_code`, `is_valid`, `translated_at`

---

## API Endpoints

Base URL: `https://r01arora.pythonanywhere.com`

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Service info |
| `/health` | GET | Health check |
| `/translate` | POST | Translate single PQL to SQL |
| `/kpis` | GET | Get all translated KPIs |
| `/table` | GET | Get flat table format (for Power BI) |

### Example: Get Table Data

```bash
curl https://r01arora.pythonanywhere.com/table
```

**Response:**
```json
{
  "count": 36,
  "data": [
    {
      "kpi_id": "kpi_active_stocks",
      "kpi_name": "Active Stocks",
      "original_pql": "COUNT(CASE WHEN \"MARD\".\"LABST\" > 0 THEN \"MARD\".\"MATNR\" END)",
      "sql_code": "COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END)",
      "is_valid": true,
      "translated_at": "2026-02-16T20:23:07"
    }
  ]
}
```

### Example: Translate Single PQL

```bash
curl -X POST https://r01arora.pythonanywhere.com/translate \
  -H "Content-Type: application/json" \
  -d '{"pql": "COUNT(\"table\".\"col\")"}'
```

---

## Project Structure

```
celonis-migration/
├── src/
│   ├── agent1/                 # Celonis Extractor
│   │   ├── main.py            # Entry point
│   │   ├── extractor.py       # Extraction logic
│   │   ├── connectors.py      # Celonis API connection
│   │   └── models.py          # Pydantic models
│   │
│   ├── agent2/                 # PQL to SQL Translator
│   │   ├── main.py            # Entry point
│   │   └── translator.py      # Translation engine
│   │
│   └── api/                    # Flask API (deployed to PythonAnywhere)
│       ├── main.py            # Flask application
│       └── translated_kpis_sql.json  # Data file (auto-updated)
│
├── data/
│   ├── raw/
│   │   └── extracted_kpis.json       # Agent 1 output
│   └── processed/
│       └── translated_kpis_sql.json  # Agent 2 output
│
├── run_all.py                  # One-click automation
├── update_api.py               # PythonAnywhere uploader
├── requirements.txt            # Dependencies
└── .env                        # Configuration
```

---

## Configuration

Create `.env` file:

```env
# Celonis Configuration (for Agent 1)
CELONIS_URL=https://your-team.celonis.cloud
CELONIS_API_TOKEN=your-api-token
KNOWLEDGE_MODEL_ID=your-knowledge-model-id

# PythonAnywhere Configuration (for Auto-upload)
# Configured in update_api.py:
# USERNAME = "r01arora"
# API_TOKEN = "your-api-token"
```

---

## Supported PQL Patterns

The translator handles these PQL constructs:

### Aggregations
- `COUNT("table"."column")` → `COUNT([table].[column])`
- `COUNT(DISTINCT "table"."column")` → `COUNT(DISTINCT [table].[column])`
- `SUM("table"."column")` → `SUM([table].[column])`
- `AVG(...)` with CASE conditions

### Conditional Logic
- `CASE WHEN condition THEN value END` → `CASE WHEN condition THEN value END` (SQL syntax)
- `CASE WHEN ... THEN ... ELSE ... END`

### KPI References
- `KPI("name")` → `[name]`
- `KPI("name") * number` → `([name] * number)`
- `KPI("name") + number` → `([name] + number)`

### Filters
- `FILTER KPI("name") > value;` → `CASE WHEN [name] > value THEN 1 ELSE 0 END`
- `FILTER "table"."col" IS NOT NULL` → `CASE WHEN [table].[col] IS NOT NULL THEN 1 ELSE 0 END`
- `FILTER BIND("T1", "T2"."col")` → `CASE WHEN [T2].[col] IS NOT NULL THEN 1 ELSE 0 END`

### Date Functions
- `TODAY()` → `CAST(GETDATE() AS DATE)`
- `DAY("table"."date_col")` → `DATEDIFF(day, [table].[date_col], GETDATE())`
- `TO_DATE('YYYY-MM-DD', ...)` → `CONVERT(date, 'YYYY-MM-DD')`

### Advanced
- `COUNT_TABLE("table")` → `COUNT(*)`
- `INDEX_ORDER(PU_SUM(...), ASC/DESC)` → `RANK() OVER (ORDER BY ...)`
- Ratios with `COUNT(...) / COUNT(...)` (with NULLIF protection)

---

## Auto-Update Mechanism

When you run `run_all.py` or `update_api.py`:

1. **Upload**: JSON data uploaded to `/home/r01arora/translated_kpis_sql.json`
2. **Reload**: Web app reloaded via PythonAnywhere API
3. **Availability**: New data immediately available at `/table` endpoint
4. **Power BI**: Refresh data in Power BI to get latest

**No manual file upload needed** - fully automated.

---

## Development

### Run Individual Components

```bash
# Agent 1 only
python -m src.agent1.main

# Agent 2 only  
python -m src.agent2.main

# API locally
python src/api/main.py
# Then visit http://localhost:5000/table
```

### Add New Translations

Edit `src/agent2/translator.py`:

```python
def translate(self, pql_formula, kpi_id="", kpi_name=""):
    # Add new pattern matching here
    if 'NEW_PATTERN' in pql_upper:
        return self._translate_new_pattern(pql_clean)
```

---

## Troubleshooting

### Agent 1: Connection Failed
- Verify `CELONIS_URL` and `CELONIS_API_TOKEN` in `.env`
- Check Knowledge Model ID exists
- Ensure PyCelonis installed: `pip install pycelonis`

### Agent 2: Translation Issues
- Check `data/raw/extracted_kpis.json` exists
- Review unsupported PQL patterns in logs
- Add custom patterns to translator

### PythonAnywhere Upload Failed
- Verify API token in `update_api.py`
- Check internet connection
- Upload manually via PythonAnywhere Files tab

### Power BI Connection Failed
- Verify URL: `https://r01arora.pythonanywhere.com/table`
- Check web app is running (green icon in PythonAnywhere Web tab)
- Try accessing URL in browser first

---

## Requirements

```
flask
flask-cors
pycelonis
pydantic
requests
tqdm
```

Install: `pip install -r requirements.txt`

---

## Files Generated

| File | Location | Description |
|------|----------|-------------|
| `extracted_kpis.json` | `data/raw/` | Raw extraction from Celonis |
| `translated_kpis_sql.json` | `data/processed/` | PQL translated to SQL |
| `translated_kpis_sql.json` | `src/api/` | Copy for local API testing |
| `translated_kpis_sql.json` | PythonAnywhere | Production API data |

---
