# Power BI Deployment Guide

## 🚀 Quick Start (Recommended): Tabular Editor One-Click

### Prerequisites
- [Tabular Editor](https://tabulareditor.com/) (Free version works)
- Power BI Desktop

### Steps
1. **Open Power BI Desktop** with your dataset
2. **Go to External Tools** → Tabular Editor
3. **In Tabular Editor**: Advanced → Advanced Scripting
4. **Open**: `data\output\deploy_measures.cs`
5. **Copy-paste** the entire content into the scripting window
6. **Click Run** (play button ▶️)
7. **Return to Power BI** - all measures will be in the `Celonis_Measures` table!

### If You Get Errors:
- **"Table not found"**: The script will auto-create it. If it fails, manually create a table first:
  1. In Power BI: Home → Enter Data
  2. Type any value, click Load
  3. Rename table to "Celonis_Measures"
  4. Run the script again

- **"Measure already exists"**: The script will update it automatically

- **"Invalid expression"**: Check that your DAX formulas are valid

## 📊 Alternative Methods

### Method 2: Manual DAX Import
Use `data\output\celonis_measures.dax` if you prefer manual copy-paste.

### Method 3: TMSL/SSMS (Enterprise)
Use `data\output\celonis_measures_tmsl.json` with SQL Server Management Studio.
Requires Power BI Premium workspace with XMLA endpoint.

## 📁 Generated Files

| File | Purpose |
|------|---------|
| `deploy_measures.cs` | **Tabular Editor C# script** - One-click deployment |
| `celonis_measures.dax` | Manual DAX formulas |
| `celonis_measures_tmsl.json` | TMSL for SSMS/Premium |
| `measures.json` | Raw data export |

## 📈 Measures Deployed (35 total)

\n### 1. Active Stocks\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT(
  CASE WHEN "MARD"."LABST" > 0  THEN "MARD"."MATNR" END
)`\n\n### 2. Excess Stock\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT(
  CASE WHEN "MARD"."LABST" > 2*30 THEN "MARD"."MATNR" END 
)`\n\n### 3. Idle Stock\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT(
  CASE WHEN "MARD"."LABST" > 0 AND DAY("MARD"."_CELONIS_CHANGE_DATE") <= 365 THEN "MARD"."MA`\n\n### 4. Obsolete Stock\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT (
  CASE
    WHEN
      "MARD"."LABST"
      >
      0
      AND
      DAY (
        "`\n\n### 5. Stock Out\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT(
  CASE WHEN "MARD"."LABST" = 0 THEN "MARD"."MATNR" END
) + 100`\n\n### 6. Under Stock\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT(
  CASE WHEN "MARD"."LABST" < 150 THEN "MARD"."MATNR" END 
)`\n\n### 7. Excess stock (Val.)\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `KPI("kpi_excess_stock")*100`\n\n### 8. Obsolete stock (Val.)\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `KPI("kpi_obsolete_stock")*100`\n\n### 9. Active stock (Val.)\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `KPI("kpi_active_stocks")*100`\n\n### 10. Under stock (Val.)\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `KPI("kpi_under_stock")*100`\n\n### 11. % Expired Products\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT(
  CASE WHEN "MAKT"."VALID_TO" < TO_DATE('2025-03-31',FORMAT('%Y-%m-%d')) THEN "MAKT"."MATNR"`\n\n### 12. % Approaching Expiration \n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT(
  CASE WHEN "MAKT"."VALID_TO" > TO_DATE('2025-03-31',FORMAT('%Y-%m-%d')) THEN "MAKT"."MATNR" `\n\n### 13. # Total Stocks\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT(DISTINCT "MARC"."MATNR")`\n\n### 14. Expired Stock Value\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT(
  CASE WHEN "MAKT"."VALID_TO" < TO_DATE('2025-03-31',FORMAT('%Y-%m-%d')) THEN "MAKT"."MATNR" `\n\n### 15. no change count\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT (DISTINCT CASE
  WHEN "Future_Sheet1"."FORECAST_DEMAND" >= 2133 AND "Future_Sheet1"."FORECAST_`\n\n### 16. order less count\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT (DISTINCT CASE
  WHEN "Future_Sheet1"."FORECAST_DEMAND" < 2133 THEN "Future_Sheet1"."MATERIAL"`\n\n### 17. order more count\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT (DISTINCT CASE
  WHEN "Future_Sheet1"."FORECAST_DEMAND" > 2887 THEN "Future_Sheet1"."MATERIAL"`\n\n### 18. order less %\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT (CASE
  WHEN "Future_Sheet1"."FORECAST_DEMAND" < 2133 THEN "Future_Sheet1"."MATERIAL"
