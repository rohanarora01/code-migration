# Deployment Guide

## Overview

This guide covers deploying the Celonis Migration Tool and deploying translated measures to Power BI.

## Table of Contents

1. [Tool Deployment](#tool-deployment)
2. [Power BI Deployment](#power-bi-deployment)
3. [API Server Deployment](#api-server-deployment)

---

## Tool Deployment

### Local Machine

#### Prerequisites

- Python 3.9 or higher
- pip package manager
- Git (optional)

#### Step-by-Step Installation

1. **Clone or Extract the Tool**

```bash
# If using git
git clone <repository-url>
cd celonis-migration

# If using zip
# Extract to c:\Users\Abcom\Desktop\celonis-migration
cd c:\Users\Abcom\Desktop\celonis-migration
```

2. **Create Virtual Environment**

```bash
# Windows
python -m venv venv
venv\Scripts\activate

# Linux/Mac
python3 -m venv venv
source venv/bin/activate
```

3. **Install Dependencies**

```bash
pip install -r requirements.txt
```

**Note**: If PyCelonis installation fails, ensure you have access to the Celonis private PyPI.

4. **Configure Environment**

```bash
# Windows
copy .env.example .env

# Linux/Mac
cp .env.example .env
```

Edit `.env` with your credentials:

```env
CELONIS_URL=https://your-team.celonis.cloud
CELONIS_API_TOKEN=your-api-token
KNOWLEDGE_MODEL_ID=your-knowledge-model-id
GROQ_API_KEY=your-groq-key  # Optional
```

5. **Verify Installation**

```bash
python debug_connection.py
```

6. **Run the Pipeline**

```bash
python -m src.main --run-all
```

---

## Power BI Deployment

After running the pipeline, deployment files are generated in `data/output/`.

### Method 1: Tabular Editor (Recommended)

This method provides one-click deployment of all measures.

#### Prerequisites

- Power BI Desktop (installed)
- Tabular Editor (bundled in `TabularEditor/` folder)

#### Steps

1. **Open Power BI Desktop**

2. **Create a Dummy Table**
   - Go to **Home** → **Enter Data**
   - Type anything in the table (e.g., "Data")
   - Click **Load**

3. **Rename the Table**
   - In the Fields pane, right-click the table
   - Select **Rename**
   - Type: `Celonis_Measures`
   - Press Enter

4. **Open Tabular Editor**
   - Go to **External Tools** → **Tabular Editor**
   - If Tabular Editor doesn't appear, use the bundled version:
     ```bash
     # Run Tabular Editor directly
     TabularEditor\TabularEditor.exe
     ```

5. **Run the Deployment Script**
   - In Tabular Editor, go to **Advanced** → **Advanced Scripting**
   - Open the file: `data/output/deploy_measures.cs`
   - Copy all content (Ctrl+A, Ctrl+C)
   - Paste into the Advanced Scripting window (Ctrl+V)
   - Click **RUN** button (or press F5)

6. **Verify Deployment**
   - Check the Measures folder in Tabular Editor
   - You should see all your Celonis KPIs as measures
   - Check that DAX formulas look correct

7. **Save and Return to Power BI**
   - Press Ctrl+S to save
   - Close Tabular Editor
   - Return to Power BI Desktop
   - The measures are now available in your model!

#### Video Walkthrough

```
Power BI Desktop
    │
    ▼
Home → Enter Data
    │
    ▼
Type "Data" → Load
    │
    ▼
Rename table → "Celonis_Measures"
    │
    ▼
External Tools → Tabular Editor
    │
    ▼
Advanced → Advanced Scripting
    │
    ▼
Open deploy_measures.cs → Copy → Paste
    │
    ▼
Click RUN → Ctrl+S → Close
    │
    ▼
Back in Power BI → Measures available!
```

---

### Method 2: Manual DAX Copy

Use this method if you prefer manual control or have issues with Tabular Editor.

#### Steps

1. **Open the DAX File**
   - Navigate to `data/output/celonis_measures.dax`
   - Open in any text editor

2. **Copy Measures One by One**
   - Each measure has this format:
     ```dax
     Measure Name = 
     DAX FORMULA HERE
     ```

3. **Create Measures in Power BI**
   - In Power BI, go to **Modeling** → **New Measure**
   - Copy the measure name and formula from the file
   - Paste into the formula bar
   - Press Enter
   - Repeat for each measure

#### Example

From `celonis_measures.dax`:
```dax
Active Stocks = 
COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END)
```

In Power BI:
1. Click **New Measure**
2. Formula bar: `Active Stocks = COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END)`
3. Press Enter

---

### Method 3: TMSL JSON (Power BI Premium/SSAS)

For Power BI Premium workspaces or SQL Server Analysis Services.

#### Prerequisites

- Power BI Premium workspace
- XMLA endpoint access
- SQL Server Management Studio (SSMS) or similar tool

#### Steps

1. **Open TMSL File**
   - Navigate to `data/output/celonis_measures_tmsl.json`

2. **Connect to XMLA Endpoint**
   - Open SSMS
   - Connect to your Power BI workspace XMLA endpoint
   - Format: `powerbi://api.powerbi.com/v1.0/myorg/WorkspaceName`

3. **Deploy TMSL**
   - Right-click database → **New Query** → **XMLA**
   - Open `celonis_measures_tmsl.json`
   - Copy content
   - Paste into query window
   - Execute (F5)

---

## API Server Deployment

Deploy the translation API to a server for remote access.

### Local Development Server

```bash
python src/api/main.py
```

Access at: `http://localhost:5000`

### Production Deployment Options

#### Option 1: Windows Server (IIS)

1. **Install Required Software**
   - Python 3.9+
   - IIS with CGI/FastCGI
   - wfastcgi

2. **Configure IIS**
   ```bash
   pip install wfastcgi
   wfastcgi-enable
   ```

3. **Create web.config**
   ```xml
   <?xml version="1.0" encoding="utf-8"?>
   <configuration>
     <system.webServer>
       <handlers>
         <add name="PythonHandler" 
              path="*" 
              verb="*" 
              modules="FastCgiModule" 
              scriptProcessor="C:\Python39\python.exe|C:\Python39\Lib\site-packages\wfastcgi.py"
              resourceType="Unspecified" />
       </handlers>
     </system.webServer>
   </configuration>
   ```

#### Option 2: Docker Container

1. **Create Dockerfile**
   ```dockerfile
   FROM python:3.9-slim
   
   WORKDIR /app
   
   COPY requirements.txt .
   RUN pip install --no-cache-dir -r requirements.txt
   
   COPY . .
   
   EXPOSE 5000
   
   ENV FLASK_APP=src/api/main.py
   ENV FLASK_ENV=production
   
   CMD ["python", "src/api/main.py"]
   ```

2. **Build and Run**
   ```bash
   docker build -t celonis-migration-api .
   docker run -p 5000:5000 --env-file .env celonis-migration-api
   ```

#### Option 3: Cloud Platforms

##### PythonAnywhere

1. Upload code to PythonAnywhere
2. Create virtual environment
3. Install requirements
4. Configure WSGI:
   ```python
   import sys
   path = '/home/username/celonis-migration'
   if path not in sys.path:
       sys.path.append(path)
   
   from src.api.main import app as application
   ```

##### Heroku

1. **Create Procfile**
   ```
   web: gunicorn src.api.main:app
   ```

2. **Deploy**
   ```bash
   heroku create your-app-name
   git push heroku main
   ```

##### Azure App Service

1. **Create startup.txt**
   ```
   gunicorn --bind=0.0.0.0 --timeout 600 src.api.main:app
   ```

2. **Deploy via Azure CLI**
   ```bash
   az webapp up --sku F1 --name your-app-name
   ```

---

## Post-Deployment Verification

### Verify in Power BI

1. **Check Measures List**
   - Open Fields pane
   - Expand `Celonis_Measures` table
   - Verify all measures are present

2. **Test a Measure**
   - Create a new visual
   - Add a measure to the visual
   - Check that values display correctly

3. **Check DAX Syntax**
   - Go to **Modeling** → **New Measure**
   - Copy DAX from any existing measure
   - Verify no syntax errors

### Verify API (if deployed)

```bash
# Health check
curl https://your-api-url/health

# Test translation
curl -X POST https://your-api-url/translate \
  -H "Content-Type: application/json" \
  -d '{"pql": "COUNT(\"table\".\"col\")"}'
```

---

## Troubleshooting

### Tabular Editor Issues

**Issue**: Tabular Editor not appearing in External Tools
**Solution**: 
- Use the bundled version: `TabularEditor\TabularEditor.exe`
- Or download from: https://tabulareditor.com/

**Issue**: "Table not found" error
**Solution**: 
- Ensure table is named exactly `Celonis_Measures`
- Check spelling and case sensitivity

**Issue**: Script execution fails
**Solution**:
- Check DAX syntax in `celonis_measures.dax`
- Review error message in Tabular Editor
- Try deploying measures one by one manually

### Power BI Issues

**Issue**: Measures not showing
**Solution**:
- Save and refresh Power BI
- Check that table `Celonis_Measures` exists
- Verify measures are in the correct table

**Issue**: DAX errors
**Solution**:
- Check column references match your data model
- Verify table names are correct
- Review `DEPLOYMENT_GUIDE.md` in `data/output/`

### API Server Issues

**Issue**: Connection refused
**Solution**:
- Check firewall settings
- Verify port 5000 is open
- Check if service is running

**Issue**: CORS errors
**Solution**:
- Update CORS settings in `src/api/main.py`
- Add your domain to allowed origins

---

## Security Best Practices

1. **Environment Variables**
   - Never commit `.env` file
   - Use different keys for production
   - Rotate API tokens regularly

2. **API Authentication**
   - Always set `RAPIDAPI_KEY` in production
   - Use HTTPS for API endpoints
   - Implement rate limiting

3. **Access Control**
   - Limit who can access the API
   - Use VPN or private network
   - Log all API access

---

## Maintenance

### Regular Tasks

1. **Update Dependencies**
   ```bash
   pip install --upgrade -r requirements.txt
   ```

2. **Backup Configuration**
   - Keep `.env` file backed up
   - Store API keys securely

3. **Monitor Logs**
   - Check `logs/` directory regularly
   - Set up log rotation

4. **Update Celonis API Token**
   - Tokens expire periodically
   - Generate new token from Celonis Studio
   - Update `.env` file

---

## Rollback Plan

If deployment fails:

1. **Restore from Backup**
   - Keep backup of previous Power BI file
   - Revert to last known good state

2. **Regenerate Deployment Files**
   ```bash
   python -m src.main --deploy-only
   ```

3. **Manual Removal**
   - Delete measures from Power BI
   - Re-run Tabular Editor script
   - Or re-import from backup
