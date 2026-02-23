#!/usr/bin/env python3
"""
Extract from Celonis (if possible) + Convert to SQL
Handles missing PyCelonis gracefully
"""
import subprocess
import sys
import json
from pathlib import Path

def check_pycelonis():
    """Check if PyCelonis is installed."""
    try:
        import pycelonis
        return True
    except ImportError:
        return False

def run_agent1():
    """Try to run Agent 1 extraction."""
    print("\n" + "="*60)
    print("STEP 1: Extracting from Celonis")
    print("="*60)
    
    if not check_pycelonis():
        print("[!] PyCelonis not installed - cannot extract from Celonis")
        return False
    
    result = subprocess.run(
        "python -m src.agent1.main",
        shell=True,
        capture_output=True,
        text=True,
        encoding='utf-8',
        errors='ignore'
    )
    
    if result.returncode == 0:
        print("[OK] Extraction successful")
        return True
    else:
        print("[!] Extraction failed")
        if result.stderr:
            print(result.stderr[-300:])
        return False

def use_existing_data():
    """Use existing extracted data."""
    kpis_file = Path("data/raw/extracted_kpis.json")
    
    if not kpis_file.exists():
        print("[!] No existing data found")
        return False
    
    with open(kpis_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    print(f"[OK] Using existing data: {len(data)} KPIs")
    return True

def run_translator():
    """Run the demo translator."""
    print("\n" + "="*60)
    print("STEP 2: Translating PQL to SQL")
    print("="*60)
    
    result = subprocess.run(
        "python src/agent2/demo_translator.py",
        shell=True,
        encoding='utf-8'
    )
    
    return result.returncode == 0

def show_results():
    """Show final results."""
    print("\n" + "="*60)
    print("RESULTS")
    print("="*60)
    
    # Check output files
    files = {
        "Resolved KPIs (JSON)": "data/processed/demo_resolved_kpis.json",
        "Power BI CSV": "data/processed/demo_measures_powerbi.csv",
    }
    
    for name, path in files.items():
        p = Path(path)
        if p.exists():
            size = p.stat().st_size
            print(f"[OK] {name}: {path} ({size} bytes)")
        else:
            print(f"[!] {name}: NOT FOUND")
    
    # Load and show KPI count
    kpi_file = Path("data/processed/demo_resolved_kpis.json")
    if kpi_file.exists():
        with open(kpi_file, 'r', encoding='utf-8') as f:
            kpis = json.load(f)
        valid = sum(1 for k in kpis if k.get('is_valid'))
        print(f"\nTotal KPIs: {len(kpis)}")
        print(f"Valid SQL: {valid}")
        print(f"Failed: {len(kpis) - valid}")

def main():
    print("""
    ============================================================
       EXTRACT & CONVERT: Celonis PQL to SQL
    ============================================================
    """)
    
    # Step 1: Try to extract, fallback to existing data
    extracted = run_agent1()
    
    if not extracted:
        print("\n[!] Using fallback: existing extracted data")
        if not use_existing_data():
            print("[!] No data available. Cannot proceed.")
            print("\nOptions:")
            print("  1. Install PyCelonis: pip install pycelonis")
            print("  2. Or provide extracted_kpis.json in data/raw/")
            return
    
    # Step 2: Translate
    if not run_translator():
        print("\n[!] Translation failed")
        return
    
    # Show results
    show_results()
    
    print("\n" + "="*60)
    print("DONE!")
    print("="*60)
    print("\nOutput files:")
    print("  - data/processed/demo_resolved_kpis.json")
    print("  - data/processed/demo_measures_powerbi.csv")

if __name__ == "__main__":
    main()
