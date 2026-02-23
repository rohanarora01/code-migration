"""
Main entry point for Agent 1.
Run this file to execute the extraction.
"""
import sys
from pathlib import Path
from datetime import datetime
from collections import defaultdict  # ADD THIS IMPORT

# Add project root to path
project_root = Path(__file__).parent.parent.parent
sys.path.insert(0, str(project_root))

from config.settings import get_settings
from src.agent1.extractor import CelonisExtractor
from src.agent1.connectors import CelonisConnector
from src.agent1.models import ExtractionResult
from src.utils.logger import get_logger
from src.utils.file_handler import FileHandler


def print_banner():
    """Print startup banner."""
    print("""
    ============================================================
                AGENT 1: CELONIS EXTRACTOR
                                                              
      Extracts PQL formulas & SQL Transformations             
    ============================================================
    """)


def print_results(result: ExtractionResult, output_files: dict):
    """Print extraction summary."""
    print("\n" + "=" * 60)
    print("EXTRACTION COMPLETE")
    print("=" * 60)
    print(f"Duration:        {result.duration_seconds:.2f} seconds")
    print(f"Total Items:     {result.total_count}")
    print(f"  - KPIs:        {len(result.kpis)}")
    print(f"  - Transformations: {len(result.transformations)}")
    print(f"By Type:         {result.by_type}")
    print("-" * 60)
    print("Output Files:")
    for name, path in output_files.items():
        print(f"  {name}: {path}")
    print("=" * 60)


def main():
    """Main execution function with enhanced output."""
    print_banner()
    
    # Load configuration - THIS WAS MISSING
    try:
        settings = get_settings()
        logger = get_logger(
            "agent1",
            log_dir=settings.log_dir,
            level=settings.log_level
        )
        logger.info("Configuration loaded successfully")
    except Exception as e:
        print(f"[ERROR] Configuration error: {e}")
        print("\nCreate a .env file with:")
        print("CELONIS_URL=https://your-team.celonis.cloud")
        print("CELONIS_API_TOKEN=your-token")
        print("KNOWLEDGE_MODEL_ID=your-km-id")
        print("DATA_MODEL_ID=your-dm-id")
        sys.exit(1)
    
    # Initialize connector - THIS WAS MISSING
    try:
        connector = CelonisConnector(
            settings.celonis_url,
            settings.celonis_api_token
        )
        
        # Test connection
        logger.info("Testing Celonis connection...")
        if not connector.test_connection():
            raise ConnectionError("Failed to connect to Celonis")
        logger.info("[OK] Connection successful")
        
    except Exception as e:
        logger.error(f"Connection failed: {e}")
        print(f"\n[ERROR] Cannot connect to Celonis: {e}")
        print("Check your CELONIS_URL and CELONIS_API_TOKEN")
        sys.exit(1)
    
    # Run extraction
    extractor = CelonisExtractor(connector)
    file_handler = FileHandler(settings.output_dir)
    
    result = ExtractionResult()
    
    try:
        # Extract KPIs from Knowledge Model
        if settings.knowledge_model_id:
            logger.info(f"Extracting from Knowledge Model: {settings.knowledge_model_id}")
            km_result = extractor.extract_from_knowledge_model(settings.knowledge_model_id)
            result.kpis.extend(km_result.kpis)
            result.total_count += km_result.total_count
            for k, v in km_result.by_type.items():
                result.by_type[k] = result.by_type.get(k, 0) + v
            for k, v in km_result.by_record.items():
                result.by_record[k] = result.by_record.get(k, 0) + v
            result.errors.extend(km_result.errors)
        
        # Extract Transformations from Data Model
        if settings.data_model_id:
            logger.info(f"Extracting from Data Model: {settings.data_model_id}")
            result = extractor.extract_from_data_model(settings.data_model_id, existing_result=result)
            
            # Get lineage report
            lineage = extractor.get_lineage_report()
            result.finalize(lineage_report=lineage)
        else:
            result.finalize()
        
    except Exception as e:
        logger.error(f"Extraction failed: {e}")
        raise

    # Save results with enhanced output
    try:
        output_files = {}
        
        # 1. Save KPIs JSON
        if result.kpis:
            kpi_dicts = [kpi.model_dump() for kpi in result.kpis]
            json_path = file_handler.save_json(kpi_dicts, "extracted_kpis.json")
            output_files["KPIs"] = json_path
        
        # 2. Save Transformations JSON
        if result.transformations:
            trans_dicts = [t.model_dump() for t in result.transformations]
            trans_json_path = file_handler.save_json(trans_dicts, "extracted_transformations.json")
            output_files["Transformations"] = trans_json_path
        
        # 3. Save Data Model Schema (for Agent 2)
        if result.data_model_schemas:
            # Transform tables to match Agent 2 expected format
            transformed_tables = []
            for table in result.data_model_schemas[0].tables:
                transformed_columns = []
                for col in table.get('columns', []):
                    transformed_columns.append({
                        'name': col.get('name', ''),
                        'data_type': col.get('type', col.get('data_type', 'Unknown')),
                        'is_key': col.get('is_key', col.get('isKey', False))
                    })
                
                transformed_tables.append({
                    'table_name': table.get('name', table.get('table_name', 'Unknown')),
                    'sql_definition': table.get('sql_definition', f"-- Table: {table.get('name', 'Unknown')}"),
                    'source_query': table.get('source_query', ''),
                    'columns': transformed_columns,
                    'source_tables': table.get('source_tables', [])
                })
            
            # Save as data_model_sql.json for Agent 2 compatibility
            schema_data = {
                "data_model_id": result.data_model_schemas[0].data_model_id,
                "data_model_name": result.data_model_schemas[0].data_model_name,
                "tables": transformed_tables,
                "relationships": [r.model_dump() for r in result.data_model_schemas[0].relationships],
                "extracted_at": datetime.now().isoformat(),
                "transformations_count": len(result.transformations)
            }
            schema_path = file_handler.save_json(schema_data, "data_model_sql.json")
            output_files["Data Model Schema"] = schema_path
        
        # Simple console output
        print(f"✓ Saved {len(result.kpis)} KPIs → extracted_kpis.json")
        print(f"✓ Saved {len(result.transformations)} Transformations → extracted_transformations.json")
        if result.data_model_schemas:
            print(f"✓ Saved Data Model Schema → data_model_sql.json")
        
    except Exception as e:
        logger.error(f"Failed to save results: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()