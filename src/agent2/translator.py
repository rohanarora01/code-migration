"""
Agent 2: PQL to SQL Translator + Data Model Processor
Handles PQL translation and prepares Agent 1 data model for PowerBI
"""
import re
import json
from datetime import datetime
from typing import Dict, List, Optional, Any
from pathlib import Path


class PQLtoSQLTranslator:
    """Translates PQL to T-SQL and processes data models for PowerBI."""

    def __init__(self, groq_api_key=None):
        self.results = []
        self.data_model = None

    def translate(self, pql_formula: str, **kwargs) -> Dict:
        """Translate single PQL formula to SQL."""
        kpi_id = kwargs.get('kpi_id', '')
        kpi_name = kwargs.get('kpi_name', '')

        try:
            sql_code = self._translate_to_sql(pql_formula, kpi_name)

            return {
                'kpi_id': kpi_id,
                'kpi_name': kpi_name,
                'original_pql': pql_formula,
                'sql_code': sql_code,
                'is_valid': self._validate_sql(sql_code),
                'translation_method': 'RULE',
                'translated_at': datetime.now().isoformat(),
                'dax_expression': self._sql_to_dax(sql_code),
                'format_string': self._detect_format(sql_code)
            }
        except Exception as e:
            return {
                'kpi_id': kpi_id,
                'kpi_name': kpi_name,
                'original_pql': pql_formula,
                'sql_code': f'-- ERROR: {str(e)}',
                'is_valid': False,
                'translation_method': 'ERROR',
                'error_message': str(e),
                'translated_at': datetime.now().isoformat()
            }

    def _translate_to_sql(self, pql: str, kpi_name: str = "") -> str:
        """Main translation logic with all PQL patterns."""
        pql_clean = pql.replace('\r\n', ' ').replace('\n', ' ').strip()
        pql_upper = pql_clean.upper()
        pql_clean = re.sub(r';\s*$', '', pql_clean)

        # 1. FILTER KPI with comparison
        if 'FILTER KPI' in pql_upper:
            match = re.search(r'FILTER\s+KPI\s*\(\s*"([^"]+)"\s*\)\s*(<=|>=|<|>|=)\s*(\d+)', pql_clean, re.IGNORECASE)
            if match:
                kpi_ref, operator, value = match.groups()
                return f"CASE WHEN [{kpi_ref}] {operator} {value} THEN 1 ELSE 0 END"

        # 2. FILTER with BIND
        if 'FILTER' in pql_upper and 'BIND' in pql_upper:
            bind_match = re.search(r'BIND\s*\(\s*"([^"]+)"\s*,\s*"([^"]+)"\."([^"]+)"\s*\)', pql_clean, re.IGNORECASE)
            if bind_match:
                table1, table2, col = bind_match.groups()
                return f"CASE WHEN [{table2}].[{col}] IS NOT NULL THEN 1 ELSE 0 END"

        # 3. FILTER IS NOT NULL
        if 'FILTER' in pql_upper and 'IS NOT NULL' in pql_upper:
            null_match = re.search(r'"([^"]+)"\."([^"]+)"\s+IS\s+NOT\s+NULL', pql_clean, re.IGNORECASE)
            if null_match:
                table, column = null_match.groups()
                return f"CASE WHEN [{table}].[{column}] IS NOT NULL THEN 1 ELSE 0 END"

        # 4. KPI arithmetic
        kpi_arith_pattern = r'KPI\s*\(\s*"([^"]+)"\s*\)\s*([*+/-])\s*(\d+)'
        match = re.search(kpi_arith_pattern, pql_clean, re.IGNORECASE)
        if match and not any(x in pql_upper for x in ['COUNT', 'SUM', 'AVG', 'CASE']):
            kpi_ref, operator, number = match.groups()
            return f"([{kpi_ref}] {operator} {number})"

        # 5. Simple KPI reference
        simple_kpi = r'^\s*KPI\s*\(\s*"([^"]+)"\s*\)\s*$'
        match = re.search(simple_kpi, pql_clean, re.IGNORECASE)
        if match:
            return f"[{match.group(1)}]"

        # 6. COUNT with offset
        count_offset_pattern = r'COUNT\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+"([^"]+)"\."([^"]+)"\s+END\s*\)\s*([+-])\s*(\d+)'
        match = re.search(count_offset_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if match:
            condition, target_table, target_col, operator, offset = match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"(COUNT(CASE WHEN {condition_sql} THEN [{target_table}].[{target_col}] END) {operator} {offset})"

        # 7. COUNT with multiplication
        count_mult_pattern = r'COUNT\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+"([^"]+)"\."([^"]+)"\s+END\s*\)\s*\*\s*(\d+)'
        match = re.search(count_mult_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if match:
            condition, target_table, target_col, multiplier = match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"(COUNT(CASE WHEN {condition_sql} THEN [{target_table}].[{target_col}] END) * {multiplier})"

        # 8. COUNT DISTINCT CASE
        distinct_case_pattern = r'COUNT\s*\(\s*DISTINCT\s+CASE\s+WHEN\s+(.+?)\s+THEN\s+"([^"]+)"\."([^"]+)"\s+END\s*\)'
        match = re.search(distinct_case_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if match:
            condition, table, column = match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"COUNT(DISTINCT CASE WHEN {condition_sql} THEN [{table}].[{column}] END)"

        # 9. COUNT ratio with division
        count_ratio_pattern = r'COUNT\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+"([^"]+)"\."([^"]+)"\s+END\s*\)\s*/\s*COUNT\s*\(\s*"([^"]+)"\."([^"]+)"\s*\)'
        match = re.search(count_ratio_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if match:
            condition, num_table, num_col, denom_table, denom_col = match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"CAST(COUNT(CASE WHEN {condition_sql} THEN [{num_table}].[{num_col}] END) AS FLOAT) / NULLIF(COUNT([{denom_table}].[{denom_col}]), 0)"

        # 10. Simple COUNT CASE
        simple_count_case = r'COUNT\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+"([^"]+)"\."([^"]+)"\s+END\s*\)'
        match = re.search(simple_count_case, pql_clean, re.IGNORECASE | re.DOTALL)
        if match:
            condition, target_table, target_col = match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"COUNT(CASE WHEN {condition_sql} THEN [{target_table}].[{target_col}] END)"

        # 11. COUNT DISTINCT
        distinct_pattern = r'COUNT\s*\(\s*DISTINCT\s+"([^"]+)"\."([^"]+)"\s*\)'
        match = re.search(distinct_pattern, pql_clean, re.IGNORECASE)
        if match:
            table, column = match.groups()
            return f"COUNT(DISTINCT [{table}].[{column}])"

        # 12. Simple COUNT
        simple_count = r'COUNT\s*\(\s*"([^"]+)"\."([^"]+)"\s*\)'
        match = re.search(simple_count, pql_clean, re.IGNORECASE)
        if match:
            table, column = match.groups()
            return f"COUNT([{table}].[{column}])"

        # 13. SUM with ratio
        sum_ratio_pattern = r'SUM\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+(\d+)\s+ELSE\s+0\s+END\s*\)\s*/\s*COUNT_TABLE\s*\(\s*"([^"]+)"\s*\)'
        match = re.search(sum_ratio_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if match:
            condition, value, table = match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"CAST(SUM(CASE WHEN {condition_sql} THEN {value} ELSE 0 END) AS FLOAT) / NULLIF(COUNT(*), 0)"

        # 14. SUM
        sum_pattern = r'SUM\s*\(\s*"([^"]+)"\."([^"]+)"\s*\)'
        match = re.search(sum_pattern, pql_clean, re.IGNORECASE)
        if match:
            table, column = match.groups()
            return f"SUM([{table}].[{column}])"

        # 15. AVG ratios
        avg_ratio_pattern = r'\(\s*AVG\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+(.+?)\s+ELSE\s+NULL\s+END\s*\)\s*\)\s*/\s*\(\s*AVG\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+(.+?)\s+ELSE\s+NULL\s+END\s*\)\s*\)\s*-\s*1'
        match = re.search(avg_ratio_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if match:
            num_condition, num_value, denom_condition, denom_value = match.groups()
            num_condition_sql = self._translate_condition(num_condition.strip())
            denom_condition_sql = self._translate_condition(denom_condition.strip())
            num_value_sql = self._translate_column_ref(num_value.strip())
            denom_value_sql = self._translate_column_ref(denom_value.strip())
            return f"((AVG(CASE WHEN {num_condition_sql} THEN {num_value_sql} END) / NULLIF(AVG(CASE WHEN {denom_condition_sql} THEN {denom_value_sql} END), 0)) - 1)"

        # 16. INDEX_ORDER with PU_SUM
        index_order_pattern = r'INDEX_ORDER\s*\(\s*PU_SUM\s*\(\s*DOMAIN_TABLE\s*\(([^)]+)\),\s*([^)]+)\s*\),\s*(ASC|DESC)\s*\)'
        match = re.search(index_order_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if match:
            domain_col, sum_col, order = match.groups()
            domain_col_sql = self._translate_column_ref(domain_col.strip())
            sum_col_sql = self._translate_column_ref(sum_col.strip())
            return f"RANK() OVER (ORDER BY SUM({sum_col_sql}) {order})"

        return self._fallback_translation(pql_clean)

    def _translate_condition(self, condition: str) -> str:
        """Translate PQL condition to SQL."""
        condition = re.sub(r'"([^"]+)"\."([^"]+)"', r'[\1].[\2]', condition)
        condition = re.sub(
            r'DAY\s*\(\s*\[([^\]]+)\]\.\[([^\]]+)\]\s*\)',
            r'DATEDIFF(day, [\1].[\2], GETDATE())',
            condition,
            flags=re.IGNORECASE
        )
        condition = re.sub(r'TODAY\s*\(\s*\)', 'CAST(GETDATE() AS DATE)', condition, flags=re.IGNORECASE)
        
        # TO_DATE conversion - CORRECTED
        condition = re.sub(
            r"TO_DATE\s*\(\s*['\"](\d{4}-\d{2}-\d{2})['\"]\s*,\s*FORMAT\s*\(\s*['\"]%Y-%m-%d['\"]\s*\)\s*\)",
            r"CONVERT(date, '\1')",
            condition,
            flags=re.IGNORECASE
        )
        
        condition = condition.replace('!=', '<>')
        return condition

    def _translate_column_ref(self, ref: str) -> str:
        """Translate column reference."""
        match = re.search(r'"([^"]+)"\."([^"]+)"', ref)
        if match:
            return f"[{match.group(1)}].[{match.group(2)}]"
        return ref

    def _fallback_translation(self, pql: str) -> str:
        """Fallback for unhandled patterns."""
        sql = pql
        sql = re.sub(r'"([^"]+)"\."([^"]+)"', r'[\1].[\2]', sql)
        sql = re.sub(r'TODAY\s*\(\s*\)', 'CAST(GETDATE() AS DATE)', sql, flags=re.IGNORECASE)
        
        # TO_DATE fallback - CORRECTED
        sql = re.sub(
            r"TO_DATE\s*\(\s*['\"](\d{4}-\d{2}-\d{2})['\"]\s*,\s*[^)]+\)",
            r"CONVERT(date, '\1')",
            sql,
            flags=re.IGNORECASE
        )
        return sql

    def _validate_sql(self, sql: str) -> bool:
        """Validate generated SQL."""
        if not sql or sql.startswith('--'):
            return False
        if sql.count('(') != sql.count(')'):
            return False
        unconverted = ['KPI(', 'BIND(', 'COUNT_TABLE(', 'INDEX_ORDER(', 'PU_SUM(', 'DOMAIN_TABLE(']
        for func in unconverted:
            if func.upper() in sql.upper():
                return False
        return True

    def _sql_to_dax(self, sql_code: str) -> str:
        """Convert SQL to DAX for PowerBI compatibility."""
        if not sql_code or sql_code.startswith('--'):
            return ""

        dax = sql_code
        # Basic conversions
        dax = dax.replace("COUNT(", "COUNT(")
        dax = dax.replace("SUM(", "SUM(")
        dax = dax.replace("AVG(", "AVERAGE(")
        dax = dax.replace("NULLIF(", "DIVIDE(")

        # CASE WHEN to IF
        dax = re.sub(r'CASE\s+WHEN\s+(.+?)\s+THEN\s+(.+?)\s+ELSE\s+(.+?)\s+END', r'IF(\1, \2, \3)', dax, flags=re.IGNORECASE)
        dax = re.sub(r'CASE\s+WHEN\s+(.+?)\s+THEN\s+(.+?)\s+END', r'IF(\1, \2, BLANK())', dax, flags=re.IGNORECASE)

        return dax

    def _detect_format(self, sql_code: str) -> str:
        """Detect number format from SQL."""
        if not sql_code:
            return "General"
        upper = sql_code.upper()
        if "COUNT(" in upper:
            return "0"
        elif "SUM(" in upper or "/" in sql_code:
            return "#,0.00"
        elif "AVG(" in upper:
            return "0.00"
        return "General"

    def translate_batch(self, kpis: list) -> Dict:
        """Translate batch of KPIs."""
        self.results = []
        for kpi in kpis:
            result = self.translate(
                pql_formula=kpi.get('pql_formula', ''),
                kpi_id=kpi.get('kpi_id', ''),
                kpi_name=kpi.get('name', kpi.get('kpi_name', ''))
            )
            self.results.append(result)

        return {
            'total_count': len(self.results),
            'successful_count': sum(1 for r in self.results if r.get('is_valid')),
            'failed_count': sum(1 for r in self.results if not r.get('is_valid')),
            'success_rate': sum(1 for r in self.results if r.get('is_valid')) / len(self.results) * 100 if self.results else 0,
            'by_method': {'RULE_BASED': len(self.results)}
        }

    # ==================== DATA MODEL PROCESSING ====================

    def process_data_model(self, data_model_input: Dict) -> Dict[str, Any]:
        """
        Process Agent 1's data model SQL into PowerBI-ready format.

        Args:
            data_model_input: Dict with 'sql_script', 'tables', etc. from Agent 1
        """
        if not data_model_input:
            return {"tables": [], "relationships": []}

        tables = []
        raw_tables = data_model_input.get('tables', [])

        for table in raw_tables:
            processed = self._process_table(table)
            tables.append(processed)

        # Auto-generate relationships
        relationships = self._detect_relationships(tables)

        self.data_model = {
            "tables": tables,
            "relationships": relationships,
            "sql_script": data_model_input.get('sql_script', '')
        }

        return self.data_model

    def _process_table(self, table: Dict) -> Dict:
        """Process single table for PowerBI."""
        table_name = table.get('table_name', table.get('name', 'Unknown'))
        columns = table.get('columns', [])

        # Process columns
        processed_columns = []
        for col in columns:
            # Handle both 'type' and 'data_type' field names
            col_type = col.get('type', col.get('data_type', 'VARCHAR'))
            is_key = col.get('is_key', col.get('isKey', False))
            
            processed_columns.append({
                "name": col.get('name', ''),
                "dataType": self._map_to_powerbi_type(col_type),
                "sourceColumn": col.get('name', ''),
                "isKey": is_key or 'ID' in col.get('name', '').upper()
            })

        # Generate M expression for PowerBI
        source_query = table.get('source_query', f"SELECT * FROM [{table_name}]")
        m_expression = self._generate_m_expression(table_name, source_query)

        return {
            "name": table_name,
            "columns": processed_columns,
            "source_query": source_query,
            "m_expression": m_expression,
            "is_directquery": True,
            "partition_mode": "DirectQuery",
            "sql_definition": table.get('sql_definition', '')
        }

    def _map_to_powerbi_type(self, sql_type: str) -> str:
        """Map SQL types to PowerBI data types."""
        type_map = {
            'INT': 'Int64',
            'INTEGER': 'Int64',
            'BIGINT': 'Int64',
            'SMALLINT': 'Int64',
            'VARCHAR': 'Text',
            'NVARCHAR': 'Text',
            'CHAR': 'Text',
            'NCHAR': 'Text',
            'TEXT': 'Text',
            'DATETIME': 'DateTime',
            'DATETIME2': 'DateTime',
            'DATE': 'Date',
            'TIME': 'Time',
            'DECIMAL': 'Decimal',
            'NUMERIC': 'Decimal',
            'MONEY': 'Decimal',
            'FLOAT': 'Double',
            'REAL': 'Double',
            'BIT': 'Boolean',
            'UNIQUEIDENTIFIER': 'Text'
        }
        base_type = sql_type.upper().split('(')[0]
        return type_map.get(base_type, 'Text')

    def _generate_m_expression(self, table_name: str, source_query: str) -> str:
        """Generate PowerBI M language expression."""
        return f'''let
    Source = Sql.Database("${{DB_SERVER}}", "${{DB_NAME}}"),
    Query = Value.NativeQuery(Source, "{source_query}")
in
    Query'''

    def _detect_relationships(self, tables: List[Dict]) -> List[Dict]:
        """Auto-detect relationships between tables based on column names."""
        relationships = []

        for i, table1 in enumerate(tables):
            cols1 = {c['name'].upper(): c for c in table1.get('columns', [])}

            for table2 in tables[i+1:]:
                cols2 = {c['name'].upper(): c for c in table2.get('columns', [])}

                # Find common columns that look like keys
                common = set(cols1.keys()) & set(cols2.keys())

                for col_name in common:
                    # Check if it looks like a key
                    is_key1 = cols1[col_name].get('isKey', False) or 'ID' in col_name or 'KEY' in col_name
                    is_key2 = cols2[col_name].get('isKey', False) or 'ID' in col_name or 'KEY' in col_name

                    if is_key1 or is_key2:
                        relationships.append({
                            "from_table": table1['name'],
                            "from_column": cols1[col_name]['name'],
                            "to_table": table2['name'],
                            "to_column": cols2[col_name]['name'],
                            "relationship_type": "ManyToOne",
                            "is_active": True
                        })

        return relationships

    def generate_tmsl(self, kpis: List[Dict], data_model: Dict) -> Dict:
        """Generate Tabular Model Scripting Language for PowerBI/Premium."""
        tables = data_model.get('tables', [])
        relationships = data_model.get('relationships', [])

        tmsl_tables = []
        for table in tables:
            # Create partitions
            partitions = [{
                "name": "DirectQueryPartition",
                "mode": "directQuery",
                "source": {
                    "type": "query",
                    "query": table.get('source_query', f"SELECT * FROM [{table.get('table_name', table.get('name', 'Unknown'))}]"),
                    "dataSource": "SqlDataSource"
                }
            }]

            # Convert KPIs to measures for this table
            measures = []
            for kpi in kpis:
                measures.append({
                    "name": kpi.get('kpi_name', 'Unknown'),
                    "expression": kpi.get('dax_expression', kpi.get('sql_code', '')),
                    "formatString": kpi.get('format_string', 'General')
                })

            tmsl_tables.append({
                "name": table.get('table_name', table.get('name', 'Unknown')),
                "columns": table.get('columns', []),
                "partitions": partitions,
                "measures": measures
            })

        # Format relationships for TMSL
        tmsl_relationships = []
        for rel in relationships:
            tmsl_relationships.append({
                "name": f"{rel['from_table']}_{rel['from_column']}_{rel['to_table']}",
                "fromTable": rel['from_table'],
                "fromColumn": rel['from_column'],
                "toTable": rel['to_table'],
                "toColumn": rel['to_column'],
                "crossFilteringBehavior": "bothDirections" if rel.get('is_active') else "oneDirection"
            })

        return {
            "create": {
                "database": {
                    "name": "Celonis_KPI_Model",
                    "compatibilityLevel": 1567,
                    "model": {
                        "dataSources": [{
                            "name": "SqlDataSource",
                            "connectionString": "DataSource=${DB_SERVER};Initial Catalog=${DB_NAME};",
                            "impersonationMode": "impersonateServiceAccount",
                            "annotations": [
                                {"name": "ConnectionEditUISource", "value": "SqlServer"}
                            ]
                        }],
                        "tables": tmsl_tables,
                        "relationships": tmsl_relationships
                    }
                }
            }
        }

    def save_results(self, output_path: str):
        """Save translation results."""
        import os
        os.makedirs(os.path.dirname(output_path), exist_ok=True)
        with open(output_path, 'w', encoding='utf-8') as f:
            json.dump(self.results, f, indent=2)
        print(f"Saved {len(self.results)} translations to: {output_path}")
        return Path(output_path)


# Backward compatibility aliases
EnhancedPQLtoDAXTranslator = PQLtoSQLTranslator
PQLtoDAXTranslator = PQLtoSQLTranslator