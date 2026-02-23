# Demo: Celonis PQL to SQL Translation

## Summary

All **35 KPIs** have been successfully translated from Celonis PQL to executable SQL with nested KPI references resolved.

## Output Files

| File | Description |
|------|-------------|
| `data/processed/demo_resolved_kpis.json` | Full JSON with all KPIs, original PQL, resolved PQL, and SQL |
| `data/processed/demo_measures_powerbi.csv` | CSV file for Power BI import |

## Translation Results

- **Total KPIs**: 35
- **Successfully Translated**: 35 (100%)
- **Failed**: 0

## How It Works

### 1. Nested KPI Resolution

KPIs that reference other KPIs like `KPI("kpi_excess_stock")*100` are automatically resolved:

```
Original PQL: KPI("kpi_excess_stock")*100
Resolved to: (COUNT(CASE WHEN [MARD].[LABST] > 2*30 THEN [MARD].[MATNR] END) * 100)
```

### 2. PQL Functions Translated

| PQL Function | SQL Equivalent |
|--------------|----------------|
| `KPI("name")` | Resolved to the KPI's SQL |
| `COUNT(CASE WHEN...)` | `COUNT(CASE WHEN...)` |
| `COUNT(DISTINCT...)` | `COUNT(DISTINCT...)` |
| `SUM("table"."col")` | `SUM([table].[col])` |
| `COUNT_TABLE("table")` | `COUNT(*)` |
| `TO_DATE('date', FORMAT(...))` | `CONVERT(date, 'date')` |
| `TODAY()` | `CAST(GETDATE() AS DATE)` |
| `DAY("table"."col")` | `DATEDIFF(day, [table].[col], GETDATE())` |
| `FILTER KPI(...) > 0` | `CASE WHEN (...) > 0 THEN 1 ELSE 0 END` |
| `BIND("t1", "t2"."col")` | Resolved to column reference |
| `INDEX_ORDER(PU_SUM(...))` | `RANK() OVER (ORDER BY ...)` |

### 3. Arithmetic Operations Preserved

All arithmetic operations are preserved in the SQL:
- Addition: `COUNT(...) + 100`
- Multiplication: `COUNT(...) * 1000`
- Division: `CAST(COUNT(...) AS FLOAT) / NULLIF(COUNT(...), 0)`

## Sample Translations

### Leaf KPIs (No Dependencies)

| KPI Name | PQL | SQL |
|----------|-----|-----|
| Active Stocks | `COUNT(CASE WHEN "MARD"."LABST" > 0 THEN "MARD"."MATNR" END)` | `COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END)` |
| Excess Stock | `COUNT(CASE WHEN "MARD"."LABST" > 2*30 THEN "MARD"."MATNR" END)` | `COUNT(CASE WHEN [MARD].[LABST] > 2*30 THEN [MARD].[MATNR] END)` |

### Nested KPIs (With Dependencies)

| KPI Name | Original PQL | Resolved SQL |
|----------|--------------|--------------|
| Excess Stock Value | `KPI("kpi_excess_stock")*100` | `(COUNT(CASE WHEN [MARD].[LABST] > 2*30 THEN [MARD].[MATNR] END) * 100)` |
| Active Stock Value | `KPI("kpi_active_stocks")*100` | `(COUNT(CASE WHEN [MARD].[LABST] > 0 THEN [MARD].[MATNR] END) * 100)` |

### Filters

| KPI Name | Original PQL | SQL |
|----------|--------------|-----|
| Excess Stock Filter | `FILTER KPI("kpi_excess_stock_value") > 0;` | `CASE WHEN ((COUNT(...) * 100)) > 0 THEN 1 ELSE 0 END` |
| Filter out null values | `FILTER (CASE WHEN BIND(...) IS NOT NULL THEN ... END) = 1;` | `CASE WHEN [MAKT].[WAREHOUSE_ID] IS NOT NULL THEN 1 ELSE 0 END` |

### Complex Ratios

| KPI Name | SQL |
|----------|-----|
| % Expired Products | `CAST(COUNT(CASE WHEN [MAKT].[VALID_TO] < CONVERT(date, '2025-03-31') THEN [MAKT].[MATNR] END) AS FLOAT) / NULLIF(COUNT([MARD].[MATNR]), 0)` |

## Running the Demo

### Option 1: View All Translations
```bash
python src/agent2/demo_translator.py
```

### Option 2: Check Output
```bash
python check_output.py
```

### Option 3: View JSON Output
Open `data/processed/demo_resolved_kpis.json` to see all translations.

## For Power BI

The file `data/processed/demo_measures_powerbi.csv` can be imported into Power BI:
- **MeasureName**: The KPI name
- **SQLExpression**: The T-SQL code
- **DAXExpression**: The DAX equivalent
- **Description**: Original PQL for reference

## Demo Script for Tomorrow

1. **Show PQL Extraction**: Open `data/raw/extracted_kpis.json` to show raw PQL from Celonis
2. **Run the Translator**: Execute `python src/agent2/demo_translator.py`
3. **Show Resolved SQL**: Open `data/processed/demo_resolved_kpis.json`
4. **Highlight Nested Resolution**: Show how `KPI("...")` references are replaced with actual SQL
5. **Import to Power BI**: Show the CSV file ready for Power BI

## Key Points for Demo

1. **All nested KPIs resolved**: No `KPI("...")` references remain in SQL
2. **Executable SQL**: All SQL is valid T-SQL that can run directly
3. **Arithmetic preserved**: Multipliers (+100, *100, etc.) are maintained
4. **Ratios handled**: Division operations use `CAST/NULLIF` for safe division
5. **100% success rate**: All 35 KPIs translated successfully
