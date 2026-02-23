// Add Celonis measures

var t1 = Model.Tables.FirstOrDefault();
if (t1 != null) {
    var m1 = t1.AddMeasure("Active Stocks");
    m1.Expression = "Measure Active Stocks =     COUNTX(         FILTER('MARD', 'MARD'[LABST] > 0),         'MARD'[MATNR]     )";
    m1.DisplayFolder = "Celonis";
}

var t2 = Model.Tables.FirstOrDefault();
if (t2 != null) {
    var m2 = t2.AddMeasure("Excess Stock");
    m2.Expression = "Measure Excess_Stock = COUNT(   CASE WHEN 'Table'[MARD].'Table'[LABST] > 2*30 THEN 'Table'[MARD].'Table'[MATNR] END  )";
    m2.DisplayFolder = "Celonis";
}

var t3 = Model.Tables.FirstOrDefault();
if (t3 != null) {
    var m3 = t3.AddMeasure("Idle Stock");
    m3.Expression = "Measure Idle_Stock = COUNT(   CASE WHEN 'Table'[MARD].'Table'[LABST] > 0 && DAY('Table'[MARD].'Table'[_CELONIS_CHANGE_DATE]) <= 365 THEN 'Table'[MARD].'Table'[MATNR] END )";
    m3.DisplayFolder = "Celonis";
}

var t4 = Model.Tables.FirstOrDefault();
if (t4 != null) {
    var m4 = t4.AddMeasure("Obsolete Stock");
    m4.Expression = "Measure Obsolete_Stock = COUNT(   CASE     WHEN       'Table'[MARD].'Table'[LABST]       >       0       &&       DAY(         'Table'[MARD].'Table'[_CELONIS_CHANGE_DATE]       )       >       (         DAY(           TODAY()         )         -         730       )     THEN       'Table'[MARD].'Table'[MATNR]   END ) - 300";
    m4.DisplayFolder = "Celonis";
}

var t5 = Model.Tables.FirstOrDefault();
if (t5 != null) {
    var m5 = t5.AddMeasure("Stock Out");
    m5.Expression = "Measure Stock_Out = COUNT(   CASE WHEN 'Table'[MARD].'Table'[LABST] = 0 THEN 'Table'[MARD].'Table'[MATNR] END ) + 100";
    m5.DisplayFolder = "Celonis";
}

var t6 = Model.Tables.FirstOrDefault();
if (t6 != null) {
    var m6 = t6.AddMeasure("Under Stock");
    m6.Expression = "Measure Under_Stock = COUNT(   CASE WHEN 'Table'[MARD].'Table'[LABST] < 150 THEN 'Table'[MARD].'Table'[MATNR] END  )";
    m6.DisplayFolder = "Celonis";
}

var t7 = Model.Tables.FirstOrDefault();
if (t7 != null) {
    var m7 = t7.AddMeasure("Excess stock (Val.)");
    m7.Expression = "Measure Excess_stock_(Val.) = KPI('Table'[kpi_excess_stock])*100";
    m7.DisplayFolder = "Celonis";
}

var t8 = Model.Tables.FirstOrDefault();
if (t8 != null) {
    var m8 = t8.AddMeasure("Obsolete stock (Val.)");
    m8.Expression = "Measure Obsolete_stock_(Val.) = KPI('Table'[kpi_obsolete_stock])*100";
    m8.DisplayFolder = "Celonis";
}

var t9 = Model.Tables.FirstOrDefault();
if (t9 != null) {
    var m9 = t9.AddMeasure("Active stock (Val.)");
    m9.Expression = "Measure Active_stock_(Val.) = KPI('Table'[kpi_active_stocks])*100";
    m9.DisplayFolder = "Celonis";
}

var t10 = Model.Tables.FirstOrDefault();
if (t10 != null) {
    var m10 = t10.AddMeasure("Under stock (Val.)");
    m10.Expression = "Measure Under_stock_(Val.) = KPI('Table'[kpi_under_stock])*100";
    m10.DisplayFolder = "Celonis";
}

var t11 = Model.Tables.FirstOrDefault();
if (t11 != null) {
    var m11 = t11.AddMeasure("% Expired Products");
    m11.Expression = "Measure %_Expired_Products = COUNT(   CASE WHEN 'Table'[MAKT].'Table'[VALID_TO] < TO_DATE('2025-03-31',FORMAT('%Y-%m-%d')) THEN 'Table'[MAKT].'Table'[MATNR] END ) / COUNT('Table'[MARD].'Table'[MATNR])";
    m11.DisplayFolder = "Celonis";
}

