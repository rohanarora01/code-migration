# PQL to DAX Reference Guide

## Overview

This guide provides a comprehensive mapping between Celonis PQL (Process Query Language) and Power BI DAX (Data Analysis Expressions).

---

## Basic Aggregations

### COUNT Functions

| PQL | DAX | Description |
|-----|-----|-------------|
| `COUNT("table"."column")` | `COUNT('table'[column])` | Count non-null values |
| `COUNT(DISTINCT "table"."column")` | `DISTINCTCOUNT('table'[column])` | Count unique values |
| `COUNT_TABLE("table")` | `COUNTROWS('table')` | Count table rows |

**Examples:**

```pql
-- PQL
COUNT("MARD"."MATNR")
```
```dax
-- DAX
COUNT('MARD'[MATNR])
```

```pql
-- PQL
COUNT(DISTINCT "MARD"."MATNR")
```
```dax
-- DAX
DISTINCTCOUNT('MARD'[MATNR])
```

---

### SUM Functions

| PQL | DAX | Description |
|-----|-----|-------------|
| `SUM("table"."column")` | `SUM('table'[column])` | Sum of values |
| `SUM(CASE WHEN condition THEN value END)` | `CALCULATE(SUM(...), condition)` | Conditional sum |

**Examples:**

```pql
-- PQL
SUM("MARD"."LABST")
```
```dax
-- DAX
SUM('MARD'[LABST])
```

---

### AVG / Average

| PQL | DAX | Description |
|-----|-----|-------------|
| `AVG("table"."column")` | `AVERAGE('table'[column])` | Average of values |

**Examples:**

```pql
-- PQL
AVG("EKPO"."NETWR")
```
```dax
-- DAX
AVERAGE('EKPO'[NETWR])
```

---

### MIN / MAX

| PQL | DAX | Description |
|-----|-----|-------------|
| `MIN("table"."column")` | `MIN('table'[column])` | Minimum value |
| `MAX("table"."column")` | `MAX('table'[column])` | Maximum value |

---

## Conditional Logic

### CASE WHEN

PQL uses SQL-style CASE WHEN, DAX uses IF or SWITCH.

| PQL | DAX | Description |
|-----|-----|-------------|
| `CASE WHEN cond THEN val END` | `IF(cond, val, BLANK())` | Single condition |
| `CASE WHEN c1 THEN v1 ELSE v2 END` | `IF(c1, v1, v2)` | With else |
| `CASE WHEN c1 THEN v1 WHEN c2 THEN v2 END` | `SWITCH(TRUE(), c1, v1, c2, v2)` | Multiple conditions |

**Examples:**

```pql
-- PQL - Simple condition
COUNT(CASE WHEN "MARD"."LABST" > 0 THEN "MARD"."MATNR" END)
```
```dax
-- DAX
CALCULATE(
    DISTINCTCOUNT('MARD'[MATNR]),
    'MARD'[LABST] > 0
)
```

---

## KPI References

### Referencing Other KPIs

| PQL | DAX | Description |
|-----|-----|-------------|
| `KPI("KPI Name")` | `[KPI Name]` | Reference another measure |
| `KPI("KPI") * 2` | `[KPI] * 2` | KPI with arithmetic |
| `KPI("KPI1") + KPI("KPI2")` | `[KPI1] + [KPI2]` | Combine KPIs |

**Examples:**

```pql
-- PQL
KPI("Total Sales") * 1.1
```
```dax
-- DAX
[Total Sales] * 1.1
```

---

## Filters

### FILTER KPI

| PQL | DAX | Description |
|-----|-----|-------------|
| `FILTER KPI("KPI") > 10` | `IF([KPI] > 10, 1, 0)` | Filter by KPI value |

**Examples:**

```pql
-- PQL - Filter condition
FILTER KPI("Delivery Performance") > 0.95
```
```dax
-- DAX
IF([Delivery Performance] > 0.95, 1, 0)
```

---

### FILTER with IS NOT NULL

| PQL | DAX | Description |
|-----|-----|-------------|
| `FILTER "table"."col" IS NOT NULL` | `IF(NOT(ISBLANK('table'[col])), 1, 0)` | Check not null |

---

### FILTER BIND

| PQL | DAX | Description |
|-----|-----|-------------|
| `FILTER BIND("T1", "T2"."col")` | `IF(NOT(ISBLANK('T2'[col])), 1, 0)` | Bind tables |

---

## Date Functions

### Current Date

| PQL | DAX | Description |
|-----|-----|-------------|
| `TODAY()` | `TODAY()` | Current date |
| `NOW()` | `NOW()` | Current datetime |

### Date Differences

| PQL | DAX | Description |
|-----|-----|-------------|
| `DAY("table"."date_col")` | `DAY('table'[date_col])` | Day of month |
| `DATEDIFF(day, d1, d2)` | `DATEDIFF(d1, d2, DAY)` | Days between dates |

**Examples:**

```pql
-- PQL - Days since order
DATEDIFF(day, "VBAK"."ERDAT", TODAY())
```
```dax
-- DAX
DATEDIFF('VBAK'[ERDAT], TODAY(), DAY)
```

---

### Date Parsing

| PQL | DAX | Description |
|-----|-----|-------------|
| `TO_DATE('2024-01-01', 'yyyy-mm-dd')` | `DATE(2024, 1, 1)` | Create date |
| `YEAR("table"."date")` | `YEAR('table'[date])` | Extract year |
| `MONTH("table"."date")` | `MONTH('table'[date])` | Extract month |

---

## PU Functions (Pull-Up)

PU functions in PQL aggregate data to a different granularity.

### PU_SUM

