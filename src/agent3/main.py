#!/usr/bin/env python3
"""
Agent 3: Power BI Deployer - FINAL WORKING VERSION
No .pbit, no COM, just reliable Tabular Editor scripts.
"""
import sys
from pathlib import Path

project_root = Path(__file__).parent.parent.parent
sys.path.insert(0, str(project_root))

from src.agent3.deployer import PowerBIDeployer
import json


def main():
    print("""
    ╔══════════════════════════════════════════════════════════════╗
    ║           AGENT 3: POWER BI DEPLOYER                         ║
    ║                                                              ║
    ║  Generates Tabular Editor script for one-click deployment    ║
    ╚══════════════════════════════════════════════════════════════╝
    """)

    # Load translated KPIs
    input_path = Path("data/processed/translated_kpis.json")
    if not input_path.exists():
        print("❌ No translated KPIs found. Run Agent 2 first.")
        sys.exit(1)

    with open(input_path, 'r', encoding='utf-8') as f:
        measures = json.load(f)

    valid_measures = [m for m in measures if m.get('is_valid')]
    print(f"📥 Found {len(valid_measures)} valid measures")

    if not valid_measures:
        print("⚠️  No valid measures found.")
        sys.exit(1)

    # Generate deployment files
    print(f"\n{'='*60}")
    print("GENERATING DEPLOYMENT PACKAGE")
    print(f"{'='*60}")
    
    deployer = PowerBIDeployer()
    result = deployer.deploy(valid_measures)

    if not result.get('success'):
        print(f"❌ Failed: {result.get('error')}")
        sys.exit(1)

    # Print results
    print(f"\n✅ SUCCESS! Files created:")
    for file_type, file_path in result.get('files_created', {}).items():
        print(f"   📄 {file_type}: {file_path}")

    # Simple next steps
    print(f"\n{'='*60}")
    print("NEXT STEPS (2 Minutes)")
    print(f"{'='*60}")
    print("1. Open Power BI Desktop")
    print("2. Create table: Home → Enter Data → type 'Data' → Load")
    print("3. Rename table to: Celonis_Measures")
    print("4. External Tools → Tabular Editor")
    print("5. Advanced → Advanced Scripting")
    print(f"6. Open: {result['files_created']['tabular_editor_script']}")
    print("7. Copy content → Paste → Click RUN")
    print("8. Ctrl+S to save → Return to Power BI")
    print(f"\n📖 Full guide: {result['files_created']['guide']}")

    # Open folder
    import os
    import platform
    try:
        output_dir = Path("data/output")
        if platform.system() == 'Windows':
            os.startfile(output_dir.absolute())
    except:
        pass

    return 0


if __name__ == "__main__":
    sys.exit(main())