END)
/ C`\n\n### 19. no change %\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT (CASE
  WHEN "Future_Sheet1"."FORECAST_DEMAND" >= 2133 AND "Future_Sheet1"."FORECAST_DEMAND" <`\n\n### 20. order more % \n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `COUNT (CASE
  WHEN "Future_Sheet1"."FORECAST_DEMAND" > 2887 THEN "Future_Sheet1"."MATERIAL"
END)
/ C`\n\n### 21. count material\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `count(DISTINCT "Future_Sheet1"."MATERIAL")`\n\n### 22. % Order less Recommendation\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `SUM (
  CASE
    WHEN
      "Future_Sheet1"."FORECAST_DEMAND"
      <
      2133
    THEN
   `\n\n### 23. % Order more Recommendation\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `SUM (
  CASE
  WHEN "Future_Sheet1"."FORECAST_DEMAND" > 2887 THEN 1 else 0
  END
)
/
COUNT_TAB`\n\n### 24. # Total Forecasted Demand\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `SUM("Future_Sheet1"."FORECAST_DEMAND")`\n\n### 25. Top 10 materials\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `INDEX_ORDER(
    PU_SUM(
        DOMAIN_TABLE("Future_Sheet1"."MATERIAL_DESC"),
        "Future_S`\n\n### 26. Top 10 Stores\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `INDEX_ORDER(
    PU_SUM(
        DOMAIN_TABLE("Future_Sheet1"."STORE"),
        "Future_Sheet1"."`\n\n### 27. % Even - Driven Demand\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `(
    (
        AVG(CASE WHEN "Future_Sheet1"."EVENT_NEARBY" = 1 THEN "Future_Sheet1"."FORECAST_DE`\n\n### 28. Weekend vs weekday\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `(
    (
        AVG(CASE WHEN "Future_Sheet1"."DOW" IN (6, 7) THEN "Future_Sheet1"."FORECAST_DEMAN`\n\n### 29. Excess Stock Filter\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `FILTER KPI("kpi_excess_stock_value") > 0;`\n\n### 30. Active Stock Filter\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `FILTER KPI("kpi_active_stock_value") > 0;`\n\n### 31. Under Stock Filter\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `FILTER KPI("kpi_under_stock_value") > 0;`\n\n### 32. Filter out null values\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `FILTER (CASE WHEN BIND("MARC", "MAKT"."WAREHOUSE_ID") IS NOT NULL THEN "MARC"."MATNR" END ) = 1;`\n\n### 33. TOP 10 MATERIALS\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `FILTER KPI("kpi_top_10_materials") <= 10;`\n\n### 34. Top 10 Stores\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `FILTER KPI("kpi_top_10_stores") <= 10;`\n\n### 35. Nwll ex\n- **Description**: Automatically translated.\n- **Category**: Celonis KPIs\n- **Original PQL**: `FILTER "MAKT"."WAREHOUSE_ID" IS NOT NULL`\n
## 🛠️ Troubleshooting

### "Nothing happens when I run the script"
1. Check the **Info** panel in Tabular Editor for messages
2. Ensure you're connected to Power BI (check window title)
3. Try saving the model manually (Ctrl+S) before running script

### "Table created but no measures"
1. Check the **Error** panel in Tabular Editor
2. Verify DAX syntax in the generated .dax file
3. Try creating one measure manually to test

### "Measures appear in TE but not in Power BI"
1. Press **Ctrl+S** in Tabular Editor to save
2. Return to Power BI and wait a few seconds
3. Check the **Data** pane on the right
4. Try refreshing the model (Ctrl+Shift+F5)

### DAX syntax errors
- Check the original PQL formula in Celonis
- Verify table/column names match your Power BI dataset
- Use the .dax file to debug individual measures

## 🎯 Next Steps

1. **Create Visualizations**: Use the deployed measures in your reports
2. **Add Filters**: Connect slicers to your Celonis data
3. **Publish**: Publish to Power BI Service when ready

---
*Generated by Agent 3 - Celonis Migration Tool*