| PQL | DAX | Description |
|-----|-----|-------------|
| `PU_SUM("child", "parent"."value")` | Use RELATED or SUMMARIZE | Sum child to parent |

**Examples:**

```pql
-- PQL - Sum order values to customer level
PU_SUM("Orders", "Customers"."OrderValue")
```
```dax
-- DAX - Using RELATED (if relationship exists)
SUMX(
    RELATEDTABLE('Orders'),
    'Orders'[OrderValue]
)
```

---

### PU_COUNT

| PQL | DAX | Description |
|-----|-----|-------------|
| `PU_COUNT("child", "parent"."id")` | Use COUNTROWS with RELATEDTABLE | Count child rows |

---

### DOMAIN_TABLE

| PQL | DAX | Description |
|-----|-----|-------------|
| `DOMAIN_TABLE("table"."col")` | `VALUES('table'[col])` | Get distinct values |

---

## RANKING Functions

### INDEX_ORDER

| PQL | DAX | Description |
|-----|-----|-------------|
| `INDEX_ORDER(expr, ASC/DESC)` | `RANKX` or custom ranking | Rank by expression |

**Examples:**

```pql
-- PQL - Rank customers by sales
INDEX_ORDER(PU_SUM("Orders", "Customers"."Sales"), DESC)
```
```dax
-- DAX - Rank customers by sales
RANKX(
    ALL('Customers'),
    CALCULATE(SUM('Orders'[Sales])),
    ,
    DESC
)
```

---

## Ratios and Percentages

### Division with NULL Handling

| PQL | DAX | Description |
|-----|-----|-------------|
| `a / b` | `DIVIDE(a, b, 0)` | Safe division |
| `a / NULLIF(b, 0)` | `DIVIDE(a, b, 0)` | Avoid divide by zero |

**Examples:**

```pql
-- PQL - Calculate ratio
COUNT(CASE WHEN condition THEN 1 END) / COUNT_TABLE("table")
```
```dax
-- DAX
DIVIDE(
    CALCULATE(COUNT('table'[ID]), condition),
    COUNTROWS('table'),
    0
)
```

---

## String Functions

### String Operations

| PQL | DAX | Description |
|-----|-----|-------------|
| `CONCAT("a", "b")` | `"a" & "b"` | Concatenate |
| `SUBSTRING("text", 1, 3)` | `LEFT("text", 3)` | Extract substring |
| `UPPER("text")` | `UPPER("text")` | Uppercase |
| `LOWER("text")` | `LOWER("text")` | Lowercase |

---

## Advanced Patterns

### Year-to-Date

```pql
-- PQL
SUM(CASE WHEN "table"."date" >= DATE_TRUNC('year', TODAY()) 
         THEN "table"."value" END)
```
```dax
-- DAX
TOTALYTD(SUM('table'[value]), 'table'[date])
```

### Running Total

```pql
-- PQL - Requires window functions
SUM("value") OVER (ORDER BY "date")
```
```dax
-- DAX
CALCULATE(
    SUM('table'[value]),
    FILTER(
        ALL('table'[date]),
        'table'[date] <= MAX('table'[date])
    )
)
```

### Distinct Count with Condition

```pql
-- PQL
COUNT(DISTINCT CASE WHEN "table"."value" > 0 
                    THEN "table"."id" END)
```
```dax
-- DAX
CALCULATE(
    DISTINCTCOUNT('table'[id]),
    'table'[value] > 0
)
```

---

## Translation Limitations

### PQL Features Without Direct DAX Equivalent

| PQL Feature | DAX Alternative | Notes |
|-------------|-----------------|-------|
| Pull-up with complex domains | SUMMARIZE + ADDCOLUMNS | More verbose |
| Process-specific functions | Custom measures | Need manual implementation |
| Event-based aggregations | Time intelligence | Different approach |

### Manual Translation Required

Some complex PQL formulas require manual rewriting in DAX:

1. **Multi-level PU functions**: May need calculated tables
2. **Complex process flows**: Need relationship modeling
3. **Custom process operators**: Implement as DAX patterns

---

## Best Practices

### Performance

1. **Use simple aggregations** when possible
2. **Avoid nested CALCULATE** in DAX
3. **Use variables** in complex DAX formulas

**Example:**
```dax
-- Good - Using variables
VAR TotalSales = SUM('Sales'[Amount])
VAR TotalCost = SUM('Sales'[Cost])
RETURN
    DIVIDE(TotalSales - TotalCost, TotalSales, 0)
```

### Readability

1. **Add comments** to complex formulas
2. **Use measure names** that describe the business logic
3. **Group related measures** in display folders

---

## Quick Reference Card

### Common Translations

```
PQL                            DAX
────────────────────────────────────────────────────────
COUNT("T"."C")                 COUNT('T'[C])
COUNT(DISTINCT "T"."C")        DISTINCTCOUNT('T'[C])
SUM("T"."C")                   SUM('T'[C])
AVG("T"."C")                   AVERAGE('T'[C])
KPI("Name")                    [Name]
TODAY()                        TODAY()
CASE WHEN X THEN Y END         IF(X, Y, BLANK())
FILTER KPI("K") > 10           IF([K] > 10, 1, 0)
PU_SUM("Child", "Parent")      SUMX(RELATEDTABLE('Child'), 'Child'[Value])
INDEX_ORDER(expr, DESC)        RANKX(ALL('Table'), expr, , DESC)
```

---

## Resources

- [DAX Function Reference](https://docs.microsoft.com/en-us/dax/dax-function-reference)
- [Celonis PQL Documentation](https://celonis.github.io/pql/)
- [DAX Patterns](https://www.daxpatterns.com/)
