#!/usr/bin/env python3
"""
Agent 2: PowerBI Integration Engine
Processes Agent 1 outputs: PQL KPIs + Data Model SQL
"""
import sys
import json
import csv
import os
from pathlib import Path
from datetime import datetime
from typing import Dict, List, Any

# Add project root to path when running as script
if __name__ == "__main__":
    project_root = Path(__file__).parent.parent.parent
    sys.path.insert(0, str(project_root))
    from src.agent2.translator import PQLtoSQLTranslator
    from src.agent2.models import (
        DAXMeasure, DataModelSchema, DataModelTable, 
        DataModelColumn, PowerBIPackage, TranslationResult
    )
else:
    # Relative imports when imported as module
    from .translator import PQLtoSQLTranslator
    from .models import (
        DAXMeasure, DataModelSchema, DataModelTable, 
        DataModelColumn, PowerBIPackage, TranslationResult
    )


def print_banner():
    """Print startup banner."""
    print("""
    ============================================================
       AGENT 2: POWERBI INTEGRATION ENGINE
                                                              
       Input:  Agent 1 -> PQL KPIs + Data Model SQL
       Output: PowerBI-ready Measures + Semantic Model
    ============================================================
    """)


class PowerBIIntegrationEngine:
    """
    Main engine that processes Agent 1 outputs and prepares PowerBI assets.
    """

    def __init__(self):
        self.translator = PQLtoSQLTranslator()
        self.output_dir = Path("data/processed")
        self.output_dir.mkdir(parents=True, exist_ok=True)
        self.raw_dir = Path("data/raw")

    def load_agent1_outputs(self) -> Dict[str, Any]:
        """Load KPIs, Data Model, and Transformations from Agent 1."""
        inputs = {}

        # Load KPIs with PQL
        kpi_path = self.raw_dir / "extracted_kpis.json"
        if kpi_path.exists():
            with open(kpi_path) as f:
                inputs['kpis'] = json.load(f)
            print(f"[OK] Loaded {len(inputs['kpis'])} KPIs from Agent 1")
        else:
            raise FileNotFoundError(f"[FAIL] KPI file not found: {kpi_path}")

        # Load Data Model SQL
        model_path = self.raw_dir / "data_model_sql.json"
        if model_path.exists():
            with open(model_path) as f:
                inputs['data_model'] = json.load(f)
            print(f"[OK] Loaded data model from Agent 1")
        else:
            print("[WARN] No data model SQL found, running KPI-only mode")
            inputs['data_model'] = None
        
        # Load Transformations (NEW)
        trans_path = self.raw_dir / "extracted_transformations.json"
        if trans_path.exists():
            with open(trans_path) as f:
                inputs['transformations'] = json.load(f)
            print(f"[OK] Loaded {len(inputs['transformations'])} transformations from Agent 1")
        else:
            print("[WARN] No transformations found")
            inputs['transformations'] = []
            inputs['data_model'] = None

        return inputs

    def process_kpis(self, kpis: List[Dict]) -> List[Dict]:
        """Translate all PQL KPIs to SQL."""
        results = []
        print(f"\n[WORKING] Translating {len(kpis)} KPIs from PQL to SQL...")

        for i, kpi in enumerate(kpis, 1):
            result = self.translator.translate(
                pql_formula=kpi.get('pql_formula', ''),
                kpi_id=kpi.get('kpi_id', ''),
                kpi_name=kpi.get('name', kpi.get('kpi_name', ''))
            )
            results.append(result)

            if i % 10 == 0 or i == len(kpis):
                print(f"   Progress: {i}/{len(kpis)} ({result['translation_method']})")

        return results

    def process_data_model(self, data_model: Dict) -> Dict[str, Any]:
        """Process Agent 1's SQL data model for PowerBI."""
        if not data_model:
            return {"tables": [], "relationships": []}

        print("\n[WORKING] Processing Data Model for PowerBI...")

        processed = self.translator.process_data_model(data_model)

        print(f"   [OK] Processed {len(processed['tables'])} tables")
        print(f"   [OK] Detected {len(processed['relationships'])} relationships")

        return processed

    def generate_powerbi_package(
        self, 
        kpis_sql: List[Dict], 
        data_model: Dict[str, Any],
        transformations: List[Dict] = None
    ) -> PowerBIPackage:
        """Create the final PowerBI-ready package."""
        print("\n[WORKING] Generating PowerBI Integration Package...")

        # Convert KPIs to PowerBI measures
        measures = []
        for kpi in kpis_sql:
            if kpi.get('is_valid'):
                measures.append({
                    "name": kpi['kpi_name'],
                    "expression": kpi.get('dax_expression', kpi['sql_code']),
                    "formatString": kpi.get('format_string', 'General'),
                    "description": f"Translated from PQL: {kpi['original_pql'][:100]}...",
                    "displayFolder": "KPIs"
                })

        # Build semantic model
        semantic_model = {
            "tables": data_model.get('tables', []),
            "relationships": data_model.get('relationships', []),
            "measures": measures
        }

        # Prepare transformations for output
        transformations = transformations or []
        processed_transformations = []
        for t in transformations:
            processed_transformations.append({
                "transformation_id": t.get('transformation_id', ''),
                "transformation_name": t.get('transformation_name', ''),
                "transformation_type": t.get('transformation_type', ''),
                "source_table": t.get('source_table', ''),
                "target_table": t.get('target_table', ''),
                "sql_code": t.get('sql_code', ''),
                "description": t.get('description', '')
            })
        
        package = PowerBIPackage(
            metadata={
                "generated_at": datetime.now().isoformat(),
                "version": "2.0",
                "source": "Agent 2 - PowerBI Integration Engine",
                "agent1_kpis_count": len(kpis_sql),
                "agent1_tables_count": len(data_model.get('tables', [])),
                "agent1_transformations_count": len(transformations)
            },
            connection={
                "type": "DirectQuery",
                "server": "${DB_SERVER}",
                "database": "${DB_NAME}",
                "authentication": "ServicePrincipal",
                "instructions": "Set DB_SERVER and DB_NAME environment variables"
            },
            semantic_model=semantic_model,
            kpi_definitions=[DAXMeasure(**k) for k in kpis_sql],
            data_model=DataModelSchema(**data_model) if data_model else DataModelSchema(),
            transformations=processed_transformations,
            import_instructions={
                "method": "TMSL or CSV",
                "description": "Use SQL Server Management Studio or PowerBI Desktop",
                "steps": [
                    "1. Set environment variables: DB_SERVER, DB_NAME",
                    "2. Run API: python main(1).py",
                    "3. Open PowerBI Desktop → Get Data → SQL Server",
                    "4. Import measures from CSV or use TMSL script"
                ]
            }
        )

        return package

    def save_outputs(self, package: PowerBIPackage) -> Dict[str, Path]:
        """Save all outputs for PowerBI consumption."""
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        paths = {}

        # 1. Full package (JSON API response) - FIXED: Also save as _latest
        package_path = self.output_dir / f"powerbi_package_{timestamp}.json"
        with open(package_path, 'w') as f:
            json.dump(package.model_dump(), f, indent=2, default=str)
        paths['package'] = package_path
        print(f"   [SAVED] PowerBI Package: {package_path}")
        
        # FIXED: Also save as _latest for easy access
        latest_path = self.output_dir / "powerbi_package_latest.json"
        with open(latest_path, 'w') as f:
            json.dump(package.model_dump(), f, indent=2, default=str)
        paths['package_latest'] = latest_path
        print(f"   [SAVED] PowerBI Package (latest): {latest_path}")

        # 2. Flat KPIs for easy import
        flat_kpis = [{
            "kpi_id": k.kpi_id,
            "kpi_name": k.kpi_name,
            "original_pql": k.original_pql,
            "sql_code": k.sql_code,
            "dax_expression": k.dax_expression,
            "format_string": k.format_string,
            "is_valid": k.is_valid
        } for k in package.kpi_definitions]

        flat_path = self.output_dir / "translated_kpis_sql_flat.json"
        with open(flat_path, 'w') as f:
            json.dump(flat_kpis, f, indent=2)
        paths['flat_kpis'] = flat_path
        print(f"   [SAVED] Flat KPIs: {flat_path}")

        # 3. TMSL script for SSAS/PowerBI Premium
        tmsl = self.translator.generate_tmsl(flat_kpis, package.data_model.model_dump())
        tmsl_path = self.output_dir / f"model_{timestamp}.tmsl.json"
        with open(tmsl_path, 'w') as f:
            json.dump(tmsl, f, indent=2)
        paths['tmsl'] = tmsl_path
        print(f"   [SAVED] TMSL Script: {tmsl_path}")

        # 4. PowerBI Desktop measures CSV
        csv_path = self.output_dir / "measures_import.csv"
        with open(csv_path, 'w', newline='', encoding='utf-8') as f:
            writer = csv.writer(f)
            writer.writerow(['Table', 'Measure Name', 'DAX Expression', 'Format', 'Description'])
            for measure in package.semantic_model.get('measures', []):
                writer.writerow([
                    'Measures', 
                    measure['name'], 
                    measure['expression'], 
                    measure.get('formatString', 'General'),
                    measure.get('description', '')[:200]
                ])
        paths['csv'] = csv_path
        print(f"   [SAVED] Measures CSV: {csv_path}")
        
        # 5. Transformations SQL (NEW)
        if package.transformations:
            trans_path = self.output_dir / "processed_transformations.json"
            with open(trans_path, 'w') as f:
                json.dump(package.transformations, f, indent=2, default=str)
            paths['transformations'] = trans_path
            print(f"   [SAVED] Transformations: {trans_path}")
            
            # Also save as SQL script
            trans_sql_path = self.output_dir / f"transformations_{timestamp}.sql"
            with open(trans_sql_path, 'w') as f:
                f.write("-- Celonis Data Model Transformations\n")
                f.write(f"-- Generated: {datetime.now().isoformat()}\n")
                f.write(f"-- Total: {len(package.transformations)} transformations\n\n")
                for t in package.transformations:
                    f.write(f"-- ============================================\n")
                    f.write(f"-- Transformation: {t.get('transformation_name', 'Unnamed')}\n")
                    f.write(f"-- Type: {t.get('transformation_type', 'Unknown')}\n")
                    f.write(f"-- Source: {t.get('source_table', 'N/A')}\n")
                    f.write(f"-- Target: {t.get('target_table', 'N/A')}\n")
                    f.write(f"-- ============================================\n")
                    f.write(f"{t.get('sql_code', '-- No SQL')}\n\n")
            paths['transformations_sql'] = trans_sql_path
            print(f"   [SAVED] Transformations SQL: {trans_sql_path}")

        # 7. Data Model SQL only - FIXED: Save actual SQL script
        if package.data_model and package.data_model.tables:
            model_sql_path = self.output_dir / f"data_model_{timestamp}.sql"
            with open(model_sql_path, 'w') as f:
                f.write("-- PowerBI Data Model Views\n")
                f.write(f"-- Generated: {datetime.now().isoformat()}\n\n")
                for table in package.data_model.tables:
                    if hasattr(table, 'sql_definition') and table.sql_definition:
                        f.write(f"{table.sql_definition}\n\n")
                    else:
                        # Generate CREATE VIEW from source query
                        source = table.source_query if hasattr(table, 'source_query') else f"SELECT * FROM [{table.name}]"
                        f.write(f"CREATE VIEW [{table.name}] AS\n{source}\n\n")
            paths['model_sql'] = model_sql_path
            print(f"   [SAVED] Data Model SQL: {model_sql_path}")
            
            # FIXED: Also save as JSON for API
            model_json_path = self.output_dir / "data_model_sql.json"
            with open(model_json_path, 'w') as f:
                json.dump({
                    "tables": [t.model_dump() if hasattr(t, 'model_dump') else t for t in package.data_model.tables],
                    "relationships": package.data_model.relationships,
                    "sql_script": package.data_model.sql_script if hasattr(package.data_model, 'sql_script') else ""
                }, f, indent=2, default=str)
            paths['model_json'] = model_json_path
            print(f"   [SAVED] Data Model JSON: {model_json_path}")

        # 8. Summary report
        report_path = self.output_dir / f"summary_{timestamp}.txt"
        with open(report_path, 'w') as f:
            f.write("AGENT 2 EXECUTION SUMMARY\n")
            f.write("=" * 50 + "\n\n")
            f.write(f"Generated: {datetime.now().isoformat()}\n")
            f.write(f"KPIs Processed: {len(package.kpi_definitions)}\n")
            f.write(f"Valid KPIs: {sum(1 for k in package.kpi_definitions if k.is_valid)}\n")
            f.write(f"Tables: {len(package.data_model.tables)}\n")
            f.write(f"Relationships: {len(package.data_model.relationships)}\n")
            f.write(f"Transformations: {len(package.transformations)}\n")
            f.write(f"\nOutput Files:\n")
            for key, path in paths.items():
                f.write(f"  {key}: {path}\n")
        paths['report'] = report_path

        return paths

    def run(self):
        """Execute complete Agent 2 workflow."""
        print_banner()

        try:
            # Step 1: Load Agent 1 outputs
            inputs = self.load_agent1_outputs()

            # Step 2: Process KPIs
            kpis_sql = self.process_kpis(inputs['kpis'])

            # Step 3: Process Data Model
            data_model = self.process_data_model(inputs.get('data_model'))

            # Step 4: Generate PowerBI Package (with transformations)
            package = self.generate_powerbi_package(kpis_sql, data_model, inputs.get('transformations', []))

            # Step 5: Save all outputs
            paths = self.save_outputs(package)

            # Summary
            print("\n" + "=" * 60)
            print("[DONE] AGENT 2 COMPLETE - POWERBI READY")
            print("=" * 60)
            print(f"KPIs Translated:  {len(kpis_sql)}")
            print(f"Valid KPIs:       {sum(1 for k in kpis_sql if k.get('is_valid'))}")
            print(f"Transformations:  {len(package.transformations)}")
            print(f"Data Tables:      {len(data_model.get('tables', []))}")
            print(f"Relationships:    {len(data_model.get('relationships', []))}")
            print(f"Measures Ready:   {len(package.semantic_model.get('measures', []))}")
            print("-" * 60)
            print("OUTPUT FILES:")
            for key, path in paths.items():
                print(f"  • {key}: {path}")
            print("=" * 60)
            print("\nNEXT STEPS:")
            print("  1. Set DB_SERVER and DB_NAME environment variables")
            print("  2. Start API: python main(1).py")
            print("  3. Open PowerBI Desktop -> Get Data -> SQL Server")
            print("  4. Or use: PowerBI Premium → import TMSL script")
            print("=" * 60)

            return package

        except Exception as e:
            print(f"\n[ERROR] {e}")
            import traceback
            traceback.print_exc()
            sys.exit(1)


def main():
    engine = PowerBIIntegrationEngine()
    return engine.run()


if __name__ == "__main__":
    main()