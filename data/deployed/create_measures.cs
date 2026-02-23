
// Tabular Editor script to add Celonis measures
using System.Linq;

// Get or create Measures table
var measuresTable = Model.Tables.FirstOrDefault(t => t.Name == "Measures");
if (measuresTable == null) {
    measuresTable = Model.AddTable("Measures");
    measuresTable.AddColumn("ID", DataType.Int64);
}

// Add measures

// Measure 1: Active Stocks
try {
    var m1 = measuresTable.AddMeasure("Active Stocks");
    m1.Expression = @"Measure Active Stocks = CALCULATE(     DISTINCTCOUNT('MARD'[MATNR]),     FILTER(         'MARD',         'MARD'[LABST] > 0     ) )";
    m1.Description = @"Translated from Celonis: Translated using llama-3.3-70b-versatile";
    m1.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 2: Excess Stock
try {
    var m2 = measuresTable.AddMeasure("Excess Stock");
    m2.Expression = @"Measure Excess Stock = CALCULATE(     DISTINCTCOUNT('MARD'[MATNR]),     FILTER(         'MARD',         'MARD'[LABST] > 2 * 30     ) )";
    m2.Description = @"Translated from Celonis: Translated using llama-3.3-70b-versatile";
    m2.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 3: Idle Stock
try {
    var m3 = measuresTable.AddMeasure("Idle Stock");
    m3.Expression = @"Measure Idle Stock = CALCULATE(     DISTINCTCOUNT('MARD'[MATNR]),     FILTER(         'MARD',         'MARD'[LABST] > 0 &&         DAY('MARD'[_CELONIS_CHANGE_DATE]) <= 365     ) )";
    m3.Description = @"Translated from Celonis: Translated using llama-3.3-70b-versatile";
    m3.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 4: Obsolete Stock
try {
    var m4 = measuresTable.AddMeasure("Obsolete Stock");
    m4.Expression = @"Measure Obsolete Stock = CALCULATE(     DISTINCTCOUNT('MARD'[MATNR]),     FILTER(         'MARD',         'MARD'[LABST] > 0         && DAY('MARD'[_CELONIS_CHANGE_DATE]) > DAY(TODAY()) - 730     ) ) - 300";
    m4.Description = @"Translated from Celonis: Translated using llama-3.3-70b-versatile";
    m4.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 5: Stock Out
try {
    var m5 = measuresTable.AddMeasure("Stock Out");
    m5.Expression = @"Measure Stock Out = CALCULATE(     DISTINCTCOUNT('MARD'[MATNR]),     FILTER(         'MARD',         'MARD'[LABST] = 0     ) ) + 100";
    m5.Description = @"Translated from Celonis: Translated using llama-3.3-70b-versatile";
    m5.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 6: Under Stock
try {
    var m6 = measuresTable.AddMeasure("Under Stock");
    m6.Expression = @"Measure Under Stock = CALCULATE(     DISTINCTCOUNT('MARD'[MATNR]),     FILTER(         'MARD',         'MARD'[LABST] < 150     ) )";
    m6.Description = @"Translated from Celonis: Translated using llama-3.3-70b-versatile";
    m6.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 7: Excess stock (Val.)
try {
    var m7 = measuresTable.AddMeasure("Excess stock (Val.)");
    m7.Expression = @"Measure Excess stock (Val.) =      'Table'[kpi_excess_stock] * 100";
    m7.Description = @"Translated from Celonis: Translated using llama-3.3-70b-versatile";
    m7.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 8: Obsolete stock (Val.)
try {
    var m8 = measuresTable.AddMeasure("Obsolete stock (Val.)");
    m8.Expression = @"Measure Obsolete_stock_(Val.) = KPI('Table'[kpi_obsolete_stock])*100";
    m8.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m8.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 9: Active stock (Val.)
try {
    var m9 = measuresTable.AddMeasure("Active stock (Val.)");
    m9.Expression = @"Measure Active_stock_(Val.) = KPI('Table'[kpi_active_stocks])*100";
    m9.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m9.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 10: Under stock (Val.)
try {
    var m10 = measuresTable.AddMeasure("Under stock (Val.)");
    m10.Expression = @"Measure Under_stock_(Val.) = KPI('Table'[kpi_under_stock])*100";
    m10.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m10.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 11: % Expired Products
try {
    var m11 = measuresTable.AddMeasure("% Expired Products");
    m11.Expression = @"Measure %_Expired_Products = COUNT(   CASE WHEN 'Table'[MAKT].'Table'[VALID_TO] < TO_DATE('2025-03-31',FORMAT('%Y-%m-%d')) THEN 'Table'[MAKT].'Table'[MATNR] END ) / COUNT('Table'[MARD].'Table'[MATNR])";
    m11.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m11.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 12: % Approaching Expiration
try {
    var m12 = measuresTable.AddMeasure("% Approaching Expiration");
    m12.Expression = @"Measure %_Approaching_Expiration_ = COUNT(   CASE WHEN 'Table'[MAKT].'Table'[VALID_TO] > TO_DATE('2025-03-31',FORMAT('%Y-%m-%d')) THEN 'Table'[MAKT].'Table'[MATNR] END ) / COUNT('Table'[MARD].'Table'[MATNR])";
    m12.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m12.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 13: # Total Stocks
try {
    var m13 = measuresTable.AddMeasure("# Total Stocks");
    m13.Expression = @"Measure #_Total_Stocks = COUNT(DISTINCT 'Table'[MARC].'Table'[MATNR])";
    m13.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m13.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 14: Expired Stock Value
try {
    var m14 = measuresTable.AddMeasure("Expired Stock Value");
    m14.Expression = @"Measure Expired_Stock_Value = COUNT(   CASE WHEN 'Table'[MAKT].'Table'[VALID_TO] < TO_DATE('2025-03-31',FORMAT('%Y-%m-%d')) THEN 'Table'[MAKT].'Table'[MATNR] END )*1000";
    m14.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m14.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 15: no change count
try {
    var m15 = measuresTable.AddMeasure("no change count");
    m15.Expression = @"Measure no_change_count = COUNT(DISTINCT CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] >= 2133 && 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] <= 2887 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END)";
    m15.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m15.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 16: order less count
try {
    var m16 = measuresTable.AddMeasure("order less count");
    m16.Expression = @"Measure order_less_count = COUNT(DISTINCT CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] < 2133 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END)";
    m16.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m16.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 17: order more count
try {
    var m17 = measuresTable.AddMeasure("order more count");
    m17.Expression = @"Measure order_more_count = COUNT(DISTINCT CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] > 2887 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END)";
    m17.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m17.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 18: order less %
try {
    var m18 = measuresTable.AddMeasure("order less %");
    m18.Expression = @"Measure order_less_% = COUNT(CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] < 2133 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END) / COUNT('Table'[Future_Sheet1].'Table'[MATERIAL])";
    m18.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m18.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 19: no change %
try {
    var m19 = measuresTable.AddMeasure("no change %");
    m19.Expression = @"Measure no_change_% = COUNT(CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] >= 2133 && 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] <= 2887 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END) / COUNT('Table'[Future_Sheet1].'Table'[MATERIAL])";
    m19.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m19.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 20: order more %
try {
    var m20 = measuresTable.AddMeasure("order more %");
    m20.Expression = @"Measure order_more_%_ = COUNT(CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] > 2887 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END) / COUNT('Table'[Future_Sheet1].'Table'[MATERIAL])";
    m20.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m20.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 21: count material
try {
    var m21 = measuresTable.AddMeasure("count material");
    m21.Expression = @"Measure count_material = COUNT(DISTINCT 'Table'[Future_Sheet1].'Table'[MATERIAL])";
    m21.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m21.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 22: % Order less Recommendation
try {
    var m22 = measuresTable.AddMeasure("% Order less Recommendation");
    m22.Expression = @"Measure %_Order_less_Recommendation = SUM(   CASE     WHEN       'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND]       <       2133     THEN       1     ELSE       0   END ) / COUNT_TABLE ( 'Table'[Future_Sheet1] )";
    m22.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m22.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 23: % Order more Recommendation
try {
    var m23 = measuresTable.AddMeasure("% Order more Recommendation");
    m23.Expression = @"Measure %_Order_more_Recommendation = SUM(   CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] > 2887 THEN 1 else 0   END ) / COUNT_TABLE ( 'Table'[Future_Sheet1] )";
    m23.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m23.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 24: # Total Forecasted Demand
try {
    var m24 = measuresTable.AddMeasure("# Total Forecasted Demand");
    m24.Expression = @"Measure #_Total_Forecasted_Demand = SUM('Table'[Future_Sheet1].'Table'[FORECAST_DEMAND])";
    m24.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m24.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 25: Top 10 materials
try {
    var m25 = measuresTable.AddMeasure("Top 10 materials");
    m25.Expression = @"Measure Top_10_materials = INDEX_ORDER(     PU_SUM(         DOMAIN_TABLE('Table'[Future_Sheet1].'Table'[MATERIAL_DESC]),         'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND]               ),     DESC )";
    m25.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m25.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 26: Top 10 Stores
try {
    var m26 = measuresTable.AddMeasure("Top 10 Stores");
    m26.Expression = @"Measure Top_10_Stores = INDEX_ORDER(     PU_SUM(         DOMAIN_TABLE('Table'[Future_Sheet1].'Table'[STORE]),         'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND]               ),     DESC )";
    m26.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m26.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 27: % Even - Driven Demand
try {
    var m27 = measuresTable.AddMeasure("% Even - Driven Demand");
    m27.Expression = @"Measure %_Even_-_Driven_Demand = (     (         AVERAGE(CASE WHEN 'Table'[Future_Sheet1].'Table'[EVENT_NEARBY] = 1 THEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] ELSE NULL END)     )     /     (         AVERAGE(CASE WHEN 'Table'[Future_Sheet1].'Table'[EVENT_NEARBY] = 0 THEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] ELSE NULL END)     ) - 1)";
    m27.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m27.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 28: Weekend vs weekday
try {
    var m28 = measuresTable.AddMeasure("Weekend vs weekday");
    m28.Expression = @"Measure Weekend_vs_weekday = (     (         AVERAGE(CASE WHEN 'Table'[Future_Sheet1].'Table'[DOW] IN (6, 7) THEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] ELSE NULL END)     )     /     (         AVERAGE(CASE WHEN 'Table'[Future_Sheet1].'Table'[DOW] IN (1, 2, 3, 4, 5) THEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] ELSE NULL END)     ) - 1)";
    m28.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m28.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 29: Excess Stock Filter
try {
    var m29 = measuresTable.AddMeasure("Excess Stock Filter");
    m29.Expression = @"Measure Excess_Stock_Filter = FILTER KPI('Table'[kpi_excess_stock_value]) > 0;";
    m29.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m29.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 30: Active Stock Filter
try {
    var m30 = measuresTable.AddMeasure("Active Stock Filter");
    m30.Expression = @"Measure Active_Stock_Filter = FILTER KPI('Table'[kpi_active_stock_value]) > 0;";
    m30.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m30.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 31: Under Stock Filter
try {
    var m31 = measuresTable.AddMeasure("Under Stock Filter");
    m31.Expression = @"Measure Under_Stock_Filter = FILTER KPI('Table'[kpi_under_stock_value]) > 0;";
    m31.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m31.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 32: Filter out null values
try {
    var m32 = measuresTable.AddMeasure("Filter out null values");
    m32.Expression = @"Measure Filter_out_null_values = FILTER (CASE WHEN BIND('Table'[MARC], 'Table'[MAKT].'Table'[WAREHOUSE_ID]) IS ! NULL THEN 'Table'[MARC].'Table'[MATNR] END ) = 1;";
    m32.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m32.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 33: TOP 10 MATERIALS
try {
    var m33 = measuresTable.AddMeasure("TOP 10 MATERIALS");
    m33.Expression = @"Measure TOP_10_MATERIALS = FILTER KPI('Table'[kpi_top_10_materials]) <= 10;";
    m33.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m33.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 34: Top 10 Stores
try {
    var m34 = measuresTable.AddMeasure("Top 10 Stores");
    m34.Expression = @"Measure Top_10_Stores = FILTER KPI('Table'[kpi_top_10_stores]) <= 10;";
    m34.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m34.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Measure 35: Nwll ex
try {
    var m35 = measuresTable.AddMeasure("Nwll ex");
    m35.Expression = @"Measure Nwll_ex = FILTER 'Table'[MAKT].'Table'[WAREHOUSE_ID] IS ! NULL";
    m35.Description = @"Translated from Celonis: Rule-based fallback (LLM failed: Error code: 429 - {'error': {'message': 'Rate limit reached for mod";
    m35.DisplayFolder = "Celonis KPIs";
} catch {
    // Measure might already exist
}

// Save changes
SaveChanges();