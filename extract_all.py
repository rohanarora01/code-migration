#!/usr/bin/env python3
"""
UNIFIED: Extract BOTH KPIs (PQL→SQL) AND Transformations from Celonis
Outputs: kpi_translations.csv + transformations.csv
"""
import subprocess
import sys
import json
import os
import re
from pathlib import Path

# Celonis Configuration (from senior's code)
CELONIS_TEAM_URL = 'https://ofi-benelux-partner-sandbox.eu-1.celonis.cloud'
CELONIS_API_TOKEN = 'NjJmYTczM2EtMWY3My00MjBkLTk1ZDUtZWY4MGM2MjMwODQzOlBrcjFwd1VQK3NMczhGMUorRE1uNk9VOHlvZkhmVnQ5elNCdFRheGhHRG9v'
DATA_POOL_NAME = 'Outbound warehouse logistics'

OUTPUT_KPI_CSV = 'data/processed/kpi_translations.csv'
OUTPUT_TRANS_CSV = 'data/processed/transformations.csv'
OUTPUT_TRANS_JSON = 'data/processed/transformations.json'

def check_pycelonis():
    """Check if PyCelonis is installed."""
    try:
        import pycelonis
        return True
    except ImportError:
        return False

def run_kpi_extraction():
    """Extract KPIs and convert PQL to SQL."""
    print("\n" + "="*70)
    print("PART 1: KPI Extraction (PQL to SQL)")
    print("="*70)
    
    # Step 1: Try to extract from Celonis
    if check_pycelonis():
        print("[OK] PyCelonis found - attempting live extraction...")
        result = subprocess.run(
            "python -m src.agent1.main",
            shell=True,
            capture_output=True,
            text=True,
            encoding='utf-8',
            errors='ignore'
        )
        if result.returncode == 0:
            print("[OK] Live extraction successful")
        else:
            print("[!] Live extraction failed - using existing data")
    else:
        print("[!] PyCelonis not installed - using existing data")
    
    # Step 2: Translate PQL to SQL
    if not Path("data/raw/extracted_kpis.json").exists():
        print("[ERROR] No KPI data found!")
        return False
    
    print("[OK] Translating PQL to SQL...")
    result = subprocess.run(
        "python src/agent2/demo_translator.py",
        shell=True,
        capture_output=True,
        text=True,
        encoding='utf-8',
        errors='ignore'
    )
    
    if result.returncode == 0:
        print(f"[OK] KPI translations saved to: {OUTPUT_KPI_CSV}")
        return True
    else:
        print("[ERROR] KPI translation failed")
        return False

def extract_transformations():
    """Extract transformations from Celonis Data Pool (from senior's code)."""
    print("\n" + "="*70)
    print("PART 2: Transformation Extraction (Data Pool Jobs)")
    print("="*70)
    
    # Check for existing data first
    existing_file = Path("data/raw/extracted_transformations.json")
    if existing_file.exists():
        print("[OK] Using existing transformation data")
        return convert_existing_transformations(existing_file)
    
    if not check_pycelonis():
        print("[ERROR] PyCelonis not installed - cannot extract transformations")
        print("Install with: pip install pycelonis")
        return False
    
    try:
        from pycelonis import get_celonis
        import pandas as pd
        
        # 1. Connect to Celonis
        print("[OK] Connecting to Celonis...")
        celonis = get_celonis(
            base_url=CELONIS_TEAM_URL,
            api_token=CELONIS_API_TOKEN,
            key_type="USER_KEY",
            permissions=False
        )
        
        pool = celonis.data_integration.get_data_pools().find(DATA_POOL_NAME)
        if not pool:
            print(f"[ERROR] Data Pool '{DATA_POOL_NAME}' not found!")
            return False
        print(f"[OK] Connected to pool: {pool.name}")
        
        # 2. Get all jobs
        print("[OK] Fetching jobs...")
        jobs = pool.get_jobs()
        print(f"[OK] Found {len(jobs)} jobs")
        
        all_transformations = []
        
        for job in jobs:
            try:
                tasks = job.get_tasks()
                for task in tasks:
                    sql_content = ""
                    status = "Success"
                    
                    # Try different attribute names for SQL
                    try:
                        if hasattr(task, 'get_statement'):
                            sql_content = task.get_statement()
                        elif hasattr(task, 'statement'):
                            sql_content = task.statement
                        elif hasattr(task, 'query'):
                            sql_content = task.query
                    except Exception as e:
                        if "403" in str(e):
                            sql_content = "[[ HIDDEN BY CELONIS ]]"
                            status = "Locked Content"
                        else:
                            status = f"Error: {str(e)[:120]}"
                    
                    if sql_content is None:
                        sql_content = ""
                    
                    # Extract table names
                    tables = extract_tables_from_sql(sql_content)
                    
                    all_transformations.append({
                        'Job_Name': job.name,
                        'Task_Name': task.name,
                        'SQL_Code': sql_content.strip() if sql_content else "",
                        'SAP_Tables': tables,
                        'Status': status
                    })
                    
            except Exception as e:
                print(f"  [!] Error in job {job.name}: {e}")
        
        # 3. Save to CSV and JSON
        if all_transformations:
            Path(OUTPUT_TRANS_CSV).parent.mkdir(parents=True, exist_ok=True)
            
            # Save CSV
            df = pd.DataFrame(all_transformations)
            df.to_csv(OUTPUT_TRANS_CSV, index=False, encoding='utf-8')
            print(f"[OK] Saved CSV: {OUTPUT_TRANS_CSV} ({len(df)} rows)")
            
            # Save JSON (same format as KPIs)
            import json
            json_output = {
                "metadata": {
                    "source": "Celonis Data Pool",
                    "pool_name": DATA_POOL_NAME,
                    "total_transformations": len(all_transformations),
                    "extraction_time": pd.Timestamp.now().isoformat()
                },
                "transformations": all_transformations
            }
            with open(OUTPUT_TRANS_JSON, 'w', encoding='utf-8') as f:
                json.dump(json_output, f, indent=2)
            print(f"[OK] Saved JSON: {OUTPUT_TRANS_JSON}")
            
            print("\nPreview (first 3 rows):")
            print(df[['Job_Name', 'Task_Name', 'SAP_Tables']].head(3).to_string(index=False))
            return True
        else:
            print("[!] No transformations found")
            return False
            
    except Exception as e:
        print(f"[ERROR] Transformation extraction failed: {e}")
        return False

