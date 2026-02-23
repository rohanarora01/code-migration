# Troubleshooting Guide

## Overview

This guide helps you resolve common issues with the Celonis Migration Tool.

## Quick Diagnostics

Run the diagnostic script to check your setup:

```bash
python debug_connection.py
```

---

## Installation Issues

### Issue: PyCelonis Installation Fails

**Symptoms**:
```
ERROR: Could not find a version that satisfies the requirement pycelonis
```

**Causes**:
- No access to Celonis private PyPI
- Network restrictions

**Solutions**:

1. **Verify requirements.txt**
   Ensure this line exists:
   ```
   --extra-index-url=https://pypi.celonis.cloud/
   ```

2. **Manual Installation**
   ```bash
   pip install --extra-index-url=https://pypi.celonis.cloud/ pycelonis
   ```

3. **Contact Celonis Support**
   If you don't have access to the private PyPI, contact your Celonis representative.

---

### Issue: Virtual Environment Not Activating

**Symptoms**:
```
'venv\Scripts\activate' is not recognized
```

**Solutions**:

**Windows (PowerShell)**:
```powershell
# Check execution policy
Get-ExecutionPolicy

# Set policy (if needed, requires admin)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Activate
.\venv\Scripts\Activate.ps1
```

**Windows (CMD)**:
```cmd
venv\Scripts\activate.bat
```

**Linux/Mac**:
```bash
source venv/bin/activate
```

---

### Issue: Import Errors

**Symptoms**:
```
ModuleNotFoundError: No module named 'src'
```

**Causes**:
- Running from wrong directory
- Missing `__init__.py` files
- PYTHONPATH not set

**Solutions**:

1. **Run from Project Root**
   ```bash
   cd c:\Users\Abcom\Desktop\celonis-migration
   python -m src.main --run-all
   ```

2. **Check Directory Structure**
   Ensure `src/__init__.py` exists.

3. **Set PYTHONPATH (if needed)**
   ```bash
   # Windows
   set PYTHONPATH=%PYTHONPATH%;c:\Users\Abcom\Desktop\celonis-migration
   
   # Linux/Mac
   export PYTHONPATH=$PYTHONPATH:/path/to/celonis-migration
   ```

---

## Connection Issues

### Issue: Cannot Connect to Celonis

**Symptoms**:
```
❌ Cannot connect to Celonis: Authentication failed
```

**Diagnostic Steps**:

1. **Verify .env Configuration**
   ```env
   CELONIS_URL=https://your-team.celonis.cloud
   CELONIS_API_TOKEN=your-token
   CELONIS_KEY_TYPE=USER_KEY
   ```

2. **Test Connection**
   ```bash
   python debug_connection.py
   ```

3. **Check URL Format**
   - Must start with `https://`
   - Must contain `.celonis.cloud` or `.celonis.eu`
   - No trailing slash

4. **Verify API Token**
   - Token should not be expired
   - Generate new token from Celonis Studio
   - Ensure correct key type (USER_KEY vs APP_KEY)

**Solutions**:

