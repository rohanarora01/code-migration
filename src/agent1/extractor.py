"""
Agent 1: Celonis Extractor
Extracts KPIs from Knowledge Models and Transformations from Data Models.
"""
import json
import re
from typing import List, Dict, Set, Optional, Any
from datetime import datetime
from pathlib import Path

from src.agent1.models import CelonisKPI, CelonisTransformation, ExtractionResult


class CelonisExtractor:
    """Extracts data from Celonis using PyCelonis API."""
    
    def __init__(self, connector):
        self.connector = connector
        self.kpi_pattern = re.compile(r'KPI\(["\']([^"\']+)["\']\)')
        
    def extract_from_knowledge_model(self, km_id: str) -> ExtractionResult:
        """
        Extract all KPIs and attributes from a Knowledge Model.
        Searches across all spaces and packages to find the KM.
        
        Args:
            km_id: Knowledge Model ID
            
        Returns:
            ExtractionResult with all KPIs
        """
        result = ExtractionResult()
        
        try:
            # Try to find KM across all spaces
            km = self._find_knowledge_model(km_id)
            
            if not km:
                result.errors.append(f"Knowledge Model {km_id} not found in any space/package")
                return result
            
            # Extract KPIs from all records
            records = self._get_km_records(km)
            
            for record in records:
                record_id = self._get_record_id(record)
                
                # Get all KPIs from this record
                kpis = self._extract_kpis_from_record(record, km_id, record_id)
                for kpi in kpis:
                    result.add_kpi(kpi)
                    
        except Exception as e:
            result.errors.append(f"Failed to extract from KM {km_id}: {str(e)}")
            
        return result
    
    def _find_knowledge_model(self, km_id: str):
        """Search for Knowledge Model across all spaces."""
        try:
            # Get all spaces
            studio = self.connector._celonis.studio
            spaces = studio.spaces
            
            for space in spaces:
                try:
                    # Get packages in this space
                    packages = space.packages if hasattr(space, 'packages') else []
                    
                    for package in packages:
                        try:
                            # Get KMs in this package
                            kms = package.knowledge_models if hasattr(package, 'knowledge_models') else []
                            
                            for km in kms:
                                if getattr(km, 'id', None) == km_id or str(km) == km_id:
                                    return km
                        except:
                            continue
                except:
                    continue
                    
        except Exception as e:
            print(f"Error searching for KM: {e}")
            
        return None
    
    def _get_km_records(self, km) -> List[Any]:
        """Get all records from a Knowledge Model."""
        try:
            if hasattr(km, 'records'):
                return km.records
            elif hasattr(km, 'get_records'):
                return km.get_records()
        except:
            pass
        return []
    
    def _get_record_id(self, record) -> str:
        """Get ID from a record."""
        if hasattr(record, 'id'):
            return record.id
        elif hasattr(record, 'name'):
            return record.name
        return "unknown_record"
    
    def _extract_kpis_from_record(self, record, km_id: str, record_id: str) -> List[CelonisKPI]:
        """Extract KPIs from a single record."""
        kpis = []
        
        try:
            # Get all attributes/KPIs from record
            attributes = []
            if hasattr(record, 'get_attributes'):
                attributes = record.get_attributes()
            elif hasattr(record, 'attributes'):
                attributes = record.attributes
            elif hasattr(record, 'kpis'):
                attributes = record.kpis
                
            for attr in attributes:
                try:
                    kpi = self._parse_attribute(attr, km_id, record_id)
                    if kpi:
                        kpis.append(kpi)
                except Exception as e:
                    print(f"  Warning: Failed to extract attribute: {e}")
                    continue
                    
        except Exception as e:
            print(f"  Warning: Failed to get attributes from record {record_id}: {e}")
            
        return kpis
    
    def _parse_attribute(self, attr, km_id: str, record_id: str) -> Optional[CelonisKPI]:
        """Parse a single attribute into a CelonisKPI."""
        # Extract PQL formula
        pql = ""
        if hasattr(attr, 'pql_formula'):
            pql = attr.pql_formula
        elif hasattr(attr, 'formula'):
            pql = attr.formula
        elif hasattr(attr, 'pqlFormula'):
            pql = attr.pqlFormula
        elif isinstance(attr, dict):
            pql = attr.get('pqlFormula', attr.get('formula', ''))
        
        # Get name
        name = ""
        if hasattr(attr, 'name'):
            name = attr.name
        elif isinstance(attr, dict):
            name = attr.get('name', 'Unnamed')
        
        # Get ID
        attr_id = ""
        if hasattr(attr, 'id'):
            attr_id = attr.id
        elif isinstance(attr, dict):
            attr_id = attr.get('id', '')
        else:
            attr_id = f"kpi_{name.replace(' ', '_')}"
        
        # Get type
        attr_type = "KPI"
        if hasattr(attr, 'attribute_type'):
            attr_type = attr.attribute_type
        elif isinstance(attr, dict):
            attr_type = attr.get('attribute_type', 'KPI')
        
        # Get description
        description = ""
        if hasattr(attr, 'description'):
            description = attr.description
        elif isinstance(attr, dict):
            description = attr.get('description', '')
        
        # Build metadata
        raw_metadata = {}
        if hasattr(attr, '__dict__'):
            raw_metadata = attr.__dict__
        elif isinstance(attr, dict):
            raw_metadata = attr
        
        # Add KM info to metadata
        raw_metadata['km_metadata'] = {
            'km_id': km_id,
            'record_id': record_id
        }
        
        # Try to find referenced tables
        referenced_tables = self._extract_table_references(pql)
        raw_metadata['referenced_tables'] = referenced_tables
        
        return CelonisKPI(
            kpi_id=attr_id,
            name=name,
            pql_formula=pql,
            description=description,
            record_id=record_id,
            attribute_type=attr_type,
            raw_metadata=raw_metadata
        )
    
    def _extract_table_references(self, pql: str) -> List[str]:
        """Extract table names from PQL formula."""
        tables = set()
        # Pattern: "TABLE"."COLUMN"
        pattern = r'"([^"]+)"\."[^"]+"'
        matches = re.findall(pattern, pql)
        tables.update(matches)
        return list(tables)
    
    def extract_from_data_model(self, dm_id: str, existing_result: Optional[ExtractionResult] = None) -> ExtractionResult:
        """
        Extract SQL transformations from a Data Model.
        
        Args:
            dm_id: Data Model ID
            existing_result: Optional existing result to append to
            
        Returns:
            ExtractionResult with transformations
        """
        result = existing_result or ExtractionResult()
        
        try:
            # Get Data Model from pools
            dm = self.connector.get_data_model_from_pools(dm_id)
            
            if not dm:
                result.errors.append(f"Data Model {dm_id} not found in any pool")
                return result
            
            # Get transformations
            transformations = self._extract_transformations_from_dm(dm, dm_id)
            for trans in transformations:
                result.add_transformation(trans)
                
        except Exception as e:
            result.errors.append(f"Failed to extract from DM {dm_id}: {str(e)}")
            
        return result
    
    def _extract_transformations_from_dm(self, dm, dm_id: str) -> List[CelonisTransformation]:
        """Extract SQL transformations from Data Model."""
        transformations = []
        
        try:
            # Get data model SQL
            sql_script = ""
            if hasattr(dm, 'get_sql_script'):
                sql_script = dm.get_sql_script()
            elif hasattr(dm, 'sql_script'):
                sql_script = dm.sql_script
            elif isinstance(dm, dict):
                sql_script = dm.get('sql_script', '')
            
            if sql_script:
                # Parse individual transformations from SQL script
                trans_list = self._parse_sql_transformations(sql_script, dm_id)
                transformations.extend(trans_list)
                
        except Exception as e:
            print(f"  Warning: Failed to get SQL script: {e}")
            
        return transformations
    
    def _parse_sql_transformations(self, sql_script: str, dm_id: str) -> List[CelonisTransformation]:
        """Parse SQL script into individual transformations."""
        transformations = []
        
        # Split by common SQL separators
        statements = re.split(r';\s*(?=CREATE|INSERT|UPDATE|MERGE)', sql_script, flags=re.IGNORECASE)
        
        for i, stmt in enumerate(statements):
            stmt = stmt.strip()
            if not stmt:
                continue
                
            # Determine transformation type
            trans_type = "SQL"
            if re.match(r'^CREATE\s+TABLE', stmt, re.IGNORECASE):
                trans_type = "CREATE_TABLE"
            elif re.match(r'^INSERT', stmt, re.IGNORECASE):
                trans_type = "INSERT"
            elif re.match(r'^UPDATE', stmt, re.IGNORECASE):
                trans_type = "UPDATE"
            elif re.match(r'^MERGE', stmt, re.IGNORECASE):
                trans_type = "MERGE"
            
            # Extract target table name
            target_table = ""
            if trans_type == "CREATE_TABLE":
                match = re.search(r'CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?["\']?([^"\'\s(]+)', stmt, re.IGNORECASE)
                if match:
                    target_table = match.group(1)
            elif trans_type == "INSERT":
                match = re.search(r'INTO\s+["\']?([^"\'\s(]+)', stmt, re.IGNORECASE)
                if match:
                    target_table = match.group(1)
            
            trans = CelonisTransformation(
                transformation_id=f"trans_{dm_id}_{i}",
                transformation_name=f"Transformation {i+1}" if not target_table else f"{target_table}_{i+1}",
                target_table=target_table,
                sql_code=stmt,
                description=f"Auto-extracted from Data Model {dm_id}",
                transformation_type=trans_type,
                data_model_id=dm_id,
                raw_metadata={'source_statement': stmt[:200]}
            )
            transformations.append(trans)
            
        return transformations
    
    def get_lineage_report(self) -> Dict[str, Any]:
        """Generate transformation lineage report."""
        return {
            'extracted_at': datetime.now().isoformat(),
            'has_lineage': True,
            'note': 'Lineage extracted from Celonis Data Model'
        }