def convert_existing_transformations(json_file):
    """Convert existing transformations JSON to CSV and proper JSON format."""
    try:
        import pandas as pd
        import json
        
        with open(json_file, 'r', encoding='utf-8') as f:
            data = json.load(f)
        
        # Handle both list and dict formats
        if isinstance(data, dict) and 'transformations' in data:
            transformations = data['transformations']
        elif isinstance(data, list):
            transformations = data
        else:
            transformations = []
        
        # Format for output
        formatted = []
        for t in transformations:
            sql_code = t.get('sql_code', t.get('statement', ''))
            formatted.append({
                'Job_Name': t.get('data_model_id', 'Unknown'),
                'Task_Name': t.get('transformation_name', t.get('name', 'Unknown')),
                'SQL_Code': sql_code,
                'SAP_Tables': extract_tables_from_sql(sql_code),
                'Status': 'Success' if sql_code else 'No SQL'
            })
        
        # Save CSV
        Path(OUTPUT_TRANS_CSV).parent.mkdir(parents=True, exist_ok=True)
        df = pd.DataFrame(formatted)
        df.to_csv(OUTPUT_TRANS_CSV, index=False, encoding='utf-8')
        print(f"[OK] Saved CSV: {OUTPUT_TRANS_CSV} ({len(df)} rows)")
        
        # Save JSON
        json_output = {
            "metadata": {
                "source": "Celonis Data Pool (Existing Data)",
                "pool_name": DATA_POOL_NAME,
                "total_transformations": len(formatted),
                "extraction_time": pd.Timestamp.now().isoformat()
            },
            "transformations": transformations
        }
        with open(OUTPUT_TRANS_JSON, 'w', encoding='utf-8') as f:
            json.dump(json_output, f, indent=2)
        print(f"[OK] Saved JSON: {OUTPUT_TRANS_JSON}")
        
        return True
        
    except Exception as e:
        print(f"[ERROR] Failed to convert existing data: {e}")
        return False

def extract_tables_from_sql(sql_text):
    """Extract table names from SQL (from senior's code)."""
    if not sql_text or "[[ HIDDEN" in sql_text:
        return "N/A"
    
    pattern = r'(?i)(?:FROM|JOIN)\s+(?:["\[]?\w+["\]]?\.)?["\[]?([a-zA-Z0-9_]+)["\]]?'
    matches = re.findall(pattern, sql_text)
    
    keywords = {
        'SELECT', 'WHERE', 'ON', 'AND', 'OR', 'AS', 'LEFT', 'RIGHT',
        'INNER', 'OUTER', 'CROSS', 'LATERAL', 'GROUP', 'ORDER', 'BY'
    }
    unique_tables = sorted(set(m.upper() for m in matches if m.upper() not in keywords))
    return ", ".join(unique_tables) if unique_tables else "N/A"

def show_summary():
    """Show final summary of both extractions."""
    print("\n" + "="*70)
    print("EXTRACTION SUMMARY")
    print("="*70)
    
    # KPI Summary
    kpi_file = Path(OUTPUT_KPI_CSV)
    if kpi_file.exists():
        with open(kpi_file, 'r', encoding='utf-8') as f:
            import csv
            reader = csv.reader(f)
            headers = next(reader)
            count = sum(1 for _ in reader)
        print(f"\n[OK] KPIs: {count} extracted")
        print(f"   File: {OUTPUT_KPI_CSV}")
        print(f"   Columns: KPI_Name, Original_PQL, Generated_SQL, Status")
    
    # Transformation Summary
    trans_file = Path(OUTPUT_TRANS_CSV)
    trans_json = Path(OUTPUT_TRANS_JSON)
    if trans_file.exists():
        import pandas as pd
        df = pd.read_csv(trans_file)
        print(f"\n[OK] Transformations: {len(df)} extracted")
        print(f"   CSV:  {OUTPUT_TRANS_CSV}")
        print(f"   JSON: {OUTPUT_TRANS_JSON}")
        print(f"   Columns: Job_Name, Task_Name, SQL_Code, SAP_Tables, Status")
    
    print("\n" + "="*70)
    print("ALL DONE!")
    print("="*70)

def main():
    print("""
    ============================================================
       CELONIS UNIFIED EXTRACTION
       Part 1: KPIs (PQL to SQL)
       Part 2: Transformations (Data Pool Jobs)
    ============================================================
    """)
    
    # Part 1: KPIs
    kpi_success = run_kpi_extraction()
    
    # Part 2: Transformations
    trans_success = extract_transformations()
    
    # Summary
    show_summary()
    
    # Return appropriate exit code
    if kpi_success or trans_success:
        return 0
    else:
        return 1

if __name__ == "__main__":
    sys.exit(main())
