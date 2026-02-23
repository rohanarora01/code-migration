# API Documentation

## Overview

The Celonis Migration Tool provides a Flask-based REST API for translation-as-a-service. This allows integration with other tools and platforms.

## Base URL

```
Local Development: http://localhost:5000
Production: https://your-domain.com
```

## Authentication

### API Key (Optional)

Set `RAPIDAPI_KEY` environment variable to enable authentication:

```bash
export RAPIDAPI_KEY=your-secret-key
```

Include key in requests:
```bash
curl -H "X-API-Key: your-secret-key" http://localhost:5000/translate
```

## Endpoints

### 1. Service Info

Get service information and available endpoints.

```http
GET /
```

**Response:**
```json
{
  "service": "PQL to SQL Translator API",
  "version": "1.0.0",
  "status": "running",
  "endpoints": [
    "/health",
    "/translate (POST)",
    "/kpis (GET)",
    "/table (GET)"
  ]
}
```

---

### 2. Health Check

Check service health status.

```http
GET /health
```

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2024-01-15T10:30:00"
}
```

**Status Codes:**
- `200 OK`: Service is healthy

---

### 3. Translate PQL to SQL

Translate a single PQL formula to T-SQL.

```http
POST /translate
Content-Type: application/json

{
  "pql": "string (required) - PQL formula to translate",
  "kpi_id": "string (optional) - KPI identifier",
  "kpi_name": "string (optional) - KPI name"
}
```

**Example Request:**
```bash
curl -X POST http://localhost:5000/translate \
  -H "Content-Type: application/json" \
  -d '{
    "pql": "COUNT(CASE WHEN \"MARD\".\"LABST\" > 0 THEN \"MARD\".\"MATNR\" END)",
    "kpi_id": "kpi_active_stocks",
    "kpi_name": "Active Stocks"
  }'
```

**Success Response (200):**
```json
{
  "kpi_id": "kpi_active_stocks",
  "kpi_name": "Active Stocks",
  "original_pql": "COUNT(CASE WHEN \"MARD\".\"LABST\" > 0 THEN \"MARD\".\"MATNR\" END)",
  "sql_code": "COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END)",
  "translated_at": "2024-01-15T10:30:00"
}
```

**Error Response (400):**
```json
{
  "error": "Missing 'pql' field in request body"
}
```

**Error Response (500):**
```json
{
  "error": "Translation error message",
  "original_pql": "COUNT(...)"
}
```

**Status Codes:**
- `200 OK`: Translation successful
- `400 Bad Request`: Missing or invalid parameters
- `401 Unauthorized`: Invalid or missing API key
- `500 Internal Server Error`: Translation failed

---

### 4. Get All KPIs

Retrieve all translated KPIs from the data file.

```http
GET /kpis
```

**Example Request:**
```bash
curl http://localhost:5000/kpis \
  -H "X-API-Key: your-secret-key"
```

**Success Response (200):**
```json
{
  "count": 25,
  "kpis": [
    {
      "kpi_id": "kpi_001",
      "kpi_name": "Active Stocks",
      "original_pql": "COUNT(CASE WHEN \"MARD\".\"LABST\" > 0 THEN \"MARD\".\"MATNR\" END)",
      "sql_code": "COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END)",
      "is_valid": true,
      "translated_at": "2024-01-15T10:30:00"
    }
  ],
  "source": "translated_kpis_sql.json"
}
```

**Sample Response (when no data file):**
```json
{
  "count": 1,
  "kpis": [
    {
      "kpi_id": "kpi_active_stocks",
      "kpi_name": "Active Stocks",
      "original_pql": "COUNT(CASE WHEN \"MARD\".\"LABST\" > 0 THEN \"MARD\".\"MATNR\" END)",
      "sql_code": "COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END)"
    }
  ],
  "source": "sample",
  "note": "Data file translated_kpis_sql.json not found. Upload your translated_kpis_sql.json file."
}
```

**Status Codes:**
- `200 OK`: Successfully retrieved KPIs
- `401 Unauthorized`: Invalid or missing API key
- `500 Internal Server Error`: Server error

---

### 5. Get Table Format

Get flat table format optimized for Power BI import.

```http
GET /table
```

**Example Request:**
```bash
curl http://localhost:5000/table \
  -H "X-API-Key: your-secret-key"
