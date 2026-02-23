# Celonis to Power BI - Web Application

Professional web interface for extracting and transforming Celonis data.

## Features

- **One-Click Extraction**: Extract KPIs (PQL→SQL) and Transformations
- **Real-time Progress**: Watch the extraction progress with live updates
- **File Downloads**: Download JSON and CSV files directly from the browser
- **Power BI Integration**: Step-by-step guide to connect to Power BI

## Quick Start

### 1. Start the Web Server

```bash
python start_webapp.py
```

This will:
- Start Flask server on http://localhost:5000
- Open browser automatically
- Show the web interface

### 2. Use the Web Interface

1. **Click "Extract & Transform Data"**
   - Extracts KPIs (PQL → SQL translation)
   - Extracts Transformations from Data Pool
   - Shows real-time progress

2. **Download Files**
   - Click download buttons for each file
   - Get both JSON and CSV formats

3. **Connect to Power BI**
   - Follow the on-screen instructions
   - Import CSV files into Power BI

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Main web interface |
| `/api/status` | GET | Get extraction status |
| `/api/extract` | POST | Start extraction |
| `/api/files` | GET | List available files |
| `/api/download/<type>` | GET | Download specific file |
| `/api/preview/<type>` | GET | Preview file content |
| `/api/powerbi/connect` | GET | Power BI connection info |

## Output Files

After extraction, these files are generated:

### KPIs
- `data/processed/demo_resolved_kpis.json` - Full KPI data with SQL
- `data/processed/kpi_translations.csv` - CSV format for Power BI

### Transformations
- `data/processed/transformations.json` - Full transformation data
- `data/processed/transformations_export.csv` - CSV format for Power BI

## Architecture

```
Frontend (HTML/JS)
    ↓ HTTP/JSON
Backend (Flask)
    ↓ Subprocess
Extraction Scripts
    ↓ Files
Output (JSON/CSV)
```

## Troubleshooting

**Server won't start**
- Check if port 5000 is already in use
- Make sure Flask is installed: `pip install flask`

**Extraction fails**
- Check if data files exist in `data/raw/`
- Ensure `demo_translator.py` and `convert_trans_to_json.py` are present

**Files not showing**
- Check if extraction completed successfully
- Look at browser console for JavaScript errors

## Next Steps

1. Run the web app: `python start_webapp.py`
2. Click "Extract & Transform Data"
3. Download the CSV files
4. Open Power BI and import
5. Build your dashboards!
