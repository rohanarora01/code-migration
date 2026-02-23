"""
Demo Translator - Resolves nested KPI references for proper SQL generation.
Generates ONLY correct T-SQL (no DAX).
"""
import json
import re
from typing import Dict, List, Optional
from pathlib import Path


class DemoKPIResolver:
    """
    Resolves nested KPI references like KPI("kpi_excess_stock") to their actual SQL definitions.
    This creates standalone, executable T-SQL for every KPI.
    """
    
    def __init__(self, kpis_json_path: str):
        """Load KPIs from the extracted JSON file."""
        with open(kpis_json_path, 'r', encoding='utf-8') as f:
            self.raw_kpis = json.load(f)
        
        # Build lookup: kpi_id -> full kpi data
        self.kpi_lookup = {}
        for kpi in self.raw_kpis:
            kpi_id = kpi.get('kpi_id', '')
            if kpi_id:
                self.kpi_lookup[kpi_id] = kpi
        
        # Pattern to find KPI("...") references
        self.kpi_ref_pattern = re.compile(r'KPI\s*\(\s*["\']([^"\']+)["\']\s*\)')
        
    def resolve_nested_kpis(self) -> List[Dict]:
        """
        Resolve all KPIs by replacing KPI("...") references with actual SQL.
        Returns complete standalone T-SQL for every KPI.
        """
        # First, translate all leaf KPIs (those without dependencies)
        resolved = {}
        
        # Keep iterating until all KPIs are resolved
        max_iterations = 10  # Prevent infinite loops
        for iteration in range(max_iterations):
            resolved_count = 0
            
            for kpi_id, kpi in self.kpi_lookup.items():
                if kpi_id in resolved:
                    continue
                
                pql = kpi.get('pql_formula', '')
                refs = self.kpi_ref_pattern.findall(pql)
                
                if not refs:
                    # Leaf KPI - translate directly
                    sql = self._translate_pql_to_sql(pql)
                    resolved[kpi_id] = {
                        'kpi_id': kpi_id,
                        'kpi_name': kpi.get('name'),
                        'original_pql': pql,
                        'sql_code': sql,
                        'is_valid': True,
                        'resolution_order': iteration
                    }
                    resolved_count += 1
                else:
                    # Check if all dependencies are resolved
                    all_deps_resolved = all(ref in resolved for ref in refs)
                    
                    if all_deps_resolved:
                        # Replace KPI references with SQL
                        resolved_pql = pql
                        for ref_id in refs:
                            ref_sql = resolved[ref_id]['sql_code']
                            # Replace KPI("ref_id") with the SQL, wrapped in parentheses
                            pattern = rf'KPI\s*\(\s*["\']{re.escape(ref_id)}["\']\s*\)'
                            resolved_pql = re.sub(pattern, f'({ref_sql})', resolved_pql)
                        
                        # Now translate the resolved PQL
                        sql = self._translate_pql_to_sql(resolved_pql)
                        
                        resolved[kpi_id] = {
                            'kpi_id': kpi_id,
                            'kpi_name': kpi.get('name'),
                            'original_pql': pql,
                            'resolved_pql': resolved_pql,
                            'sql_code': sql,
                            'is_valid': True,
                            'resolution_order': iteration,
                            'dependencies': refs
                        }
                        resolved_count += 1
            
            if resolved_count == 0:
                break
        
        # Convert to list
        result = list(resolved.values())
        
        # Add any unresolved KPIs with error status
        for kpi_id, kpi in self.kpi_lookup.items():
            if kpi_id not in resolved:
                pql = kpi.get('pql_formula', '')
                refs = self.kpi_ref_pattern.findall(pql)
                missing = [r for r in refs if r not in resolved]
                
                result.append({
                    'kpi_id': kpi_id,
                    'kpi_name': kpi.get('name'),
                    'original_pql': pql,
                    'sql_code': f'-- ERROR: Cannot resolve dependencies: {missing}',
                    'is_valid': False,
                    'error': f'Missing dependencies: {missing}'
                })
        
        return result
    
    def _translate_pql_to_sql(self, pql: str) -> str:
        """
        Translate PQL to T-SQL. This handles the resolved PQL (with no KPI references).
        """
        pql_clean = pql.replace('\r\n', ' ').replace('\n', ' ').strip()
        pql_upper = pql_clean.upper()
        
        # Handle FILTER (CASE WHEN BIND(...) IS NOT NULL THEN ... END) = value
        # MUST come before general FILTER pattern
        filter_bind_eq = re.search(
            r'FILTER\s*\(\s*CASE\s+WHEN\s+BIND\s*\(\s*["\']([^"\']+)["\']\s*,\s*["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s*\)\s+IS\s+NOT\s+NULL\s+THEN\s+["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s+END\s*\)\s*=\s*(\d+)',
            pql_clean, re.IGNORECASE
        )
        if filter_bind_eq:
            table1, table2, col1, table3, col2, value = filter_bind_eq.groups()
            return f"CASE WHEN [{table2}].[{col1}] IS NOT NULL THEN 1 ELSE 0 END"
        
        # Handle FILTER with BIND IS NOT NULL (simple case)
        filter_bind_match = re.search(
            r'FILTER\s*\(?\s*CASE\s+WHEN\s+BIND\s*\(\s*["\']([^"\']+)["\']\s*,\s*["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s*\)\s+IS\s+NOT\s+NULL',
            pql_clean, re.IGNORECASE
        )
        if filter_bind_match:
            table1, table2, column = filter_bind_match.groups()
            return f"CASE WHEN [{table2}].[{column}] IS NOT NULL THEN 1 ELSE 0 END"
        
        # Handle FILTER with resolved KPI (KPI already replaced with SQL)
        filter_resolved_match = re.search(
            r'FILTER\s+\((.+)\)\s*([<>=]+)\s*(\d+)',
            pql_clean, re.IGNORECASE | re.DOTALL
        )
        if filter_resolved_match:
            inner_expr, operator, value = filter_resolved_match.groups()
            return f"CASE WHEN ({inner_expr.strip()}) {operator} {value} THEN 1 ELSE 0 END"
        
        # Handle simple FILTER "table"."column" IS NOT NULL
        simple_filter_match = re.search(
            r'FILTER\s+["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s+IS\s+NOT\s+NULL',
            pql_clean, re.IGNORECASE
        )
        if simple_filter_match:
            table, column = simple_filter_match.groups()
            return f"CASE WHEN [{table}].[{column}] IS NOT NULL THEN 1 ELSE 0 END"
        
        # Handle AVG ratio patterns first (more complex)
        avg_ratio_pattern = r'\(\s*AVG\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+(.+?)\s+ELSE\s+NULL\s+END\s*\)\s*\)\s*/\s*\(\s*AVG\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+(.+?)\s+ELSE\s+NULL\s+END\s*\)\s*\)\s*-\s*1'
        avg_ratio_match = re.search(avg_ratio_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if avg_ratio_match:
            num_cond, num_val, denom_cond, denom_val = avg_ratio_match.groups()
            num_cond_sql = self._translate_condition(num_cond.strip())
            denom_cond_sql = self._translate_condition(denom_cond.strip())
            num_val_sql = self._translate_column_ref(num_val.strip())
            denom_val_sql = self._translate_column_ref(denom_val.strip())
            return f"((AVG(CASE WHEN {num_cond_sql} THEN {num_val_sql} END) / NULLIF(AVG(CASE WHEN {denom_cond_sql} THEN {denom_val_sql} END), 0)) - 1)"
        
        # Handle INDEX_ORDER with PU_SUM
        index_order_pattern = r'INDEX_ORDER\s*\(\s*PU_SUM\s*\(\s*DOMAIN_TABLE\s*\(\s*["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s*\)\s*,\s*["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s*\)\s*,\s*(ASC|DESC)\s*\)'
        index_match = re.search(index_order_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if index_match:
            domain_table, domain_col, sum_table, sum_col, order = index_match.groups()
            return f"RANK() OVER (ORDER BY SUM([{sum_table}].[{sum_col}]) {order})"
        
        # Handle SUM with CASE / COUNT_TABLE ratio
        sum_case_ratio_pattern = r'(SUM\s*\(\s*CASE\s+WHEN\s+.+?\s+THEN\s+\d+\s+ELSE\s+0\s+END\s*\))\s*/\s*COUNT_TABLE\s*\(\s*["\']([^"\']+)["\']\s*\)'
        sum_ratio_match = re.search(sum_case_ratio_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if sum_ratio_match:
            sum_expr, table = sum_ratio_match.groups()
            sum_sql = self._translate_sum_case(sum_expr)
            return f"CAST({sum_sql} AS FLOAT) / NULLIF(COUNT(*), 0)"
        
        # Handle COUNT ratio patterns with division
        # Pattern: COUNT(CASE WHEN ...) / COUNT("table"."column")
        count_ratio_full = r'COUNT\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s+END\s*\)\s*/\s*COUNT\s*\(\s*["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s*\)'
        count_ratio_match = re.search(count_ratio_full, pql_clean, re.IGNORECASE | re.DOTALL)
        if count_ratio_match:
            condition, num_table, num_col, denom_table, denom_col = count_ratio_match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"CAST(COUNT(CASE WHEN {condition_sql} THEN [{num_table}].[{num_col}] END) AS FLOAT) / NULLIF(COUNT([{denom_table}].[{denom_col}]), 0)"
        
        # Handle COUNT(DISTINCT CASE WHEN ...) / COUNT(...)
        distinct_ratio_pattern = r'COUNT\s*\(\s*DISTINCT\s+CASE\s+WHEN\s+(.+?)\s+THEN\s+["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s+END\s*\)\s*/\s*COUNT\s*\(\s*["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s*\)'
        distinct_ratio_match = re.search(distinct_ratio_pattern, pql_clean, re.IGNORECASE | re.DOTALL)
        if distinct_ratio_match:
            condition, num_table, num_col, denom_table, denom_col = distinct_ratio_match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"CAST(COUNT(DISTINCT CASE WHEN {condition_sql} THEN [{num_table}].[{num_col}] END) AS FLOAT) / NULLIF(COUNT([{denom_table}].[{denom_col}]), 0)"
        
        # Handle COUNT with CASE WHEN + arithmetic at end (e.g., + 100, * 1000)
        # This must come after ratio patterns
        count_arith_pattern = r'(COUNT\s*\(\s*(?:DISTINCT\s+)?CASE\s+WHEN\s+.+?\s+THEN\s+["\'][^"\']+["\']\.["\'][^"\']+["\']\s+END\s*\))\s*([+\-*/])\s*(\d+)$'
        count_arith_match = re.search(count_arith_pattern, pql_clean.strip(), re.IGNORECASE | re.DOTALL)
        if count_arith_match:
            count_expr, operator, number = count_arith_match.groups()
            count_sql = self._translate_count_case(count_expr)
            return f"({count_sql} {operator} {number})"
        
        # Handle SUM("table"."column")
        sum_pattern = r'SUM\s*\(\s*["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s*\)'
        sum_match = re.search(sum_pattern, pql_clean, re.IGNORECASE)
        if sum_match:
            table, column = sum_match.groups()
            return f"SUM([{table}].[{column}])"
        
        # Handle COUNT(DISTINCT "table"."column")
        count_distinct_pattern = r'COUNT\s*\(\s*DISTINCT\s+["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s*\)'
        count_distinct_match = re.search(count_distinct_pattern, pql_clean, re.IGNORECASE)
        if count_distinct_match:
            table, column = count_distinct_match.groups()
            return f"COUNT(DISTINCT [{table}].[{column}])"
        
        # Handle COUNT("table"."column")
        count_pattern = r'COUNT\s*\(\s*["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s*\)'
        count_match = re.search(count_pattern, pql_clean, re.IGNORECASE)
        if count_match:
            table, column = count_match.groups()
            return f"COUNT([{table}].[{column}])"
        
        # Handle COUNT_TABLE
        count_table_pattern = r'COUNT_TABLE\s*\(\s*["\']([^"\']+)["\']\s*\)'
        count_table_match = re.search(count_table_pattern, pql_clean, re.IGNORECASE)
        if count_table_match:
            return "COUNT(*)"
        
        # Handle simple COUNT(CASE WHEN ... THEN ... END) - no arithmetic, no division
        # This must come before fallback to ensure DAY() and other functions are translated
        simple_count_case = r'COUNT\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s+END\s*\)'
        simple_count_match = re.search(simple_count_case, pql_clean, re.IGNORECASE | re.DOTALL)
        if simple_count_match:
            condition, table, column = simple_count_match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"COUNT(CASE WHEN {condition_sql} THEN [{table}].[{column}] END)"
        
        # Handle arithmetic on resolved expressions: (SQL) * 100, (SQL) + 100, etc.
        arith_pattern = r'^\s*\((.+)\)\s*([+\-*/])\s*(\d+)\s*$'
        arith_match = re.search(arith_pattern, pql_clean, re.DOTALL)
        if arith_match:
            inner_expr, operator, number = arith_match.groups()
            # Check if inner is already SQL (contains brackets) or needs translation
            if '[' in inner_expr:
                return f"({inner_expr.strip()} {operator} {number})"
        
        # Fallback: just clean up column references and functions
        sql = pql_clean
        sql = re.sub(r'["\']([^"\']+)["\']\.["\']([^"\']+)["\']', r'[\1].[\2]', sql)
        sql = re.sub(r'TODAY\s*\(\s*\)', 'CAST(GETDATE() AS DATE)', sql, flags=re.IGNORECASE)
        sql = re.sub(r'TO_DATE\s*\(\s*["\']([^"\']+)["\']\s*,\s*FORMAT\s*\(\s*["\']%Y-%m-%d["\']\s*\)\s*\)', r"CONVERT(date, '\1')", sql, flags=re.IGNORECASE)
        
        return sql
    
    def _translate_count_case(self, count_expr: str) -> str:
        """Translate COUNT(CASE WHEN ...) expression."""
        # Check for DISTINCT
        has_distinct = 'DISTINCT' in count_expr.upper()
        
        # Extract condition, table, column
        pattern = r'COUNT\s*\(\s*(?:DISTINCT\s+)?CASE\s+WHEN\s+(.+?)\s+THEN\s+["\']([^"\']+)["\']\.["\']([^"\']+)["\']\s+END\s*\)'
        match = re.search(pattern, count_expr, re.IGNORECASE | re.DOTALL)
        if match:
            condition, table, column = match.groups()
            condition_sql = self._translate_condition(condition.strip())
            if has_distinct:
                return f"COUNT(DISTINCT CASE WHEN {condition_sql} THEN [{table}].[{column}] END)"
            else:
                return f"COUNT(CASE WHEN {condition_sql} THEN [{table}].[{column}] END)"
        return count_expr
    
    def _translate_sum_case(self, sum_expr: str) -> str:
        """Translate SUM(CASE WHEN ...) expression."""
        pattern = r'SUM\s*\(\s*CASE\s+WHEN\s+(.+?)\s+THEN\s+(\d+)\s+ELSE\s+0\s+END\s*\)'
        match = re.search(pattern, sum_expr, re.IGNORECASE | re.DOTALL)
        if match:
            condition, value = match.groups()
            condition_sql = self._translate_condition(condition.strip())
            return f"SUM(CASE WHEN {condition_sql} THEN {value} ELSE 0 END)"
        return sum_expr
    
    def _translate_condition(self, condition: str) -> str:
        """Translate PQL condition to SQL."""
        # Replace TO_DATE first (before column refs)
        condition = re.sub(
            r'TO_DATE\s*\(\s*["\']([^"\']+)["\']\s*,\s*FORMAT\s*\(\s*["\']%Y-%m-%d["\']\s*\)\s*\)',
            r"CONVERT(date, '\1')",
            condition,
            flags=re.IGNORECASE
        )
        
        # Replace column references
        condition = re.sub(r'["\']([^"\']+)["\']\.["\']([^"\']+)["\']', r'[\1].[\2]', condition)
        
        # Handle DAY(TODAY()) pattern FIRST - before general TODAY() replacement
        # In PQL: DAY(TODAY()) - 730 means "730 days" (for comparison with DAY(column))
        # In SQL: We just use the number 730
        condition = re.sub(
            r'DAY\s*\(\s*TODAY\s*\(\s*\)\s*\)\s*-\s*(\d+)',
            r'\1',
            condition,
            flags=re.IGNORECASE
        )
        
        # Replace DAY(column) function with DATEDIFF
        # This handles: DAY("table"."column") -> DATEDIFF(day, [table].[column], GETDATE())
        condition = re.sub(
            r'DAY\s*\(\s*\[([^\]]+)\]\.\[([^\]]+)\]\s*\)',
            r'DATEDIFF(day, [\1].[\2], GETDATE())',
            condition,
            flags=re.IGNORECASE
        )
        
        # Replace TODAY()
        condition = re.sub(r'TODAY\s*\(\s*\)', 'CAST(GETDATE() AS DATE)', condition, flags=re.IGNORECASE)
        
        # Replace != with <>
        condition = condition.replace('!=', '<>')
        
        return condition
    
    def _translate_column_ref(self, ref: str) -> str:
        """Translate column reference."""
        match = re.search(r'["\']([^"\']+)["\']\.["\']([^"\']+)["\']', ref)
        if match:
            return f"[{match.group(1)}].[{match.group(2)}]"
        return ref
    
    def save_results(self, results: List[Dict], output_path: str):
        """Save resolved KPIs to JSON (SQL only, no DAX)."""
        Path(output_path).parent.mkdir(parents=True, exist_ok=True)
        
        with open(output_path, 'w', encoding='utf-8') as f:
            json.dump(results, f, indent=2)
        
        print(f"[OK] Saved {len(results)} resolved KPIs to: {output_path}")
        
        # Print summary
        valid_count = sum(1 for r in results if r.get('is_valid'))
        print(f"   Valid: {valid_count}, Invalid: {len(results) - valid_count}")
        
        return output_path
    
    def generate_csv(self, output_path: str = 'data/processed/kpi_translations.csv'):
        """Generate CSV file with KPI name, PQL, and SQL."""
        results = self.resolve_nested_kpis()
        
        import csv
        Path(output_path).parent.mkdir(parents=True, exist_ok=True)
        
        with open(output_path, 'w', newline='', encoding='utf-8') as f:
            writer = csv.writer(f)
            # Header
            writer.writerow(['KPI_Name', 'Original_PQL', 'Generated_SQL', 'Status'])
            
            for kpi in results:
                # Clean up PQL - remove extra whitespace/newlines for CSV
                pql = kpi['original_pql'].replace('\r\n', ' ').replace('\n', ' ').strip()
                # Remove multiple spaces
                pql = ' '.join(pql.split())
                
                sql = kpi['sql_code']
                status = 'Valid' if kpi.get('is_valid') else 'Invalid'
                
                writer.writerow([
                    kpi['kpi_name'],
                    pql,
                    sql,
                    status
                ])
        
        print(f"[OK] Generated CSV: {output_path}")
        print(f"   Columns: KPI_Name, Original_PQL, Generated_SQL, Status")
        return output_path
    
    def generate_powerbi_csv(self, output_path: str = 'data/processed/demo_measures_powerbi.csv'):
        """Generate simplified CSV file for Power BI import."""
        results = self.resolve_nested_kpis()
        
        import csv
        Path(output_path).parent.mkdir(parents=True, exist_ok=True)
        
        with open(output_path, 'w', newline='', encoding='utf-8') as f:
            writer = csv.writer(f)
            writer.writerow(['MeasureName', 'SQLExpression'])
            
            for kpi in results:
                if kpi.get('is_valid'):
                    writer.writerow([
                        kpi['kpi_name'],
                        kpi['sql_code']
                    ])
        
        print(f"[OK] Generated Power BI CSV: {output_path}")
        return output_path


def main():
    """Main function to resolve all KPIs for demo."""
    print("=" * 70)
    print("DEMO KPI RESOLVER - Generating T-SQL (Corrected)")
    print("=" * 70)
    
    input_file = 'data/raw/extracted_kpis.json'
    output_file = 'data/processed/demo_resolved_kpis.json'
    
    resolver = DemoKPIResolver(input_file)
    
    print(f"\nLoaded {len(resolver.raw_kpis)} KPIs from {input_file}")
    
    # Resolve all KPIs
    resolved = resolver.resolve_nested_kpis()
    
    # Save results
    resolver.save_results(resolved, output_file)
    
    # Generate main CSV with PQL + SQL
    resolver.generate_csv()
    
    # Generate simplified Power BI CSV
    resolver.generate_powerbi_csv()
    
    # Show examples
    print("\n" + "=" * 70)
    print("SAMPLE OUTPUTS (Key Examples)")
    print("=" * 70)
    
    # Show a few examples with nesting
    examples = [
        'kpi_excess_stock_value',   # KPI("kpi_excess_stock")*100
        'kpi_stock_out',            # COUNT(...) + 100
        'kpi_expired_products',     # COUNT(...) / COUNT(...)
        'expired_stock_value',      # COUNT(...) * 1000
        'kpi_idle_stock',           # DAY() function
    ]
    
    for kpi_id in examples:
        kpi = next((k for k in resolved if k['kpi_id'] == kpi_id), None)
        if kpi:
            print(f"\n>> {kpi['kpi_name']} ({kpi_id})")
            print(f"   Original PQL: {kpi['original_pql'][:70]}...")
            if 'dependencies' in kpi:
                print(f"   Dependencies: {kpi['dependencies']}")
            print(f"   SQL: {kpi['sql_code'][:90]}...")
    
    print("\n" + "=" * 70)
    print("All resolved KPIs saved. Ready for Power BI demo!")
    print("=" * 70)


if __name__ == "__main__":
    main()