class JSONExtractor:
    """Extract from existing JSON files (for testing without API)."""
    
    def __init__(self, json_file: str):
        with open(json_file, 'r', encoding='utf-8') as f:
            self.data = json.load(f)
    
    def extract(self) -> List[Dict]:
        """Extract KPI data from JSON."""
        return self.data


def save_extraction_results(result: ExtractionResult, output_dir: str = "data/raw"):
    """Save extraction results to files."""
    output_path = Path(output_dir)
    output_path.mkdir(parents=True, exist_ok=True)
    
    # Save KPIs
    kpis_file = output_path / "extracted_kpis.json"
    with open(kpis_file, 'w', encoding='utf-8') as f:
        json.dump([kpi.model_dump() for kpi in result.kpis], f, indent=2)
    print(f"  Saved {len(result.kpis)} KPIs to {kpis_file}")
    
    # Save transformations
    if result.transformations:
        trans_file = output_path / "extracted_transformations.json"
        with open(trans_file, 'w', encoding='utf-8') as f:
            json.dump([t.model_dump() for t in result.transformations], f, indent=2)
        print(f"  Saved {len(result.transformations)} transformations to {trans_file}")
    
    # Save data model SQL
    if result.transformations:
        sql_file = output_path / "data_model_sql.json"
        sql_content = ";\n\n".join([t.sql_code for t in result.transformations])
        with open(sql_file, 'w', encoding='utf-8') as f:
            json.dump({
                'sql_script': sql_content,
                'tables': list(set(t.target_table for t in result.transformations if t.target_table)),
                'data_model_id': result.transformations[0].data_model_id if result.transformations else ''
            }, f, indent=2)
        print(f"  Saved SQL script to {sql_file}")
    
    return {
        'kpis': str(kpis_file),
        'transformations': str(output_path / "extracted_transformations.json") if result.transformations else None,
        'sql': str(sql_file) if result.transformations else None
    }
