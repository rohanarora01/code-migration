#!/usr/bin/env python3
"""
Convert existing transformations to JSON format
"""
import json
import re
from pathlib import Path
import pandas as pd

def extract_tables_from_sql(sql_text):
    """Extract table names from SQL."""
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

def main():
    input_file = Path("data/raw/extracted_transformations.json")
    output_csv = Path("data/processed/transformations_export.csv")
    output_json = Path("data/processed/transformations.json")
    
    print("Converting transformations to CSV and JSON...")
    
    with open(input_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    # Handle both list and dict formats
    if isinstance(data, dict) and 'transformations' in data:
        transformations = data['transformations']
    elif isinstance(data, list):
        transformations = data
    else:
        transformations = []
    
    print(f"Loaded {len(transformations)} transformations")
    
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
    output_csv.parent.mkdir(parents=True, exist_ok=True)
    df = pd.DataFrame(formatted)
    df.to_csv(output_csv, index=False, encoding='utf-8')
    print(f"[OK] Saved CSV: {output_csv}")
    
    # Save JSON (similar format to KPIs)
    json_output = {
        "metadata": {
            "source": "Celonis Data Pool",
            "total_transformations": len(formatted),
            "extraction_time": pd.Timestamp.now().isoformat()
        },
        "transformations": transformations
    }
    
    with open(output_json, 'w', encoding='utf-8') as f:
        json.dump(json_output, f, indent=2)
    print(f"[OK] Saved JSON: {output_json}")
    
    print("\nDone!")
    print(f"  CSV: {len(df)} rows")
    print(f"  JSON: {len(transformations)} transformations")

if __name__ == "__main__":
    main()