**Generate New API Token**:
1. Log in to Celonis Studio
2. Click Profile (top right)
3. Select **Edit Profile**
4. Scroll to **API Keys**
5. Click **Create API Key**
6. Copy the token immediately (won't be shown again)

**Check Network**:
- Ensure firewall allows connections to `*.celonis.cloud`
- Test with curl:
  ```bash
  curl -I https://your-team.celonis.cloud
  ```

---

### Issue: Knowledge Model Not Found

**Symptoms**:
```
❌ Missing Knowledge Model ID!
```

**Solutions**:

1. **Find Knowledge Model ID**
   ```bash
   python debug_connection.py
   ```
   This lists all available Knowledge Models.

2. **Get from Celonis Studio**
   - Open Analysis in Studio
   - Navigate to Knowledge Model
   - ID is in the URL: `/knowledge-model/<ID>`

3. **Use Analysis ID Instead**
   If no Knowledge Model, use Analysis ID:
   ```env
   ANALYSIS_ID=your-analysis-id
   ```

---

## Translation Issues

### Issue: Translation Produces Invalid DAX

**Symptoms**:
```
⚠️  5 measures marked as invalid
```

**Causes**:
- SQL syntax in DAX (CASE/WHEN/THEN/END)
- Unsupported PQL functions
- Invalid column references

**Solutions**:

1. **Check Translation Output**
   ```bash
   # View translated measures
   type data\processed\translated_kpis.json
   ```

2. **Review Invalid Measures**
   Look for `is_valid: false` in the output.

3. **Fix SQL Syntax**
   Invalid:
   ```dax
   CASE WHEN condition THEN value END
   ```
   Valid:
   ```dax
   IF(condition, value, BLANK())
   ```

4. **Use Groq LLM**
   Enable LLM fallback for better translations:
   ```env
   GROQ_API_KEY=your-groq-key
   ```

---

### Issue: Translation Always Uses FALLBACK

**Symptoms**:
```
By Method: {'FALLBACK': 50}
```

**Causes**:
- PQL patterns not recognized
- Translator not matching formulas

**Solutions**:

1. **Review PQL Patterns**
   Check `src/agent2/translator.py` for supported patterns.

2. **Add Custom Pattern**
   Edit translator to add new pattern:
   ```python
   # In translate_pql_to_dax()
   if 'CUSTOM_PATTERN' in pql_upper:
       return self._translate_custom(pql_formula)
   ```

3. **Enable Debug Logging**
   ```env
   LOG_LEVEL=DEBUG
   ```
   Check logs for translation attempts.

---

### Issue: Groq API Errors

**Symptoms**:
```
Groq API error: 401 Unauthorized
```

**Solutions**:

1. **Verify API Key**
   ```env
   GROQ_API_KEY=gsk_your_key_here
   ```

2. **Check Quota**
   Visit https://console.groq.com/ to check usage.

3. **Disable LLM (Fallback Only)**
   Remove or comment out `GROQ_API_KEY` to use rule-based only.

---

## Deployment Issues

### Issue: Tabular Editor Not Found

**Symptoms**:
```
❌ Tabular Editor not in External Tools
```

**Solutions**:

1. **Use Bundled Version**
   ```bash
   TabularEditor\TabularEditor.exe
   ```

2. **Install Tabular Editor**
   Download from: https://github.com/TabularEditor/TabularEditor/releases

3. **Manual Deployment**
   Use Method 2: Copy DAX manually from `data/output/celonis_measures.dax`

---

### Issue: "Table Not Found" in Tabular Editor

**Symptoms**:
```
Error: Table 'Celonis_Measures' not found
```

**Solutions**:

1. **Create Table First**
   - Power BI: Home → Enter Data → type "Data" → Load
   - Rename to: `Celonis_Measures`

2. **Check Spelling**
   - Must be exactly: `Celonis_Measures`
   - Case-sensitive

3. **Save Before Script**
   - Save Power BI file before running script
   - Ensure table exists in saved model

---

### Issue: DAX Syntax Errors After Deployment

**Symptoms**:
- Red squiggly lines under measures
- Error: "The syntax for '...' is incorrect"

**Solutions**:

1. **Check Column References**
   Ensure table and column names match your data model:
   ```dax
   -- Generated
   COUNT([MARD].[MATNR])
   
   -- Should be (if table is 'MARD' and column is 'MATNR')
   COUNT('MARD'[MATNR])
   ```

2. **Fix SQL in DAX**
   SQL-style syntax won't work:
   ```dax
   -- Invalid
   COUNT(CASE WHEN [Value] > 0 THEN [ID] END)
   
   -- Valid
   CALCULATE(COUNT([ID]), [Value] > 0)
   ```

3. **Regenerate with Fixes**
   Edit `data/processed/translated_kpis.json` and fix DAX, then:
   ```bash
   python -m src.main --deploy-only
   ```

---

### Issue: Measures Not Visible in Power BI

**Symptoms**:
- Measures deployed but not in Fields pane
- Measures exist but don't show values

**Solutions**:

1. **Refresh Power BI**
   - Save Power BI file
   - Close and reopen

2. **Check Table Name**
   - Measures are in `Celonis_Measures` table
   - Expand the correct table in Fields pane

3. **Check Calculation Group**
   - Some measures might be hidden
   - View → Show Hidden

4. **Verify in Tabular Editor**
   - Open Tabular Editor
   - Check measures exist under `Celonis_Measures`

---

## API Server Issues

### Issue: Port Already in Use

**Symptoms**:
```
OSError: [WinError 10048] Address already in use
```

**Solutions**:

1. **Use Different Port**
   ```bash
   set PORT=5001
   python src/api/main.py
   ```

2. **Kill Existing Process**
   ```bash
   # Find process using port 5000
   netstat -ano | findstr :5000
   
   # Kill process (replace PID)
   taskkill /PID <PID> /F
   ```

---

### Issue: CORS Errors

**Symptoms**:
```
Access to fetch at '...' has been blocked by CORS policy
```

**Solutions**:

1. **Update CORS Settings**
   Edit `src/api/main.py`:
   ```python
   CORS(app, resources={
       r"/*": {
           "origins": ["https://your-domain.com", "http://localhost:3000"]
       }
   })
   ```

2. **Allow All Origins (Development Only)**
   ```python
   CORS(app)
   ```

---

### Issue: API Returns 500 Error

**Symptoms**:
```json
{
  "error": "Internal Server Error"
}
```

**Solutions**:

1. **Check Logs**
   ```bash
   type logs\api.log
   ```

2. **Verify Data File**
   ```bash
   # Check if data file exists
   dir data\processed\translated_kpis_sql.json
   ```

3. **Regenerate Data**
   ```bash
   python -m src.main --translate-only
   ```

---

## Performance Issues

### Issue: Extraction is Very Slow

**Causes**:
- Large number of KPIs
- Network latency
- Rate limiting

**Solutions**:

1. **Check KPI Count**
   ```bash
   python src/agent1/main.py
   # Note the total count
   ```

2. **Use Batch Processing**
   Extraction is already batched. For very large datasets, consider filtering by type.

3. **Check Network**
   - Test connection speed to Celonis
   - Consider running during off-peak hours

---

### Issue: Translation Takes Too Long

**Causes**:
- LLM API delays
- Many complex formulas

**Solutions**:

1. **Disable LLM**
   Use rule-based only (faster):
   ```bash
   # Remove or don't set GROQ_API_KEY
   ```

2. **Batch Size**
   Modify `translator.py` to process in smaller batches.

---

## Data Issues

### Issue: Missing KPIs in Output

**Symptoms**:
- Expected 50 KPIs, got 30

**Causes**:
- Filtering by type
- Extraction errors
- Empty formulas

**Solutions**:

1. **Check Extraction Log**
   ```bash
   type logs\agent1.log
   ```

2. **Verify in Celonis**
   - Check Knowledge Model has the KPIs
   - Ensure KPIs have formulas defined

3. **Check Filter Logic**
   Review `extractor.py` for any filtering.

---

### Issue: Corrupted JSON Output

**Symptoms**:
```
JSONDecodeError: Expecting ',' delimiter
```

**Solutions**:

1. **Delete and Regenerate**
   ```bash
   del data\raw\extracted_kpis.json
   python src/agent1/main.py
   ```

2. **Validate JSON**
   ```bash
   python -m json.tool data\raw\extracted_kpis.json
   ```

---

## Getting Help

### Before Asking for Help

1. **Run Diagnostics**
   ```bash
   python debug_connection.py
   ```

2. **Check Logs**
   ```bash
   dir logs\
   type logs\agent1.log
   type logs\agent2.log
   ```

3. **Gather Information**
   - Python version: `python --version`
   - Error message (full traceback)
   - .env configuration (redact sensitive info)

### Reporting Issues

When reporting an issue, include:

1. **Environment**
   - OS: Windows 10/11, Linux, macOS
   - Python version
   - Tool version

2. **Configuration** (sanitized)
   ```env
   CELONIS_URL=https://***.celonis.cloud
   KNOWLEDGE_MODEL_ID=***
   # (remove tokens)
   ```

3. **Error Message**
   Full traceback or error output

4. **Steps to Reproduce**
   Commands run leading to the error

5. **Logs**
   Relevant log entries from `logs/` directory

---

## Quick Fixes

### Reset Everything

```bash
# Clean all generated data
del data\raw\*.json
del data\processed\*.json
del data\output\*

# Clean logs
del logs\*.log

# Re-run full pipeline
python -m src.main --run-all
```

### Start Fresh

```bash
# Remove virtual environment
rmdir /s venv

# Recreate
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

---

## Common Error Messages Reference

| Error | Meaning | Solution |
|-------|---------|----------|
| `ModuleNotFoundError` | Missing Python package | `pip install -r requirements.txt` |
| `Authentication failed` | Invalid Celonis credentials | Check `.env` file, regenerate token |
| `Connection timeout` | Network issue | Check internet, firewall |
| `JSONDecodeError` | Corrupted data file | Delete and regenerate |
| `KeyError` | Missing expected field | Check source data structure |
| `Permission denied` | File access issue | Run as administrator or check permissions |
| `Address already in use` | Port occupied | Change port or kill process |
| `Table not found` | Missing Power BI table | Create `Celonis_Measures` table |

---

## FAQ

**Q: Can I use this without Celonis access?**
A: No, Agent 1 requires valid Celonis API credentials.

**Q: Do I need Groq API?**
A: No, rule-based translation works without it. Groq improves accuracy for complex formulas.

**Q: Can I translate PQL to something other than DAX?**
A: Agent 2 supports T-SQL output. Modify translator for other languages.

**Q: Is my data secure?**
A: Yes. All processing is local. Only Celonis API is called for extraction.

**Q: Can I schedule this to run automatically?**
A: Yes, use Windows Task Scheduler or cron jobs to run `run_all.py`.