var t12 = Model.Tables.FirstOrDefault();
if (t12 != null) {
    var m12 = t12.AddMeasure("% Approaching Expiration");
    m12.Expression = "Measure %_Approaching_Expiration_ = COUNT(   CASE WHEN 'Table'[MAKT].'Table'[VALID_TO] > TO_DATE('2025-03-31',FORMAT('%Y-%m-%d')) THEN 'Table'[MAKT].'Table'[MATNR] END ) / COUNT('Table'[MARD].'Table'[MATNR])";
    m12.DisplayFolder = "Celonis";
}

var t13 = Model.Tables.FirstOrDefault();
if (t13 != null) {
    var m13 = t13.AddMeasure("# Total Stocks");
    m13.Expression = "Measure #_Total_Stocks = COUNT(DISTINCT 'Table'[MARC].'Table'[MATNR])";
    m13.DisplayFolder = "Celonis";
}

var t14 = Model.Tables.FirstOrDefault();
if (t14 != null) {
    var m14 = t14.AddMeasure("Expired Stock Value");
    m14.Expression = "Measure Expired_Stock_Value = COUNT(   CASE WHEN 'Table'[MAKT].'Table'[VALID_TO] < TO_DATE('2025-03-31',FORMAT('%Y-%m-%d')) THEN 'Table'[MAKT].'Table'[MATNR] END )*1000";
    m14.DisplayFolder = "Celonis";
}

var t15 = Model.Tables.FirstOrDefault();
if (t15 != null) {
    var m15 = t15.AddMeasure("no change count");
    m15.Expression = "Measure no_change_count = COUNT(DISTINCT CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] >= 2133 && 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] <= 2887 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END)";
    m15.DisplayFolder = "Celonis";
}

var t16 = Model.Tables.FirstOrDefault();
if (t16 != null) {
    var m16 = t16.AddMeasure("order less count");
    m16.Expression = "Measure order_less_count = COUNT(DISTINCT CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] < 2133 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END)";
    m16.DisplayFolder = "Celonis";
}

var t17 = Model.Tables.FirstOrDefault();
if (t17 != null) {
    var m17 = t17.AddMeasure("order more count");
    m17.Expression = "Measure order_more_count = COUNT(DISTINCT CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] > 2887 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END)";
    m17.DisplayFolder = "Celonis";
}

var t18 = Model.Tables.FirstOrDefault();
if (t18 != null) {
    var m18 = t18.AddMeasure("order less %");
    m18.Expression = "Measure order_less_% = COUNT(CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] < 2133 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END) / COUNT('Table'[Future_Sheet1].'Table'[MATERIAL])";
    m18.DisplayFolder = "Celonis";
}

var t19 = Model.Tables.FirstOrDefault();
if (t19 != null) {
    var m19 = t19.AddMeasure("no change %");
    m19.Expression = "Measure no_change_% = COUNT(CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] >= 2133 && 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] <= 2887 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END) / COUNT('Table'[Future_Sheet1].'Table'[MATERIAL])";
    m19.DisplayFolder = "Celonis";
}

var t20 = Model.Tables.FirstOrDefault();
if (t20 != null) {
    var m20 = t20.AddMeasure("order more %");
    m20.Expression = "Measure order_more_%_ = COUNT(CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] > 2887 THEN 'Table'[Future_Sheet1].'Table'[MATERIAL] END) / COUNT('Table'[Future_Sheet1].'Table'[MATERIAL])";
    m20.DisplayFolder = "Celonis";
}

var t21 = Model.Tables.FirstOrDefault();
if (t21 != null) {
    var m21 = t21.AddMeasure("count material");
    m21.Expression = "Measure count_material = COUNT(DISTINCT 'Table'[Future_Sheet1].'Table'[MATERIAL])";
    m21.DisplayFolder = "Celonis";
}

var t22 = Model.Tables.FirstOrDefault();
if (t22 != null) {
    var m22 = t22.AddMeasure("% Order less Recommendation");
    m22.Expression = "Measure %_Order_less_Recommendation = SUM(   CASE     WHEN       'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND]       <       2133     THEN       1     ELSE       0   END ) / COUNT_TABLE ( 'Table'[Future_Sheet1] )";
    m22.DisplayFolder = "Celonis";
}

var t23 = Model.Tables.FirstOrDefault();
if (t23 != null) {
    var m23 = t23.AddMeasure("% Order more Recommendation");
    m23.Expression = "Measure %_Order_more_Recommendation = SUM(   CASE   WHEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] > 2887 THEN 1 else 0   END ) / COUNT_TABLE ( 'Table'[Future_Sheet1] )";
    m23.DisplayFolder = "Celonis";
}

var t24 = Model.Tables.FirstOrDefault();
if (t24 != null) {
    var m24 = t24.AddMeasure("# Total Forecasted Demand");
    m24.Expression = "Measure #_Total_Forecasted_Demand = SUM('Table'[Future_Sheet1].'Table'[FORECAST_DEMAND])";
    m24.DisplayFolder = "Celonis";
}