```

**Success Response (200):**
```json
{
  "count": 25,
  "data": [
    {
      "kpi_id": "kpi_001",
      "kpi_name": "Active Stocks",
      "original_pql": "COUNT(CASE WHEN \"MARD\".\"LABST\" > 0 THEN \"MARD\".\"MATNR\" END)",
      "sql_code": "COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END)",
      "is_valid": true,
      "translated_at": "2024-01-15T10:30:00"
    }
  ]
}
```

**Error Response (404):**
```json
{
  "error": "Data file translated_kpis_sql.json not found"
}
```

**Status Codes:**
- `200 OK`: Successfully retrieved data
- `401 Unauthorized`: Invalid or missing API key
- `404 Not Found`: Data file not found
- `500 Internal Server Error`: Server error

---

## Supported PQL Patterns

The API supports translation of the following PQL patterns:

### Aggregate Functions

| PQL Pattern | SQL Output |
|-------------|------------|
| `COUNT("table"."column")` | `COUNT([table].[column])` |
| `COUNT(DISTINCT "table"."column")` | `COUNT(DISTINCT [table].[column])` |
| `SUM("table"."column")` | `SUM([table].[column])` |
| `AVG("table"."column")` | `AVG([table].[column])` |

### Conditional Counts

| PQL Pattern | SQL Output |
|-------------|------------|
| `COUNT(CASE WHEN condition THEN "table"."column" END)` | `COUNT(CASE WHEN condition THEN [table].[column] END)` |
| `COUNT(DISTINCT CASE WHEN condition THEN "table"."column" END)` | `COUNT(DISTINCT CASE WHEN condition THEN [table].[column] END)` |

### KPI References

| PQL Pattern | SQL Output |
|-------------|------------|
| `KPI("KPI Name")` | `[KPI Name]` |
| `KPI("KPI") * 2` | `([KPI] * 2)` |
| `KPI("KPI1") + KPI("KPI2")` | `([KPI1] + [KPI2])` |

### Filters

| PQL Pattern | SQL Output |
|-------------|------------|
| `FILTER KPI("KPI") > 10` | `CASE WHEN [KPI] > 10 THEN 1 ELSE 0 END` |
| `FILTER BIND("T1", "T2"."col")` | `CASE WHEN [T2].[col] IS NOT NULL THEN 1 ELSE 0 END` |
| `FILTER "table"."col" IS NOT NULL` | `CASE WHEN [table].[col] IS NOT NULL THEN 1 ELSE 0 END` |

### Date Functions

| PQL Pattern | SQL Output |
|-------------|------------|
| `TODAY()` | `CAST(GETDATE() AS DATE)` |
| `DAY("table"."date_col")` | `DATEDIFF(day, [table].[date_col], GETDATE())` |
| `TO_DATE('2024-01-01', 'yyyy-mm-dd')` | `CONVERT(date, '2024-01-01')` |

### Advanced Patterns

| PQL Pattern | SQL Output |
|-------------|------------|
| `PU_SUM(DOMAIN_TABLE(col), expr)` | `SUM(expr) OVER (PARTITION BY col)` |
| `INDEX_ORDER(..., ASC/DESC)` | `RANK() OVER (ORDER BY ...)` |
| `COUNT(...) / COUNT(...)` | Ratio with NULLIF protection |

---

## Error Handling

All errors follow a consistent format:

```json
{
  "error": "Human-readable error message",
  "details": "Optional additional details"
}
```

### Common Error Codes

| Status | Error | Solution |
|--------|-------|----------|
| 400 | Missing 'pql' field | Include pql in request body |
| 401 | Invalid API key | Check X-API-Key header |
| 404 | Data file not found | Run Agent 2 to generate data |
| 500 | Translation failed | Check PQL syntax |

---

## Rate Limiting

Currently, no rate limiting is implemented. For production use, consider adding:

- Request throttling
- API key quotas
- IP-based limits

---

## SDK Examples

### Python

```python
import requests

API_URL = "http://localhost:5000"
API_KEY = "your-secret-key"

headers = {
    "Content-Type": "application/json",
    "X-API-Key": API_KEY
}

# Translate PQL to SQL
response = requests.post(
    f"{API_URL}/translate",
    headers=headers,
    json={
        "pql": 'COUNT(CASE WHEN "MARD"."LABST" > 0 THEN "MARD"."MATNR" END)',
        "kpi_id": "kpi_001",
        "kpi_name": "Active Stocks"
    }
)

result = response.json()
print(f"SQL: {result['sql_code']}")
```

### JavaScript/Node.js

```javascript
const axios = require('axios');

const API_URL = 'http://localhost:5000';
const API_KEY = 'your-secret-key';

async function translatePQL(pql, kpiId, kpiName) {
  const response = await axios.post(
    `${API_URL}/translate`,
    {
      pql: pql,
      kpi_id: kpiId,
      kpi_name: kpiName
    },
    {
      headers: {
        'Content-Type': 'application/json',
        'X-API-Key': API_KEY
      }
    }
  );
  return response.data;
}

// Usage
translatePQL(
  'COUNT(CASE WHEN "MARD"."LABST" > 0 THEN "MARD"."MATNR" END)',
  'kpi_001',
  'Active Stocks'
).then(result => console.log(result.sql_code));
```

### Power Query (Power BI)

```powerquery
let
    Source = Json.Document(Web.Contents(
        "http://localhost:5000/table",
        [Headers = [#"X-API-Key" = "your-secret-key"]]
    )),
    data = Source[data],
    Table = Table.FromRecords(data)
in
    Table
```

---

## Deployment

### Local Development

```bash
python src/api/main.py
# Server runs on http://localhost:5000
```

### Production Deployment

#### Using Gunicorn (Linux/Mac)

```bash
gunicorn -w 4 -b 0.0.0.0:5000 src.api.main:app
```

#### Using Waitress (Windows)

```bash
waitress-serve --host 0.0.0.0 --port 5000 src.api.main:app
```

#### Docker

```dockerfile
FROM python:3.9-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt

COPY . .

EXPOSE 5000

CMD ["python", "src/api/main.py"]
```

---

## Testing

### Using curl

```bash
# Health check
curl http://localhost:5000/health

# Translate
curl -X POST http://localhost:5000/translate \
  -H "Content-Type: application/json" \
  -d '{"pql": "COUNT(\"table\".\"col\")"}'

# Get all KPIs
curl http://localhost:5000/kpis
```

### Using Postman

1. Import the following collection:

```json
{
  "info": {
    "name": "Celonis Migration API",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/"
  },
  "item": [
    {
      "name": "Health Check",
      "request": {
        "method": "GET",
        "url": "http://localhost:5000/health"
      }
    },
    {
      "name": "Translate",
      "request": {
        "method": "POST",
        "url": "http://localhost:5000/translate",
        "header": [{"key": "Content-Type", "value": "application/json"}],
        "body": {
          "mode": "raw",
          "raw": "{\"pql\": \"COUNT(\\\"table\\\".\\\"col\\\")\"}"
        }
      }
    }
  ]
}
```