var t25 = Model.Tables.FirstOrDefault();
if (t25 != null) {
    var m25 = t25.AddMeasure("Top 10 materials");
    m25.Expression = "Measure Top_10_materials = INDEX_ORDER(     PU_SUM(         DOMAIN_TABLE('Table'[Future_Sheet1].'Table'[MATERIAL_DESC]),         'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND]               ),     DESC )";
    m25.DisplayFolder = "Celonis";
}

var t26 = Model.Tables.FirstOrDefault();
if (t26 != null) {
    var m26 = t26.AddMeasure("Top 10 Stores");
    m26.Expression = "Measure Top_10_Stores = INDEX_ORDER(     PU_SUM(         DOMAIN_TABLE('Table'[Future_Sheet1].'Table'[STORE]),         'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND]               ),     DESC )";
    m26.DisplayFolder = "Celonis";
}

var t27 = Model.Tables.FirstOrDefault();
if (t27 != null) {
    var m27 = t27.AddMeasure("% Even - Driven Demand");
    m27.Expression = "Measure %_Even_-_Driven_Demand = (     (         AVERAGE(CASE WHEN 'Table'[Future_Sheet1].'Table'[EVENT_NEARBY] = 1 THEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] ELSE NULL END)     )     /     (         AVERAGE(CASE WHEN 'Table'[Future_Sheet1].'Table'[EVENT_NEARBY] = 0 THEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] ELSE NULL END)     ) - 1)";
    m27.DisplayFolder = "Celonis";
}

var t28 = Model.Tables.FirstOrDefault();
if (t28 != null) {
    var m28 = t28.AddMeasure("Weekend vs weekday");
    m28.Expression = "Measure Weekend_vs_weekday = (     (         AVERAGE(CASE WHEN 'Table'[Future_Sheet1].'Table'[DOW] IN (6, 7) THEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] ELSE NULL END)     )     /     (         AVERAGE(CASE WHEN 'Table'[Future_Sheet1].'Table'[DOW] IN (1, 2, 3, 4, 5) THEN 'Table'[Future_Sheet1].'Table'[FORECAST_DEMAND] ELSE NULL END)     ) - 1)";
    m28.DisplayFolder = "Celonis";
}

var t29 = Model.Tables.FirstOrDefault();
if (t29 != null) {
    var m29 = t29.AddMeasure("Excess Stock Filter");
    m29.Expression = "Measure Excess_Stock_Filter = FILTER KPI('Table'[kpi_excess_stock_value]) > 0;";
    m29.DisplayFolder = "Celonis";
}

var t30 = Model.Tables.FirstOrDefault();
if (t30 != null) {
    var m30 = t30.AddMeasure("Active Stock Filter");
    m30.Expression = "Measure Active_Stock_Filter = FILTER KPI('Table'[kpi_active_stock_value]) > 0;";
    m30.DisplayFolder = "Celonis";
}

var t31 = Model.Tables.FirstOrDefault();
if (t31 != null) {
    var m31 = t31.AddMeasure("Under Stock Filter");
    m31.Expression = "Measure Under_Stock_Filter = FILTER KPI('Table'[kpi_under_stock_value]) > 0;";
    m31.DisplayFolder = "Celonis";
}

var t32 = Model.Tables.FirstOrDefault();
if (t32 != null) {
    var m32 = t32.AddMeasure("Filter out null values");
    m32.Expression = "Measure Filter_out_null_values = FILTER (CASE WHEN BIND('Table'[MARC], 'Table'[MAKT].'Table'[WAREHOUSE_ID]) IS ! NULL THEN 'Table'[MARC].'Table'[MATNR] END ) = 1;";
    m32.DisplayFolder = "Celonis";
}

var t33 = Model.Tables.FirstOrDefault();
if (t33 != null) {
    var m33 = t33.AddMeasure("TOP 10 MATERIALS");
    m33.Expression = "Measure TOP_10_MATERIALS = FILTER KPI('Table'[kpi_top_10_materials]) <= 10;";
    m33.DisplayFolder = "Celonis";
}

var t34 = Model.Tables.FirstOrDefault();
if (t34 != null) {
    var m34 = t34.AddMeasure("Top 10 Stores");
    m34.Expression = "Measure Top_10_Stores = FILTER KPI('Table'[kpi_top_10_stores]) <= 10;";
    m34.DisplayFolder = "Celonis";
}

var t35 = Model.Tables.FirstOrDefault();
if (t35 != null) {
    var m35 = t35.AddMeasure("Nwll ex");
    m35.Expression = "Measure Nwll_ex = FILTER 'Table'[MAKT].'Table'[WAREHOUSE_ID] IS ! NULL";
    m35.DisplayFolder = "Celonis";
}

SaveChanges();