-- Celonis Data Model Transformations
-- Generated: 2026-02-17T22:53:22.156345
-- Total: 76 transformations

-- ============================================
-- Transformation: test
-- Type: CREATE_TABLE
-- Source: 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
-- ============================================
-- DROP AND RECREATE ALL 6 EVENT TABLES
-- ============================================

DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade";

-- PRCreated
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated" AS
SELECT
    'PRCreated_' || "PurchaseRequisitionID" AS "ID",
    "PRCreatedDate" AS "Time",
    "PurchaseOrderID" AS "Procurement",
    "MaterialID" AS "MaterialsSheet"
FROM (
    SELECT 
        "PurchaseRequisitionID",
        "PRCreatedDate",
        "PurchaseOrderID",
        "MaterialID",
        ROW_NUMBER() OVER (PARTITION BY "PurchaseRequisitionID" ORDER BY "PRCreatedDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "PRCreatedDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- POCreated
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated" AS
SELECT
    'POCreated_' || "PurchaseOrderID" AS "ID",
    "POCreatedDate" AS "Time",
    "PurchaseOrderID" AS "Procurement",
    "MaterialID" AS "MaterialsSheet",
    "Plant" AS "Warehouses",
    "MaterialID" AS "Inventory",
    "PurchaseOrderID" AS "StockManagement"
FROM (
    SELECT 
        "PurchaseOrderID",
        "POCreatedDate",
        "MaterialID",
        "Plant",
        ROW_NUMBER() OVER (PARTITION BY "PurchaseOrderID" ORDER BY "POCreatedDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "POCreatedDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- POApproved
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved" AS
SELECT
    'POApproved_' || "PurchaseOrderID" AS "ID",
    "POApprovedDate" AS "Time",
    "PurchaseOrderID" AS "Procurement"
FROM (
    SELECT 
        "PurchaseOrderID",
        "POApprovedDate",
        ROW_NUMBER() OVER (PARTITION BY "PurchaseOrderID" ORDER BY "POApprovedDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "POApprovedDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- GoodsReceiptPosted
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted" AS
SELECT
    'GRPosted_' || "GoodsReceiptID" AS "ID",
    "GRPostingDate" AS "Time",
    "PurchaseOrderID" AS "Procurement",
    "Plant" AS "Warehouses",
    "MaterialID" AS "Inventory",
    "GoodsReceiptID" AS "StockManagement"
FROM (
    SELECT 
        "GoodsReceiptID",
        "GRPostingDate",
        "PurchaseOrderID",
        "Plant",
        "MaterialID",
        ROW_NUMBER() OVER (PARTITION BY "GoodsReceiptID" ORDER BY "GRPostingDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "GRPostingDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- InvoiceReceived
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived" AS
SELECT
    'InvoiceReceived_' || "InvoiceID" AS "ID",
    "InvoicePostingDate" AS "Time",
    "PurchaseOrderID" AS "Procurement"
FROM (
    SELECT 
        "InvoiceID",
        "InvoicePostingDate",
        "PurchaseOrderID",
        ROW_NUMBER() OVER (PARTITION BY "InvoiceID" ORDER BY "InvoicePostingDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "InvoicePostingDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- PaymentMade
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade" AS
SELECT
    'PaymentMade_' || "PaymentID" AS "ID",
    "PaymentDate" AS "Time",
    "PurchaseOrderID" AS "Procurement"
FROM (
    SELECT 
        "PaymentID",
        "PaymentDate",
        "PurchaseOrderID",
        ROW_NUMBER() OVER (PARTITION BY "PaymentID" ORDER BY "PaymentDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "PaymentDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

SELECT 'PRCreated' AS EVENT, COUNT(*) AS ROWS 
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated"
UNION ALL
SELECT 'POCreated', COUNT(*) 
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated"
UNION ALL
SELECT 'POApproved', COUNT(*) 
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved"
UNION ALL
SELECT 'GRPosted', COUNT(*) 
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted"
UNION ALL
SELECT 'InvoiceReceived', COUNT(*) 
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived"
UNION ALL
SELECT 'PaymentMade', COUNT(*) 
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade";

SELECT COUNT(*) AS GR_SOURCE_COUNT
FROM <%=DATASOURCE:OCDM_SCHEMA%>."t_o_custom_Procurement"
WHERE GRPostingDate IS NOT NULL


DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated";
SELECT *
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_MaterialsSheet"
LIMIT 1

SELECT *
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Warehouses"
LIMIT 1

SELECT *
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Inventory"
LIMIT 1

SELECT COUNT(*) AS MATCHING_MATERIALS
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" p
INNER JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_MaterialsSheet" m
    ON p.MaterialID = m.ID
LIMIT 12

SELECT 
    'POCreated' AS EVENT,
    COUNT(*) AS ROWS,
    COUNT(DISTINCT "ID") AS UNIQUE_IDS,
    COUNT("Procurement_ID") AS HAS_PROCUREMENT,
    COUNT("MaterialsSheet_ID") AS HAS_MATERIALS,
    COUNT("Warehouses_ID") AS HAS_WAREHOUSES,
    COUNT("Inventory_ID") AS HAS_INVENTORY
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated"

UNION ALL

SELECT 
    'GRPosted',
    COUNT(*),
    COUNT(DISTINCT "ID"),
    COUNT("Procurement_ID"),
    0 AS HAS_MATERIALS,
    COUNT("Warehouses_ID"),
    COUNT("Inventory_ID")
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted";

DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted";

CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated" AS
SELECT
    'POCreated_' || p.PurchaseOrderID AS "ID",
    p.POCreatedDate AS "Time",
    p.ID AS "Procurement_ID",
    m.ID AS "MaterialsSheet_ID",
    p.ID AS "StockManagement_ID"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" p
LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_MaterialsSheet" m
    ON p.MaterialID = m.ID
WHERE p.POCreatedDate IS NOT NULL;

CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted" AS
SELECT
    'GRPosted_' || p.GoodsReceiptID AS "ID",
    p.GRPostingDate AS "Time",
    p.ID AS "Procurement_ID",
    w.ID AS "Warehouses_ID",
    p.ID AS "StockManagement_ID"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" p
LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Warehouses" w
    ON p.Plant = w.ID
WHERE p.GRPostingDate IS NOT NULL;

-- ============================================
-- Transformation: Manual Creation of Events
-- Type: CREATE_TABLE
-- Source: 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
-- ============================================
-- DROP AND RECREATE ALL 6 EVENT TABLES WITH CORRECT COLUMN NAMES
-- ============================================

DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade";

-- PRCreated
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated" AS
SELECT
    'PRCreated_' || "PurchaseRequisitionID" AS "ID",
    "PRCreatedDate" AS "Time",
    "ID" AS "Procurement_ID",
    "MaterialsSheet" AS "MaterialsSheet_ID"
FROM (
    SELECT 
        "PurchaseRequisitionID",
        "PRCreatedDate",
        "ID",
        "MaterialsSheet",
        ROW_NUMBER() OVER (PARTITION BY "PurchaseRequisitionID" ORDER BY "PRCreatedDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "PRCreatedDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- POCreated
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated" AS
SELECT
    'POCreated_' || "PurchaseOrderID" AS "ID",
    "POCreatedDate" AS "Time",
    "ID" AS "Procurement_ID",
    "MaterialsSheet" AS "MaterialsSheet_ID",
    "Warehouses" AS "Warehouses_ID",
    "MaterialsSheet" AS "Inventory_ID",
    "StockManagement" AS "StockManagement_ID"
FROM (
    SELECT 
        "PurchaseOrderID",
        "POCreatedDate",
        "ID",
        "MaterialsSheet",
        "Warehouses",
        "StockManagement",
        ROW_NUMBER() OVER (PARTITION BY "PurchaseOrderID" ORDER BY "POCreatedDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "POCreatedDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- POApproved
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved" AS
SELECT
    'POApproved_' || "PurchaseOrderID" AS "ID",
    "POApprovedDate" AS "Time",
    "ID" AS "Procurement_ID"
FROM (
    SELECT 
        "PurchaseOrderID",
        "POApprovedDate",
        "ID",
        ROW_NUMBER() OVER (PARTITION BY "PurchaseOrderID" ORDER BY "POApprovedDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "POApprovedDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- GoodsReceiptPosted
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted" AS
SELECT
    'GRPosted_' || "GoodsReceiptID" AS "ID",
    "GRPostingDate" AS "Time",
    "ID" AS "Procurement_ID",
    "Warehouses" AS "Warehouses_ID",
    "MaterialsSheet" AS "Inventory_ID",
    "StockManagement" AS "StockManagement_ID"
FROM (
    SELECT 
        "GoodsReceiptID",
        "GRPostingDate",
        "ID",
        "Warehouses",
        "MaterialsSheet",
        "StockManagement",
        ROW_NUMBER() OVER (PARTITION BY "GoodsReceiptID" ORDER BY "GRPostingDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "GRPostingDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- InvoiceReceived
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived" AS
SELECT
    'InvoiceReceived_' || "InvoiceID" AS "ID",
    "InvoicePostingDate" AS "Time",
    "ID" AS "Procurement_ID"
FROM (
    SELECT 
        "InvoiceID",
        "InvoicePostingDate",
        "ID",
        ROW_NUMBER() OVER (PARTITION BY "InvoiceID" ORDER BY "InvoicePostingDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "InvoicePostingDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- PaymentMade
CREATE TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade" AS
SELECT
    'PaymentMade_' || "PaymentID" AS "ID",
    "PaymentDate" AS "Time",
    "ID" AS "Procurement_ID"
FROM (
    SELECT 
        "PaymentID",
        "PaymentDate",
        "ID",
        ROW_NUMBER() OVER (PARTITION BY "PaymentID" ORDER BY "PaymentDate") AS NUM
    FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement"
    WHERE "PaymentDate" IS NOT NULL
) clean_data
WHERE NUM = 1;

-- ============================================
-- Transformation: De-duplication
-- Type: SELECT_QUERY
-- Source: MARD_dummy2, O2C_MAKT, StoreDeli
-- Target: 
-- ============================================
SELECT
    "ID",
    COUNT("ID") AS "ID_Count"
FROM (
    SELECT
        'StockManagement_' || "MARD"."MATNR" || "O2C_MAKT"."WAREHOUSE_ID" || CAST("MARD"."WERKS" AS VARCHAR) AS "ID"
    FROM "MARD_dummy2" AS "MARD"
        LEFT JOIN "O2C_MAKT"
        ON "MARD"."MATNR" = "O2C_MAKT"."MATNR"
        LEFT JOIN "StoreDeli"
        ON "MARD"."MATNR" = "StoreDeli"."MATNR"
    GROUP BY
        "O2C_MAKT"."SHELF_LIFE_BUCKET",
        "O2C_MAKT"."MAKTX",
        "MARD"."MATNR",
        "O2C_MAKT"."SHELF_LIFE",
        "MARD"."WERKS",
        "O2C_MAKT"."WAREHOUSE_ID"
) AS "GG"
GROUP BY
    "ID"
HAVING
    COUNT("ID") > 1;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_WeatherTrafficSheet1
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."CITY" AS VARCHAR(13)) AS "CITY",
    CAST("type_query"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("type_query"."TIMESTAMP" AS TIMESTAMP(6)) AS "TIMESTAMP",
    CAST("type_query"."WeatherEvent" AS VARCHAR(13)) AS "WeatherEvent",
    CAST("type_query"."TrafficCongestion" AS VARCHAR(6)) AS "TrafficCongestion",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT
            ((('Weather_'
                                    || "weather_traffic_Sheet1"."CITY") || "weather_traffic_Sheet1"."COUNTRY") || ("weather_traffic_Sheet1"."TIMESTAMP"::!VARCHAR)) AS "ID",
            "weather_traffic_Sheet1"."CITY" AS "CITY",
            "weather_traffic_Sheet1"."COUNTRY" AS "COUNTRY",
            "weather_traffic_Sheet1"."TIMESTAMP" AS "TIMESTAMP",
            "weather_traffic_Sheet1"."WEATHER_EVENT" AS "WeatherEvent",
            "weather_traffic_Sheet1"."TRAFFIC_CONGESTION" AS "TrafficCongestion",
            "weather_traffic_Sheet1"."epoch"
        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."weather_traffic_Sheet1" AS "weather_traffic_Sheet1") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_WeatherTrafficSheet1" AS SELECT
    CAST("t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2"."CITY" AS VARCHAR(13)) AS "CITY",
    CAST("t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2"."TIMESTAMP" AS TIMESTAMP(6)) AS "TIMESTAMP",
    CAST("t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2"."WeatherEvent" AS VARCHAR(13)) AS "WeatherEvent",
    CAST("t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2"."TrafficCongestion" AS VARCHAR(6)) AS "TrafficCongestion",
    CAST("t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2" AS "t_internal_o_custom_WeatherTrafficSheet1_9f2a14a2"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_WeatherTrafficSheet1_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_WeatherTrafficSheet1" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_WeatherTrafficSheet1_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_WeatherTrafficSheet1_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_WeatherTrafficSheet1_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_WeatherTrafficSheet1_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_WeatherTrafficSheet1";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_WeatherTrafficSheet1";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_WeatherTrafficSheet1_tmp" RENAME TO t_c_o_custom_WeatherTrafficSheet1;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Inventory
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Inventory_75c57fe8" AS SELECT CAST("type_query"."ID" AS VARCHAR(255)) AS "ID",
    CAST("type_query"."WarehouseId" AS VARCHAR(7)) AS "WarehouseId",
    CAST("type_query"."MaterialId" AS VARCHAR(9)) AS "MaterialId",
    CAST("type_query"."BatchId" AS VARCHAR(19)) AS "BatchId",
    CAST("type_query"."QuantityOnHand" AS BIGINT) AS "QuantityOnHand",
    CAST("type_query"."ManufacturingDate" AS TIMESTAMP(6)) AS "ManufacturingDate",
    CAST("type_query"."ExpirationDate" AS TIMESTAMP(6)) AS "ExpirationDate",
    CAST("type_query"."STATUS" AS VARCHAR(9)) AS "STATUS",
    CAST("type_query"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("type_query"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("type_query"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."WarehouseId" AS "WarehouseId",
            "attributes_query"."MaterialId" AS "MaterialId",
            "attributes_query"."BatchId" AS "BatchId",
            "attributes_query"."QuantityOnHand" AS "QuantityOnHand",
            "attributes_query"."ManufacturingDate" AS "ManufacturingDate",
            "attributes_query"."ExpirationDate" AS "ExpirationDate",
            "attributes_query"."STATUS" AS "STATUS",
            "attributes_query"."LastUpdatedTimestamp" AS "LastUpdatedTimestamp",
            "attributes_query"."Warehouses" AS "Warehouses_ID",
            "attributes_query"."MaterialsSheet" AS "MaterialsSheet_ID",
            "attributes_query"."epoch"
        FROM (SELECT ("inventory_Sheet1"."INVENTORY_ID"::!VARCHAR(255)) AS "ID",
                    "inventory_Sheet1"."WAREHOUSE_ID" AS "Warehouses",
                    "inventory_Sheet1"."MATERIAL_ID" AS "MaterialsSheet",
                    "inventory_Sheet1"."MATERIAL_ID" AS "MaterialId",
                    "inventory_Sheet1"."WAREHOUSE_ID" AS "WarehouseId",
                    "inventory_Sheet1"."BATCH_ID" AS "BatchId",
                    "inventory_Sheet1"."QUANTITY_ON_HAND" AS "QuantityOnHand",
                    "inventory_Sheet1"."MANUFACTURING_DATE" AS "ManufacturingDate",
                    "inventory_Sheet1"."EXPIRATION_DATE" AS "ExpirationDate",
                    "inventory_Sheet1"."STATUS" AS "STATUS",
                    "inventory_Sheet1"."LAST_UPDATED_TIMESTAMP" AS "LastUpdatedTimestamp",
                    "inventory_Sheet1"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."inventory_Sheet1" AS "inventory_Sheet1") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Inventory" AS SELECT
    CAST("t_internal_o_custom_Inventory_75c57fe8"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."WarehouseId" AS VARCHAR(7)) AS "WarehouseId",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."MaterialId" AS VARCHAR(9)) AS "MaterialId",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."BatchId" AS VARCHAR(19)) AS "BatchId",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."QuantityOnHand" AS BIGINT) AS "QuantityOnHand",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."ManufacturingDate" AS TIMESTAMP(6)) AS "ManufacturingDate",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."ExpirationDate" AS TIMESTAMP(6)) AS "ExpirationDate",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."STATUS" AS VARCHAR(9)) AS "STATUS",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID",
    CAST("t_internal_o_custom_Inventory_75c57fe8"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Inventory_75c57fe8" AS "t_internal_o_custom_Inventory_75c57fe8"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Inventory_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Inventory" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Inventory_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Inventory_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Inventory_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Inventory_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Inventory";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Inventory";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Inventory_tmp" RENAME TO t_c_o_custom_Inventory;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_StoreDelivery
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_StoreDelivery_a8542146" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."CreationTime" AS TIMESTAMP(6)) AS "CreationTime",
    CAST("type_query"."Variants" AS BIGINT) AS "Variants",
    CAST("type_query"."Organization" AS VARCHAR(80)) AS "Organization",
    CAST("type_query"."Customer" AS VARCHAR(80)) AS "Customer",
    CAST("type_query"."Region" AS VARCHAR(80)) AS "Region",
    CAST("type_query"."SD" AS VARCHAR(80)) AS "SD",
    CAST("type_query"."FC" AS VARCHAR(80)) AS "FC",
    CAST("type_query"."TRANS" AS VARCHAR(80)) AS "TRANS",
    CAST("type_query"."IT" AS VARCHAR(80)) AS "IT",
    CAST("type_query"."TourSix" AS VARCHAR(80)) AS "TourSix",
    CAST("type_query"."PickingZone" AS VARCHAR(80)) AS "PickingZone",
    CAST("type_query"."PlannedDeliveryA" AS VARCHAR(80)) AS "PlannedDeliveryA",
    CAST("type_query"."LatestArrivalTime" AS VARCHAR(80)) AS "LatestArrivalTime",
    CAST("type_query"."EarliestArrivalTime" AS VARCHAR(80)) AS "EarliestArrivalTime",
    CAST("type_query"."SOLDES" AS VARCHAR(80)) AS "SOLDES",
    CAST("type_query"."ACTArrivalStore" AS VARCHAR(80)) AS "ACTArrivalStore",
    CAST("type_query"."Status" AS VARCHAR(80)) AS "Status",
    CAST("type_query"."TimeWindow" AS VARCHAR(80)) AS "TimeWindow",
    CAST("type_query"."STARTPICKING" AS VARCHAR(80)) AS "STARTPICKING",
    CAST("type_query"."ENDPICKING" AS VARCHAR(80)) AS "ENDPICKING",
    CAST("type_query"."PickOnDocManual" AS VARCHAR(80)) AS "PickOnDocManual",
    CAST("type_query"."PickOnDockAutomatedA" AS VARCHAR(80)) AS "PickOnDockAutomatedA",
    CAST("type_query"."PickOnDockManualTMPA" AS VARCHAR(80)) AS "PickOnDockManualTMPA",
    CAST("type_query"."LOADINGTIMESTAMP" AS VARCHAR(80)) AS "LOADINGTIMESTAMP",
    CAST("type_query"."Time" AS VARCHAR(80)) AS "Time",
    CAST("type_query"."Store" AS VARCHAR(80)) AS "Store",
    CAST("type_query"."GROUPDECOMMANDE" AS VARCHAR(80)) AS "GROUPDECOMMANDE",
    CAST("type_query"."Tournee" AS VARCHAR(80)) AS "Tournee",
    CAST("type_query"."RANG" AS VARCHAR(80)) AS "RANG",
    CAST("type_query"."Lotnumber" AS VARCHAR(80)) AS "Lotnumber",
    CAST("type_query"."Dock" AS VARCHAR(80)) AS "Dock",
    CAST("type_query"."LoadingSeq" AS VARCHAR(80)) AS "LoadingSeq",
    CAST("type_query"."UnloadingSeq" AS VARCHAR(80)) AS "UnloadingSeq",
    CAST("type_query"."StartLoading" AS VARCHAR(80)) AS "StartLoading",
    CAST("type_query"."EndLoading" AS VARCHAR(80)) AS "EndLoading",
    CAST("type_query"."PlannedDepartureA" AS VARCHAR(80)) AS "PlannedDepartureA",
    CAST("type_query"."Holiday" AS VARCHAR(80)) AS "Holiday",
    CAST("type_query"."FluOutbreak" AS VARCHAR(80)) AS "FluOutbreak",
    CAST("type_query"."Traffic" AS VARCHAR(80)) AS "Traffic",
    CAST("type_query"."RouteChange" AS VARCHAR(80)) AS "RouteChange",
    CAST("type_query"."PickingActivitiesID_ID" AS VARCHAR) AS "PickingActivitiesID_ID",
    CAST("type_query"."DriverID_ID" AS VARCHAR) AS "DriverID_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."CreationTime" AS "CreationTime",
            "attributes_query"."Variants" AS "Variants",
            "attributes_query"."Organization" AS "Organization",
            "attributes_query"."Customer" AS "Customer",
            "attributes_query"."Region" AS "Region",
            "attributes_query"."SD" AS "SD",
            "attributes_query"."FC" AS "FC",
            "attributes_query"."TRANS" AS "TRANS",
            "attributes_query"."IT" AS "IT",
            "attributes_query"."TourSix" AS "TourSix",
            "attributes_query"."PickingZone" AS "PickingZone",
            "attributes_query"."PlannedDeliveryA" AS "PlannedDeliveryA",
            "attributes_query"."LatestArrivalTime" AS "LatestArrivalTime",
            "attributes_query"."EarliestArrivalTime" AS "EarliestArrivalTime",
            "attributes_query"."SOLDES" AS "SOLDES",
            "attributes_query"."ACTArrivalStore" AS "ACTArrivalStore",
            "attributes_query"."Status" AS "Status",
            "attributes_query"."TimeWindow" AS "TimeWindow",
            "attributes_query"."STARTPICKING" AS "STARTPICKING",
            "attributes_query"."ENDPICKING" AS "ENDPICKING",
            "attributes_query"."PickOnDocManual" AS "PickOnDocManual",
            "attributes_query"."PickOnDockAutomatedA" AS "PickOnDockAutomatedA",
            "attributes_query"."PickOnDockManualTMPA" AS "PickOnDockManualTMPA",
            "attributes_query"."LOADINGTIMESTAMP" AS "LOADINGTIMESTAMP",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Store" AS "Store",
            "attributes_query"."GROUPDECOMMANDE" AS "GROUPDECOMMANDE",
            "attributes_query"."Tournee" AS "Tournee",
            "attributes_query"."RANG" AS "RANG",
            "attributes_query"."Lotnumber" AS "Lotnumber",
            "attributes_query"."Dock" AS "Dock",
            "attributes_query"."LoadingSeq" AS "LoadingSeq",
            "attributes_query"."UnloadingSeq" AS "UnloadingSeq",
            "attributes_query"."StartLoading" AS "StartLoading",
            "attributes_query"."EndLoading" AS "EndLoading",
            "attributes_query"."PlannedDepartureA" AS "PlannedDepartureA",
            "attributes_query"."Holiday" AS "Holiday",
            "attributes_query"."FluOutbreak" AS "FluOutbreak",
            "attributes_query"."Traffic" AS "Traffic",
            "attributes_query"."RouteChange" AS "RouteChange",
            "attributes_query"."PickingActivitiesID" AS "PickingActivitiesID_ID",
            "attributes_query"."DriverID" AS "DriverID_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("o_celonis_StoreDelivery"."ID" AS VARCHAR) AS "ID",
                    CAST("o_celonis_StoreDelivery"."CreationTime" AS TIMESTAMP) AS "CreationTime",
                    "o_celonis_StoreDelivery"."Variants" AS "Variants",
                    "o_celonis_StoreDelivery"."Organization" AS "Organization",
                    "o_celonis_StoreDelivery"."Customer" AS "Customer",
                    "o_celonis_StoreDelivery"."Region" AS "Region",
                    "o_celonis_StoreDelivery"."SD" AS "SD",
                    "o_celonis_StoreDelivery"."FC" AS "FC",
                    "o_celonis_StoreDelivery"."TRANS" AS "TRANS",
                    "o_celonis_StoreDelivery"."IT" AS "IT",
                    "o_celonis_StoreDelivery"."TourSix" AS "TourSix",
                    "o_celonis_StoreDelivery"."PickingZone" AS "PickingZone",
                    "o_celonis_StoreDelivery"."PlannedDeliveryA" AS "PlannedDeliveryA",
                    "o_celonis_StoreDelivery"."LatestArrivalTime" AS "LatestArrivalTime",
                    "o_celonis_StoreDelivery"."EarliestArrivalTime" AS "EarliestArrivalTime",
                    "o_celonis_StoreDelivery"."SOLDES" AS "SOLDES",
                    "o_celonis_StoreDelivery"."ACTArrivalStore" AS "ACTArrivalStore",
                    "o_celonis_StoreDelivery"."Status" AS "Status",
                    "o_celonis_StoreDelivery"."TimeWindow" AS "TimeWindow",
                    "o_celonis_StoreDelivery"."STARTPICKING" AS "STARTPICKING",
                    "o_celonis_StoreDelivery"."ENDPICKING" AS "ENDPICKING",
                    "o_celonis_StoreDelivery"."PickOnDocManual" AS "PickOnDocManual",
                    "o_celonis_StoreDelivery"."PickOnDockAutomatedA" AS "PickOnDockAutomatedA",
                    "o_celonis_StoreDelivery"."PickOnDockManualTMPA" AS "PickOnDockManualTMPA",
                    "o_celonis_StoreDelivery"."LOADINGTIMESTAMP" AS "LOADINGTIMESTAMP",
                    "o_celonis_StoreDelivery"."Time" AS "Time",
                    "o_celonis_StoreDelivery"."Store" AS "Store",
                    "o_celonis_StoreDelivery"."GROUPDECOMMANDE" AS "GROUPDECOMMANDE",
                    "o_celonis_StoreDelivery"."Tournee" AS "Tournee",
                    "o_celonis_StoreDelivery"."RANG" AS "RANG",
                    "o_celonis_StoreDelivery"."Lotnumber" AS "Lotnumber",
                    "o_celonis_StoreDelivery"."Dock" AS "Dock",
                    "o_celonis_StoreDelivery"."LoadingSeq" AS "LoadingSeq",
                    "o_celonis_StoreDelivery"."UnloadingSeq" AS "UnloadingSeq",
                    "o_celonis_StoreDelivery"."StartLoading" AS "StartLoading",
                    "o_celonis_StoreDelivery"."EndLoading" AS "EndLoading",
                    "o_celonis_StoreDelivery"."PlannedDepartureA" AS "PlannedDepartureA",
                    "o_celonis_StoreDelivery"."Holiday" AS "Holiday",
                    "o_celonis_StoreDelivery"."FluOutbreak" AS "FluOutbreak",
                    "o_celonis_StoreDelivery"."Traffic" AS "Traffic",
                    "o_celonis_StoreDelivery"."RouteChange" AS "RouteChange",
                    CAST("o_celonis_StoreDelivery"."DriverID" AS VARCHAR) AS "DriverID",
                    CAST("o_celonis_StoreDelivery"."PickingActivitiesID" AS VARCHAR) AS "PickingActivitiesID",
                    "o_celonis_StoreDelivery"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."o_celonis_StoreDelivery" AS "o_celonis_StoreDelivery") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StoreDelivery" AS SELECT
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."CreationTime" AS TIMESTAMP(6)) AS "CreationTime",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Variants" AS BIGINT) AS "Variants",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Organization" AS VARCHAR(80)) AS "Organization",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Customer" AS VARCHAR(80)) AS "Customer",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Region" AS VARCHAR(80)) AS "Region",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."SD" AS VARCHAR(80)) AS "SD",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."FC" AS VARCHAR(80)) AS "FC",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."TRANS" AS VARCHAR(80)) AS "TRANS",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."IT" AS VARCHAR(80)) AS "IT",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."TourSix" AS VARCHAR(80)) AS "TourSix",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."PickingZone" AS VARCHAR(80)) AS "PickingZone",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."PlannedDeliveryA" AS VARCHAR(80)) AS "PlannedDeliveryA",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."LatestArrivalTime" AS VARCHAR(80)) AS "LatestArrivalTime",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."EarliestArrivalTime" AS VARCHAR(80)) AS "EarliestArrivalTime",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."SOLDES" AS VARCHAR(80)) AS "SOLDES",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."ACTArrivalStore" AS VARCHAR(80)) AS "ACTArrivalStore",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Status" AS VARCHAR(80)) AS "Status",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."TimeWindow" AS VARCHAR(80)) AS "TimeWindow",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."STARTPICKING" AS VARCHAR(80)) AS "STARTPICKING",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."ENDPICKING" AS VARCHAR(80)) AS "ENDPICKING",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."PickOnDocManual" AS VARCHAR(80)) AS "PickOnDocManual",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."PickOnDockAutomatedA" AS VARCHAR(80)) AS "PickOnDockAutomatedA",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."PickOnDockManualTMPA" AS VARCHAR(80)) AS "PickOnDockManualTMPA",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."LOADINGTIMESTAMP" AS VARCHAR(80)) AS "LOADINGTIMESTAMP",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Time" AS VARCHAR(80)) AS "Time",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Store" AS VARCHAR(80)) AS "Store",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."GROUPDECOMMANDE" AS VARCHAR(80)) AS "GROUPDECOMMANDE",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Tournee" AS VARCHAR(80)) AS "Tournee",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."RANG" AS VARCHAR(80)) AS "RANG",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Lotnumber" AS VARCHAR(80)) AS "Lotnumber",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Dock" AS VARCHAR(80)) AS "Dock",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."LoadingSeq" AS VARCHAR(80)) AS "LoadingSeq",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."UnloadingSeq" AS VARCHAR(80)) AS "UnloadingSeq",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."StartLoading" AS VARCHAR(80)) AS "StartLoading",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."EndLoading" AS VARCHAR(80)) AS "EndLoading",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."PlannedDepartureA" AS VARCHAR(80)) AS "PlannedDepartureA",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Holiday" AS VARCHAR(80)) AS "Holiday",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."FluOutbreak" AS VARCHAR(80)) AS "FluOutbreak",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."Traffic" AS VARCHAR(80)) AS "Traffic",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."RouteChange" AS VARCHAR(80)) AS "RouteChange",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."PickingActivitiesID_ID" AS VARCHAR(255)) AS "PickingActivitiesID_ID",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."DriverID_ID" AS VARCHAR(255)) AS "DriverID_ID",
    CAST("t_internal_o_custom_StoreDelivery_a8542146"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_StoreDelivery_a8542146" AS "t_internal_o_custom_StoreDelivery_a8542146"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_StoreDelivery_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StoreDelivery" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StoreDelivery_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StoreDelivery_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StoreDelivery_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StoreDelivery_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StoreDelivery";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StoreDelivery";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StoreDelivery_tmp" RENAME TO t_c_o_custom_StoreDelivery;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_StaffMaster
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_StaffMaster_8145f2f0" AS SELECT CAST("type_query"."ID" AS VARCHAR(9)) AS "ID",
    CAST("type_query"."StaffName" AS VARCHAR(25)) AS "StaffName",
    CAST("type_query"."WarehouseId" AS VARCHAR(255)) AS "WarehouseId",
    CAST("type_query"."ROLE" AS VARCHAR(10)) AS "ROLE",
    CAST("type_query"."ShiftPreference" AS VARCHAR(7)) AS "ShiftPreference",
    CAST("type_query"."HireDate" AS TIMESTAMP(6)) AS "HireDate",
    CAST("type_query"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."StaffName" AS "StaffName",
            "attributes_query"."WarehouseId" AS "WarehouseId",
            "attributes_query"."ROLE" AS "ROLE",
            "attributes_query"."ShiftPreference" AS "ShiftPreference",
            "attributes_query"."HireDate" AS "HireDate",
            "attributes_query"."Warehouses" AS "Warehouses_ID",
            "attributes_query"."epoch"
        FROM (SELECT "base_query"."ID",
                    "base_query"."StaffName",
                    CAST(NULL AS VARCHAR(255)) AS "WarehouseId",
                    "base_query"."ROLE",
                    "base_query"."ShiftPreference",
                    "base_query"."HireDate",
                    "base_query"."Warehouses",
                    "base_query"."epoch"
                FROM (SELECT "staff_master_Sheet1"."STAFF_ID" AS "ID",
                            "staff_master_Sheet1"."STAFF_NAME" AS "StaffName",
                            "staff_master_Sheet1"."WAREHOUSE_ID" AS "Warehouses",
                            "staff_master_Sheet1"."ROLE" AS "ROLE",
                            "staff_master_Sheet1"."SHIFT_PREFERENCE" AS "ShiftPreference",
                            "staff_master_Sheet1"."HIRE_DATE" AS "HireDate",
                            "staff_master_Sheet1"."epoch"
                        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."staff_master_Sheet1" AS "staff_master_Sheet1") AS "base_query") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StaffMaster" AS SELECT
    CAST("t_internal_o_custom_StaffMaster_8145f2f0"."ID" AS VARCHAR(9)) AS "ID",
    CAST("t_internal_o_custom_StaffMaster_8145f2f0"."StaffName" AS VARCHAR(25)) AS "StaffName",
    CAST("t_internal_o_custom_StaffMaster_8145f2f0"."WarehouseId" AS VARCHAR(255)) AS "WarehouseId",
    CAST("t_internal_o_custom_StaffMaster_8145f2f0"."ROLE" AS VARCHAR(10)) AS "ROLE",
    CAST("t_internal_o_custom_StaffMaster_8145f2f0"."ShiftPreference" AS VARCHAR(7)) AS "ShiftPreference",
    CAST("t_internal_o_custom_StaffMaster_8145f2f0"."HireDate" AS TIMESTAMP(6)) AS "HireDate",
    CAST("t_internal_o_custom_StaffMaster_8145f2f0"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("t_internal_o_custom_StaffMaster_8145f2f0"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_StaffMaster_8145f2f0" AS "t_internal_o_custom_StaffMaster_8145f2f0"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_StaffMaster_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffMaster" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffMaster_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffMaster_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffMaster_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffMaster_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffMaster";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffMaster";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffMaster_tmp" RENAME TO t_c_o_custom_StaffMaster;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_ProductionOrders
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_ProductionOrders_77e3d71c" AS SELECT CAST("type_query"."ID" AS VARCHAR(9)) AS "ID",
    CAST("type_query"."SalesOrderId" AS VARCHAR(255)) AS "SalesOrderId",
    CAST("type_query"."MaterialId" AS VARCHAR(255)) AS "MaterialId",
    CAST("type_query"."WarehouseId" AS VARCHAR(255)) AS "WarehouseId",
    CAST("type_query"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("type_query"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("type_query"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("type_query"."ProductionStatus" AS VARCHAR(9)) AS "ProductionStatus",
    CAST("type_query"."PlannedStartDate" AS TIMESTAMP(6)) AS "PlannedStartDate",
    CAST("type_query"."PlannedEndDate" AS TIMESTAMP(6)) AS "PlannedEndDate",
    CAST("type_query"."ActualEndDate" AS TIMESTAMP(6)) AS "ActualEndDate",
    CAST("type_query"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("type_query"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("type_query"."SalesOrders_ID" AS VARCHAR(9)) AS "SalesOrders_ID",
    CAST("type_query"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID",
    CAST("type_query"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."SalesOrderId" AS "SalesOrderId",
            "attributes_query"."MaterialId" AS "MaterialId",
            "attributes_query"."WarehouseId" AS "WarehouseId",
            "attributes_query"."REGION" AS "REGION",
            "attributes_query"."COUNTRY" AS "COUNTRY",
            "attributes_query"."ORGANIZATION" AS "ORGANIZATION",
            "attributes_query"."ProductionStatus" AS "ProductionStatus",
            "attributes_query"."PlannedStartDate" AS "PlannedStartDate",
            "attributes_query"."PlannedEndDate" AS "PlannedEndDate",
            "attributes_query"."ActualEndDate" AS "ActualEndDate",
            "attributes_query"."CreatedTimestamp" AS "CreatedTimestamp",
            "attributes_query"."LastUpdatedTimestamp" AS "LastUpdatedTimestamp",
            "attributes_query"."SalesOrders" AS "SalesOrders_ID",
            "attributes_query"."MaterialsSheet" AS "MaterialsSheet_ID",
            "attributes_query"."Warehouses" AS "Warehouses_ID",
            "attributes_query"."epoch"
        FROM (SELECT "base_query"."ID",
                    CAST(NULL AS VARCHAR(255)) AS "SalesOrderId",
                    CAST(NULL AS VARCHAR(255)) AS "MaterialId",
                    CAST(NULL AS VARCHAR(255)) AS "WarehouseId",
                    "base_query"."REGION",
                    "base_query"."COUNTRY",
                    "base_query"."ORGANIZATION",
                    "base_query"."ProductionStatus",
                    "base_query"."PlannedStartDate",
                    "base_query"."PlannedEndDate",
                    "base_query"."ActualEndDate",
                    "base_query"."CreatedTimestamp",
                    "base_query"."LastUpdatedTimestamp",
                    "base_query"."SalesOrders",
                    "base_query"."MaterialsSheet",
                    "base_query"."Warehouses",
                    "base_query"."epoch"
                FROM (SELECT "production_orders_1_Sheet1"."PRODUCTION_ORDER_ID" AS "ID",
                            "production_orders_1_Sheet1"."SALES_ORDER_ID" AS "SalesOrders",
                            "production_orders_1_Sheet1"."MATERIAL_ID" AS "MaterialsSheet",
                            "production_orders_1_Sheet1"."WAREHOUSE_ID" AS "Warehouses",
                            "production_orders_1_Sheet1"."REGION" AS "REGION",
                            "production_orders_1_Sheet1"."COUNTRY" AS "COUNTRY",
                            "production_orders_1_Sheet1"."ORGANIZATION" AS "ORGANIZATION",
                            "production_orders_1_Sheet1"."PRODUCTION_STATUS" AS "ProductionStatus",
                            "production_orders_1_Sheet1"."PLANNED_START_DATE" AS "PlannedStartDate",
                            "production_orders_1_Sheet1"."PLANNED_END_DATE" AS "PlannedEndDate",
                            "production_orders_1_Sheet1"."ACTUAL_END_DATE" AS "ActualEndDate",
                            "production_orders_1_Sheet1"."CREATED_TIMESTAMP" AS "CreatedTimestamp",
                            "production_orders_1_Sheet1"."LAST_UPDATED_TIMESTAMP" AS "LastUpdatedTimestamp",
                            "production_orders_1_Sheet1"."epoch"
                        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."production_orders_1_Sheet1" AS "production_orders_1_Sheet1") AS "base_query") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_ProductionOrders" AS SELECT
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."ID" AS VARCHAR(9)) AS "ID",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."SalesOrderId" AS VARCHAR(255)) AS "SalesOrderId",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."MaterialId" AS VARCHAR(255)) AS "MaterialId",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."WarehouseId" AS VARCHAR(255)) AS "WarehouseId",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."ProductionStatus" AS VARCHAR(9)) AS "ProductionStatus",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."PlannedStartDate" AS TIMESTAMP(6)) AS "PlannedStartDate",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."PlannedEndDate" AS TIMESTAMP(6)) AS "PlannedEndDate",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."ActualEndDate" AS TIMESTAMP(6)) AS "ActualEndDate",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."SalesOrders_ID" AS VARCHAR(9)) AS "SalesOrders_ID",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("t_internal_o_custom_ProductionOrders_77e3d71c"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_ProductionOrders_77e3d71c" AS "t_internal_o_custom_ProductionOrders_77e3d71c"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_ProductionOrders_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_ProductionOrders" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_ProductionOrders_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_ProductionOrders_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_ProductionOrders_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_ProductionOrders_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_ProductionOrders";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_ProductionOrders";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_ProductionOrders_tmp" RENAME TO t_c_o_custom_ProductionOrders;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Warehouses
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Warehouses_0a835eb5" AS SELECT CAST("type_query"."ID" AS VARCHAR(7)) AS "ID",
    CAST("type_query"."WarehouseName" AS VARCHAR(29)) AS "WarehouseName",
    CAST("type_query"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("type_query"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("type_query"."CITY" AS VARCHAR(13)) AS "CITY",
    CAST("type_query"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("type_query"."IsActive" AS BIGINT) AS "IsActive",
    CAST("type_query"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("type_query"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "warehouses_1_Sheet1"."WAREHOUSE_ID" AS "ID",
            "warehouses_1_Sheet1"."WAREHOUSE_NAME" AS "WarehouseName",
            "warehouses_1_Sheet1"."REGION" AS "REGION",
            "warehouses_1_Sheet1"."COUNTRY" AS "COUNTRY",
            "warehouses_1_Sheet1"."CITY" AS "CITY",
            "warehouses_1_Sheet1"."ORGANIZATION" AS "ORGANIZATION",
            "warehouses_1_Sheet1"."IS_ACTIVE" AS "IsActive",
            "warehouses_1_Sheet1"."CREATED_TIMESTAMP" AS "CreatedTimestamp",
            "warehouses_1_Sheet1"."LAST_UPDATED_TIMESTAMP" AS "LastUpdatedTimestamp",
            "warehouses_1_Sheet1"."epoch"
        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."warehouses_1_Sheet1" AS "warehouses_1_Sheet1") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Warehouses" AS SELECT
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."ID" AS VARCHAR(7)) AS "ID",
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."WarehouseName" AS VARCHAR(29)) AS "WarehouseName",
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."CITY" AS VARCHAR(13)) AS "CITY",
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."IsActive" AS BIGINT) AS "IsActive",
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("t_internal_o_custom_Warehouses_0a835eb5"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Warehouses_0a835eb5" AS "t_internal_o_custom_Warehouses_0a835eb5"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Warehouses_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Warehouses" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Warehouses_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Warehouses_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Warehouses_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Warehouses_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Warehouses";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Warehouses";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Warehouses_tmp" RENAME TO t_c_o_custom_Warehouses;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_OrderItemSet
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_OrderItemSet_1995472f" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."CreationTime" AS TIMESTAMP(6)) AS "CreationTime",
    CAST("type_query"."Variants" AS BIGINT) AS "Variants",
    CAST("type_query"."Organization" AS VARCHAR(80)) AS "Organization",
    CAST("type_query"."Customer" AS VARCHAR(80)) AS "Customer",
    CAST("type_query"."Region" AS VARCHAR(80)) AS "Region",
    CAST("type_query"."OrderDate" AS VARCHAR(80)) AS "OrderDate",
    CAST("type_query"."ItemSet" AS VARCHAR(80)) AS "ItemSet",
    CAST("type_query"."WAREHOUSE" AS VARCHAR(80)) AS "WAREHOUSE",
    CAST("type_query"."OrderType" AS VARCHAR(80)) AS "OrderType",
    CAST("type_query"."OrderSession" AS VARCHAR(80)) AS "OrderSession",
    CAST("type_query"."OBD" AS VARCHAR(80)) AS "OBD",
    CAST("type_query"."TourSix" AS VARCHAR(80)) AS "TourSix",
    CAST("type_query"."StoreDeliveryID_ID" AS VARCHAR) AS "StoreDeliveryID_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."CreationTime" AS "CreationTime",
            "attributes_query"."Variants" AS "Variants",
            "attributes_query"."Organization" AS "Organization",
            "attributes_query"."Customer" AS "Customer",
            "attributes_query"."Region" AS "Region",
            "attributes_query"."OrderDate" AS "OrderDate",
            "attributes_query"."ItemSet" AS "ItemSet",
            "attributes_query"."WAREHOUSE" AS "WAREHOUSE",
            "attributes_query"."OrderType" AS "OrderType",
            "attributes_query"."OrderSession" AS "OrderSession",
            "attributes_query"."OBD" AS "OBD",
            "attributes_query"."TourSix" AS "TourSix",
            "attributes_query"."StoreDeliveryID" AS "StoreDeliveryID_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("o_celonis_OrderItemSet"."ID" AS VARCHAR) AS "ID",
                    CAST("o_celonis_OrderItemSet"."CreationTime" AS TIMESTAMP) AS "CreationTime",
                    "o_celonis_OrderItemSet"."Variants" AS "Variants",
                    "o_celonis_OrderItemSet"."Organization" AS "Organization",
                    "o_celonis_OrderItemSet"."Customer" AS "Customer",
                    "o_celonis_OrderItemSet"."Region" AS "Region",
                    "o_celonis_OrderItemSet"."OrderDate" AS "OrderDate",
                    "o_celonis_OrderItemSet"."ItemSet" AS "ItemSet",
                    "o_celonis_OrderItemSet"."WAREHOUSE" AS "WAREHOUSE",
                    "o_celonis_OrderItemSet"."OrderType" AS "OrderType",
                    "o_celonis_OrderItemSet"."OrderSession" AS "OrderSession",
                    "o_celonis_OrderItemSet"."OBD" AS "OBD",
                    "o_celonis_OrderItemSet"."TourSix" AS "TourSix",
                    CAST("o_celonis_OrderItemSet"."StoreDeliveryID" AS VARCHAR) AS "StoreDeliveryID",
                    "o_celonis_OrderItemSet"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."o_celonis_OrderItemSet" AS "o_celonis_OrderItemSet") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_OrderItemSet" AS SELECT
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."CreationTime" AS TIMESTAMP(6)) AS "CreationTime",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."Variants" AS BIGINT) AS "Variants",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."Organization" AS VARCHAR(80)) AS "Organization",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."Customer" AS VARCHAR(80)) AS "Customer",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."Region" AS VARCHAR(80)) AS "Region",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."OrderDate" AS VARCHAR(80)) AS "OrderDate",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."ItemSet" AS VARCHAR(80)) AS "ItemSet",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."WAREHOUSE" AS VARCHAR(80)) AS "WAREHOUSE",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."OrderType" AS VARCHAR(80)) AS "OrderType",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."OrderSession" AS VARCHAR(80)) AS "OrderSession",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."OBD" AS VARCHAR(80)) AS "OBD",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."TourSix" AS VARCHAR(80)) AS "TourSix",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."StoreDeliveryID_ID" AS VARCHAR(255)) AS "StoreDeliveryID_ID",
    CAST("t_internal_o_custom_OrderItemSet_1995472f"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_OrderItemSet_1995472f" AS "t_internal_o_custom_OrderItemSet_1995472f"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_OrderItemSet_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_OrderItemSet" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_OrderItemSet_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_OrderItemSet_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_OrderItemSet_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_OrderItemSet_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_OrderItemSet";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_OrderItemSet";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_OrderItemSet_tmp" RENAME TO t_c_o_custom_OrderItemSet;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Driver
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Driver_74ba99e0" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."CreationTime" AS TIMESTAMP(6)) AS "CreationTime",
    CAST("type_query"."Variants" AS BIGINT) AS "Variants",
    CAST("type_query"."Organization" AS VARCHAR(80)) AS "Organization",
    CAST("type_query"."Customer" AS VARCHAR(80)) AS "Customer",
    CAST("type_query"."Region" AS VARCHAR(80)) AS "Region",
    CAST("type_query"."TruckSize" AS VARCHAR(80)) AS "TruckSize",
    CAST("type_query"."TrailerID" AS VARCHAR) AS "TrailerID",
    CAST("type_query"."RoutelD" AS VARCHAR(80)) AS "RoutelD",
    CAST("type_query"."DriverClassification" AS VARCHAR(80)) AS "DriverClassification",
    CAST("type_query"."ExitSite" AS VARCHAR(80)) AS "ExitSite",
    CAST("type_query"."PlannedDeliveryTimeA" AS VARCHAR(80)) AS "PlannedDeliveryTimeA",
    CAST("type_query"."PlannedDepartureTimeA" AS VARCHAR(80)) AS "PlannedDepartureTimeA",
    CAST("type_query"."TripConfirmedPDA" AS VARCHAR(80)) AS "TripConfirmedPDA",
    CAST("type_query"."TripReceivedPDA" AS VARCHAR(80)) AS "TripReceivedPDA",
    CAST("type_query"."TripSentA" AS VARCHAR(80)) AS "TripSentA",
    CAST("type_query"."DriverVisibleA" AS VARCHAR(80)) AS "DriverVisibleA",
    CAST("type_query"."DriverID" AS VARCHAR) AS "DriverID",
    CAST("type_query"."DriverAvailableA" AS VARCHAR(80)) AS "DriverAvailableA",
    CAST("type_query"."Weather" AS VARCHAR(80)) AS "Weather",
    CAST("type_query"."Holiday" AS VARCHAR(80)) AS "Holiday",
    CAST("type_query"."FluOutbreak" AS VARCHAR(80)) AS "FluOutbreak",
    CAST("type_query"."Traffic" AS VARCHAR(80)) AS "Traffic",
    CAST("type_query"."RouteChange" AS VARCHAR(80)) AS "RouteChange",
    CAST("type_query"."StoreDeliveryID_ID" AS VARCHAR) AS "StoreDeliveryID_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."CreationTime" AS "CreationTime",
            "attributes_query"."Variants" AS "Variants",
            "attributes_query"."Organization" AS "Organization",
            "attributes_query"."Customer" AS "Customer",
            "attributes_query"."Region" AS "Region",
            "attributes_query"."TruckSize" AS "TruckSize",
            "attributes_query"."TrailerID" AS "TrailerID",
            "attributes_query"."RoutelD" AS "RoutelD",
            "attributes_query"."DriverClassification" AS "DriverClassification",
            "attributes_query"."ExitSite" AS "ExitSite",
            "attributes_query"."PlannedDeliveryTimeA" AS "PlannedDeliveryTimeA",
            "attributes_query"."PlannedDepartureTimeA" AS "PlannedDepartureTimeA",
            "attributes_query"."TripConfirmedPDA" AS "TripConfirmedPDA",
            "attributes_query"."TripReceivedPDA" AS "TripReceivedPDA",
            "attributes_query"."TripSentA" AS "TripSentA",
            "attributes_query"."DriverVisibleA" AS "DriverVisibleA",
            "attributes_query"."DriverID" AS "DriverID",
            "attributes_query"."DriverAvailableA" AS "DriverAvailableA",
            "attributes_query"."Weather" AS "Weather",
            "attributes_query"."Holiday" AS "Holiday",
            "attributes_query"."FluOutbreak" AS "FluOutbreak",
            "attributes_query"."Traffic" AS "Traffic",
            "attributes_query"."RouteChange" AS "RouteChange",
            "attributes_query"."StoreDeliveryID" AS "StoreDeliveryID_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("o_celonis_Driver"."ID" AS VARCHAR) AS "ID",
                    CAST("o_celonis_Driver"."CreationTime" AS TIMESTAMP) AS "CreationTime",
                    "o_celonis_Driver"."Variants" AS "Variants",
                    "o_celonis_Driver"."Organization" AS "Organization",
                    "o_celonis_Driver"."Customer" AS "Customer",
                    "o_celonis_Driver"."Region" AS "Region",
                    "o_celonis_Driver"."TruckSize" AS "TruckSize",
                    CAST("o_celonis_Driver"."TrailerID" AS VARCHAR) AS "TrailerID",
                    "o_celonis_Driver"."RoutelD" AS "RoutelD",
                    "o_celonis_Driver"."DriverClassification" AS "DriverClassification",
                    "o_celonis_Driver"."ExitSite" AS "ExitSite",
                    "o_celonis_Driver"."PlannedDeliveryTimeA" AS "PlannedDeliveryTimeA",
                    "o_celonis_Driver"."PlannedDepartureTimeA" AS "PlannedDepartureTimeA",
                    "o_celonis_Driver"."TripConfirmedPDA" AS "TripConfirmedPDA",
                    "o_celonis_Driver"."TripReceivedPDA" AS "TripReceivedPDA",
                    "o_celonis_Driver"."TripSentA" AS "TripSentA",
                    "o_celonis_Driver"."DriverVisibleA" AS "DriverVisibleA",
                    CAST("o_celonis_Driver"."DriverID" AS VARCHAR) AS "DriverID",
                    "o_celonis_Driver"."DriverAvailableA" AS "DriverAvailableA",
                    "o_celonis_Driver"."Weather" AS "Weather",
                    "o_celonis_Driver"."Holiday" AS "Holiday",
                    "o_celonis_Driver"."FluOutbreak" AS "FluOutbreak",
                    "o_celonis_Driver"."Traffic" AS "Traffic",
                    "o_celonis_Driver"."RouteChange" AS "RouteChange",
                    CAST("o_celonis_Driver"."StoreDeliveryID" AS VARCHAR) AS "StoreDeliveryID",
                    "o_celonis_Driver"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."o_celonis_Driver" AS "o_celonis_Driver") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Driver" AS SELECT CAST("t_internal_o_custom_Driver_74ba99e0"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_o_custom_Driver_74ba99e0"."CreationTime" AS TIMESTAMP(6)) AS "CreationTime",
    CAST("t_internal_o_custom_Driver_74ba99e0"."Variants" AS BIGINT) AS "Variants",
    CAST("t_internal_o_custom_Driver_74ba99e0"."Organization" AS VARCHAR(80)) AS "Organization",
    CAST("t_internal_o_custom_Driver_74ba99e0"."Customer" AS VARCHAR(80)) AS "Customer",
    CAST("t_internal_o_custom_Driver_74ba99e0"."Region" AS VARCHAR(80)) AS "Region",
    CAST("t_internal_o_custom_Driver_74ba99e0"."TruckSize" AS VARCHAR(80)) AS "TruckSize",
    CAST("t_internal_o_custom_Driver_74ba99e0"."TrailerID" AS VARCHAR(255)) AS "TrailerID",
    CAST("t_internal_o_custom_Driver_74ba99e0"."RoutelD" AS VARCHAR(80)) AS "RoutelD",
    CAST("t_internal_o_custom_Driver_74ba99e0"."DriverClassification" AS VARCHAR(80)) AS "DriverClassification",
    CAST("t_internal_o_custom_Driver_74ba99e0"."ExitSite" AS VARCHAR(80)) AS "ExitSite",
    CAST("t_internal_o_custom_Driver_74ba99e0"."PlannedDeliveryTimeA" AS VARCHAR(80)) AS "PlannedDeliveryTimeA",
    CAST("t_internal_o_custom_Driver_74ba99e0"."PlannedDepartureTimeA" AS VARCHAR(80)) AS "PlannedDepartureTimeA",
    CAST("t_internal_o_custom_Driver_74ba99e0"."TripConfirmedPDA" AS VARCHAR(80)) AS "TripConfirmedPDA",
    CAST("t_internal_o_custom_Driver_74ba99e0"."TripReceivedPDA" AS VARCHAR(80)) AS "TripReceivedPDA",
    CAST("t_internal_o_custom_Driver_74ba99e0"."TripSentA" AS VARCHAR(80)) AS "TripSentA",
    CAST("t_internal_o_custom_Driver_74ba99e0"."DriverVisibleA" AS VARCHAR(80)) AS "DriverVisibleA",
    CAST("t_internal_o_custom_Driver_74ba99e0"."DriverID" AS VARCHAR(255)) AS "DriverID",
    CAST("t_internal_o_custom_Driver_74ba99e0"."DriverAvailableA" AS VARCHAR(80)) AS "DriverAvailableA",
    CAST("t_internal_o_custom_Driver_74ba99e0"."Weather" AS VARCHAR(80)) AS "Weather",
    CAST("t_internal_o_custom_Driver_74ba99e0"."Holiday" AS VARCHAR(80)) AS "Holiday",
    CAST("t_internal_o_custom_Driver_74ba99e0"."FluOutbreak" AS VARCHAR(80)) AS "FluOutbreak",
    CAST("t_internal_o_custom_Driver_74ba99e0"."Traffic" AS VARCHAR(80)) AS "Traffic",
    CAST("t_internal_o_custom_Driver_74ba99e0"."RouteChange" AS VARCHAR(80)) AS "RouteChange",
    CAST("t_internal_o_custom_Driver_74ba99e0"."StoreDeliveryID_ID" AS VARCHAR(255)) AS "StoreDeliveryID_ID",
    CAST("t_internal_o_custom_Driver_74ba99e0"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Driver_74ba99e0" AS "t_internal_o_custom_Driver_74ba99e0"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Driver_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Driver" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Driver_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Driver_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Driver_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Driver_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Driver";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Driver";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Driver_tmp" RENAME TO t_c_o_custom_Driver;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Shipments
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Shipments_753f5744" AS SELECT CAST("type_query"."ID" AS VARCHAR(10)) AS "ID",
    CAST("type_query"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("type_query"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("type_query"."OriginCity" AS VARCHAR(13)) AS "OriginCity",
    CAST("type_query"."DestinationCity" AS VARCHAR(14)) AS "DestinationCity",
    CAST("type_query"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("type_query"."ShipmentStatus" AS VARCHAR(10)) AS "ShipmentStatus",
    CAST("type_query"."DispatchTimestamp" AS TIMESTAMP(6)) AS "DispatchTimestamp",
    CAST("type_query"."EstimatedArrivalTimestamp" AS TIMESTAMP(6)) AS "EstimatedArrivalTimestamp",
    CAST("type_query"."TransitDelayHours" AS BIGINT) AS "TransitDelayHours",
    CAST("type_query"."DelayReason" AS VARCHAR(27)) AS "DelayReason",
    CAST("type_query"."DriverName" AS VARCHAR(29)) AS "DriverName",
    CAST("type_query"."VehicleType" AS VARCHAR(9)) AS "VehicleType",
    CAST("type_query"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("type_query"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("type_query"."Deliveries_ID" AS VARCHAR(33)) AS "Deliveries_ID",
    CAST("type_query"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("type_query"."WeatherTrafficSheet1_ID" AS VARCHAR(255)) AS "WeatherTrafficSheet1_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."REGION" AS "REGION",
            "attributes_query"."COUNTRY" AS "COUNTRY",
            "attributes_query"."OriginCity" AS "OriginCity",
            "attributes_query"."DestinationCity" AS "DestinationCity",
            "attributes_query"."ORGANIZATION" AS "ORGANIZATION",
            "attributes_query"."ShipmentStatus" AS "ShipmentStatus",
            "attributes_query"."DispatchTimestamp" AS "DispatchTimestamp",
            "attributes_query"."EstimatedArrivalTimestamp" AS "EstimatedArrivalTimestamp",
            "attributes_query"."TransitDelayHours" AS "TransitDelayHours",
            "attributes_query"."DelayReason" AS "DelayReason",
            "attributes_query"."DriverName" AS "DriverName",
            "attributes_query"."VehicleType" AS "VehicleType",
            "attributes_query"."CreatedTimestamp" AS "CreatedTimestamp",
            "attributes_query"."LastUpdatedTimestamp" AS "LastUpdatedTimestamp",
            "attributes_query"."Deliveries" AS "Deliveries_ID",
            "attributes_query"."Warehouses" AS "Warehouses_ID",
            "attributes_query"."WeatherTrafficSheet1" AS "WeatherTrafficSheet1_ID",
            "attributes_query"."epoch"
        FROM (SELECT "base_query"."ID",
                    "base_query"."REGION",
                    "base_query"."COUNTRY",
                    "base_query"."OriginCity",
                    "base_query"."DestinationCity",
                    "base_query"."ORGANIZATION",
                    "base_query"."ShipmentStatus",
                    "base_query"."DispatchTimestamp",
                    "base_query"."EstimatedArrivalTimestamp",
                    "base_query"."TransitDelayHours",
                    "base_query"."DelayReason",
                    "base_query"."DriverName",
                    "base_query"."VehicleType",
                    "base_query"."CreatedTimestamp",
                    "base_query"."LastUpdatedTimestamp",
                    "base_query"."Deliveries",
                    "base_query"."Warehouses",
                    CAST(NULL AS VARCHAR(255)) AS "WeatherTrafficSheet1",
                    "base_query"."epoch"
                FROM (SELECT "shipments_1_Sheet1"."SHIPMENT_ID" AS "ID",
                            "shipments_1_Sheet1"."DELIVERY_IDS" AS "Deliveries",
                            "shipments_1_Sheet1"."WAREHOUSE_ID" AS "Warehouses",
                            "shipments_1_Sheet1"."REGION" AS "REGION",
                            "shipments_1_Sheet1"."COUNTRY" AS "COUNTRY",
                            "shipments_1_Sheet1"."ORIGIN_CITY" AS "OriginCity",
                            "shipments_1_Sheet1"."DESTINATION_CITY" AS "DestinationCity",
                            "shipments_1_Sheet1"."ORGANIZATION" AS "ORGANIZATION",
                            "shipments_1_Sheet1"."SHIPMENT_STATUS" AS "ShipmentStatus",
                            "shipments_1_Sheet1"."DISPATCH_TIMESTAMP" AS "DispatchTimestamp",
                            "shipments_1_Sheet1"."ESTIMATED_ARRIVAL_TIMESTAMP" AS "EstimatedArrivalTimestamp",
                            "shipments_1_Sheet1"."TRANSIT_DELAY_HOURS" AS "TransitDelayHours",
                            "shipments_1_Sheet1"."DELAY_REASON" AS "DelayReason",
                            "shipments_1_Sheet1"."DRIVER_NAME" AS "DriverName",
                            "shipments_1_Sheet1"."VEHICLE_TYPE" AS "VehicleType",
                            "shipments_1_Sheet1"."CREATED_TIMESTAMP" AS "CreatedTimestamp",
                            "shipments_1_Sheet1"."LAST_UPDATED_TIMESTAMP" AS "LastUpdatedTimestamp",
                            "shipments_1_Sheet1"."epoch"
                        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."shipments_1_Sheet1" AS "shipments_1_Sheet1") AS "base_query") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Shipments" AS SELECT
    CAST("t_internal_o_custom_Shipments_753f5744"."ID" AS VARCHAR(10)) AS "ID",
    CAST("t_internal_o_custom_Shipments_753f5744"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("t_internal_o_custom_Shipments_753f5744"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("t_internal_o_custom_Shipments_753f5744"."OriginCity" AS VARCHAR(13)) AS "OriginCity",
    CAST("t_internal_o_custom_Shipments_753f5744"."DestinationCity" AS VARCHAR(14)) AS "DestinationCity",
    CAST("t_internal_o_custom_Shipments_753f5744"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("t_internal_o_custom_Shipments_753f5744"."ShipmentStatus" AS VARCHAR(10)) AS "ShipmentStatus",
    CAST("t_internal_o_custom_Shipments_753f5744"."DispatchTimestamp" AS TIMESTAMP(6)) AS "DispatchTimestamp",
    CAST("t_internal_o_custom_Shipments_753f5744"."EstimatedArrivalTimestamp" AS TIMESTAMP(6)) AS "EstimatedArrivalTimestamp",
    CAST("t_internal_o_custom_Shipments_753f5744"."TransitDelayHours" AS BIGINT) AS "TransitDelayHours",
    CAST("t_internal_o_custom_Shipments_753f5744"."DelayReason" AS VARCHAR(27)) AS "DelayReason",
    CAST("t_internal_o_custom_Shipments_753f5744"."DriverName" AS VARCHAR(29)) AS "DriverName",
    CAST("t_internal_o_custom_Shipments_753f5744"."VehicleType" AS VARCHAR(9)) AS "VehicleType",
    CAST("t_internal_o_custom_Shipments_753f5744"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("t_internal_o_custom_Shipments_753f5744"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("t_internal_o_custom_Shipments_753f5744"."Deliveries_ID" AS VARCHAR(33)) AS "Deliveries_ID",
    CAST("t_internal_o_custom_Shipments_753f5744"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("t_internal_o_custom_Shipments_753f5744"."WeatherTrafficSheet1_ID" AS VARCHAR(255)) AS "WeatherTrafficSheet1_ID",
    CAST("t_internal_o_custom_Shipments_753f5744"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Shipments_753f5744" AS "t_internal_o_custom_Shipments_753f5744"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Shipments_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Shipments" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Shipments_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Shipments_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Shipments_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Shipments_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Shipments";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Shipments";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Shipments_tmp" RENAME TO t_c_o_custom_Shipments;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Procurement
-- Type: CREATE_TABLE
-- Source: 5fcc8141, 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Deliveries" ("ID" VARCHAR(255),
    "Deliveries_ID" VARCHAR(255),
PRIMARY KEY ("ID", "Deliveries_ID") ENABLED) ORDER BY "ID", "Deliveries_ID";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Inventory" ("ID" VARCHAR(255),
    "Inventory_ID" VARCHAR(255),
PRIMARY KEY ("ID", "Inventory_ID") ENABLED) ORDER BY "ID", "Inventory_ID";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__SalesOrders" ("ID" VARCHAR(255),
    "SalesOrders_ID" VARCHAR(255),
PRIMARY KEY ("ID", "SalesOrders_ID") ENABLED) ORDER BY "ID", "SalesOrders_ID";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Deliveries_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Deliveries_tmp";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Inventory_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Inventory_tmp";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__SalesOrders_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__SalesOrders_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Deliveries_tmp" ("ID" VARCHAR(255),
    "Deliveries_ID" VARCHAR(255),
PRIMARY KEY ("ID", "Deliveries_ID") ENABLED) ORDER BY "ID", "Deliveries_ID";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Inventory_tmp" ("ID" VARCHAR(255),
    "Inventory_ID" VARCHAR(255),
PRIMARY KEY ("ID", "Inventory_ID") ENABLED) ORDER BY "ID", "Inventory_ID";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__SalesOrders_tmp" ("ID" VARCHAR(255),
    "SalesOrders_ID" VARCHAR(255),
PRIMARY KEY ("ID", "SalesOrders_ID") ENABLED) ORDER BY "ID", "SalesOrders_ID";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Deliveries_tmp"');
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Inventory_tmp"');
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__SalesOrders_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Deliveries";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Deliveries";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Inventory";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Inventory";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__SalesOrders";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__SalesOrders";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Deliveries_tmp" RENAME TO t_r_o_custom_Procurement__Deliveries;
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__Inventory_tmp" RENAME TO t_r_o_custom_Procurement__Inventory;
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_r_o_custom_Procurement__SalesOrders_tmp" RENAME TO t_r_o_custom_Procurement__SalesOrders;

/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Procurement_334e4ed9" AS SELECT CAST(("type_query"."PaymentAmount"::!FLOAT) AS FLOAT) AS "PaymentAmount",
    CAST(("type_query"."InvoiceQuantity"::!BIGINT) AS BIGINT) AS "InvoiceQuantity",
    CAST(("type_query"."GRQuantity"::!BIGINT) AS BIGINT) AS "GRQuantity",
    CAST("type_query"."POApprovedDate" AS TIMESTAMP(6)) AS "POApprovedDate",
    CAST("type_query"."POCreatedDate" AS TIMESTAMP(6)) AS "POCreatedDate",
    CAST("type_query"."InvoicePostingDate" AS TIMESTAMP(6)) AS "InvoicePostingDate",
    CAST("type_query"."PRCreatedDate" AS TIMESTAMP(6)) AS "PRCreatedDate",
    CAST("type_query"."PaymentDate" AS TIMESTAMP(6)) AS "PaymentDate",
    CAST("type_query"."GRPostingDate" AS TIMESTAMP(6)) AS "GRPostingDate",
    CAST("type_query"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("type_query"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("type_query"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("type_query"."PaymentStatus" AS VARCHAR(7)) AS "PaymentStatus",
    CAST("type_query"."InvoiceStatus" AS VARCHAR(7)) AS "InvoiceStatus",
    CAST("type_query"."POStatus" AS VARCHAR(19)) AS "POStatus",
    CAST("type_query"."Currency" AS VARCHAR(3)) AS "Currency",
    CAST(("type_query"."InvoiceAmount"::!FLOAT) AS FLOAT) AS "InvoiceAmount",
    CAST(("type_query"."POValue"::!FLOAT) AS FLOAT) AS "POValue",
    CAST(("type_query"."OrderQuantity"::!BIGINT) AS BIGINT) AS "OrderQuantity",
    CAST("type_query"."CostCenter" AS VARCHAR(6)) AS "CostCenter",
    CAST("type_query"."BuyerName" AS VARCHAR(7)) AS "BuyerName",
    CAST("type_query"."BuyerID" AS VARCHAR(9)) AS "BuyerID",
    CAST("type_query"."PurchasingGroup" AS VARCHAR(5)) AS "PurchasingGroup",
    CAST("type_query"."PurchasingOrg" AS VARCHAR(9)) AS "PurchasingOrg",
    CAST("type_query"."CompanyCode" AS VARCHAR(9)) AS "CompanyCode",
    CAST("type_query"."Plant" AS VARCHAR(7)) AS "Plant",
    CAST("type_query"."MaterialGroup" AS VARCHAR(14)) AS "MaterialGroup",
    CAST("type_query"."MaterialDescription" AS VARCHAR(25)) AS "MaterialDescription",
    CAST("type_query"."MaterialID" AS VARCHAR(9)) AS "MaterialID",
    CAST("type_query"."SupplierName" AS VARCHAR(11)) AS "SupplierName",
    CAST("type_query"."SupplierID" AS VARCHAR(9)) AS "SupplierID",
    CAST("type_query"."PaymentID" AS VARCHAR(13)) AS "PaymentID",
    CAST("type_query"."InvoiceID" AS VARCHAR(13)) AS "InvoiceID",
    CAST("type_query"."GoodsReceiptID" AS VARCHAR(13)) AS "GoodsReceiptID",
    CAST("type_query"."POItemID" AS VARCHAR(15)) AS "POItemID",
    CAST("type_query"."PurchaseOrderID" AS VARCHAR(13)) AS "PurchaseOrderID",
    CAST("type_query"."PurchaseRequisitionID" AS VARCHAR(13)) AS "PurchaseRequisitionID",
    CAST("type_query"."ID" AS VARCHAR(13)) AS "ID",
    CAST("type_query"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID",
    CAST("type_query"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("type_query"."StockManagement_ID" AS VARCHAR(13)) AS "StockManagement_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."PaymentAmount" AS "PaymentAmount",
            "attributes_query"."InvoiceQuantity" AS "InvoiceQuantity",
            "attributes_query"."GRQuantity" AS "GRQuantity",
            "attributes_query"."POApprovedDate" AS "POApprovedDate",
            "attributes_query"."POCreatedDate" AS "POCreatedDate",
            "attributes_query"."InvoicePostingDate" AS "InvoicePostingDate",
            "attributes_query"."PRCreatedDate" AS "PRCreatedDate",
            "attributes_query"."PaymentDate" AS "PaymentDate",
            "attributes_query"."GRPostingDate" AS "GRPostingDate",
            "attributes_query"."ORGANIZATION" AS "ORGANIZATION",
            "attributes_query"."COUNTRY" AS "COUNTRY",
            "attributes_query"."REGION" AS "REGION",
            "attributes_query"."PaymentStatus" AS "PaymentStatus",
            "attributes_query"."InvoiceStatus" AS "InvoiceStatus",
            "attributes_query"."POStatus" AS "POStatus",
            "attributes_query"."Currency" AS "Currency",
            "attributes_query"."InvoiceAmount" AS "InvoiceAmount",
            "attributes_query"."POValue" AS "POValue",
            "attributes_query"."OrderQuantity" AS "OrderQuantity",
            "attributes_query"."CostCenter" AS "CostCenter",
            "attributes_query"."BuyerName" AS "BuyerName",
            "attributes_query"."BuyerID" AS "BuyerID",
            "attributes_query"."PurchasingGroup" AS "PurchasingGroup",
            "attributes_query"."PurchasingOrg" AS "PurchasingOrg",
            "attributes_query"."CompanyCode" AS "CompanyCode",
            "attributes_query"."Plant" AS "Plant",
            "attributes_query"."MaterialGroup" AS "MaterialGroup",
            "attributes_query"."MaterialDescription" AS "MaterialDescription",
            "attributes_query"."MaterialID" AS "MaterialID",
            "attributes_query"."SupplierName" AS "SupplierName",
            "attributes_query"."SupplierID" AS "SupplierID",
            "attributes_query"."PaymentID" AS "PaymentID",
            "attributes_query"."InvoiceID" AS "InvoiceID",
            "attributes_query"."GoodsReceiptID" AS "GoodsReceiptID",
            "attributes_query"."POItemID" AS "POItemID",
            "attributes_query"."PurchaseOrderID" AS "PurchaseOrderID",
            "attributes_query"."PurchaseRequisitionID" AS "PurchaseRequisitionID",
            "attributes_query"."ID" AS "ID",
            "attributes_query"."MaterialsSheet" AS "MaterialsSheet_ID",
            "attributes_query"."Warehouses" AS "Warehouses_ID",
            "attributes_query"."StockManagement" AS "StockManagement_ID",
            "attributes_query"."epoch"
        FROM (SELECT "procurement"."ID",
                    "procurement"."PURCHASEREQUISITIONID" AS "PurchaseRequisitionID",
                    "procurement"."PURCHASEORDERID" AS "PurchaseOrderID",
                    "procurement"."POITEMID" AS "POItemID",
                    "procurement"."GOODSRECEIPTID" AS "GoodsReceiptID",
                    "procurement"."INVOICEID" AS "InvoiceID",
                    "procurement"."PAYMENTID" AS "PaymentID",
                    "procurement"."SUPPLIERID" AS "SupplierID",
                    "procurement"."SUPPLIERNAME" AS "SupplierName",
                    "procurement"."MATERIALID" AS "MaterialID",
                    "procurement"."MATERIALDESCRIPTION" AS "MaterialDescription",
                    "procurement"."MATERIALGROUP" AS "MaterialGroup",
                    "procurement"."PLANT" AS "Plant",
                    "procurement"."COMPANYCODE" AS "CompanyCode",
                    "procurement"."PURCHASINGORG" AS "PurchasingOrg",
                    "procurement"."PURCHASINGGROUP" AS "PurchasingGroup",
                    "procurement"."BUYERID" AS "BuyerID",
                    "procurement"."BUYERNAME" AS "BuyerName",
                    "procurement"."COSTCENTER" AS "CostCenter",
                    CAST("procurement"."ORDERQUANTITY" AS INTEGER) AS "OrderQuantity",
                    CAST("procurement"."GRQUANTITY" AS INTEGER) AS "GRQuantity",
                    CAST("procurement"."INVOICEQUANTITY" AS INTEGER) AS "InvoiceQuantity",
                    CAST("procurement"."POVALUE" AS FLOAT) AS "POValue",
                    CAST("procurement"."INVOICEAMOUNT" AS FLOAT) AS "InvoiceAmount",
                    CAST("procurement"."PAYMENTAMOUNT" AS FLOAT) AS "PaymentAmount",
                    "procurement"."CURRENCY" AS "Currency",
                    CAST("procurement"."PRCREATEDDATE" AS TIMESTAMP) AS "PRCreatedDate",
                    CAST("procurement"."POCREATEDDATE" AS TIMESTAMP) AS "POCreatedDate",
                    CAST("procurement"."POAPPROVEDDATE" AS TIMESTAMP) AS "POApprovedDate",
                    CAST("procurement"."GRPOSTINGDATE" AS TIMESTAMP) AS "GRPostingDate",
                    CAST("procurement"."INVOICEPOSTINGDATE" AS TIMESTAMP) AS "InvoicePostingDate",
                    CAST("procurement"."PAYMENTDATE" AS TIMESTAMP) AS "PaymentDate",
                    "procurement"."POSTATUS" AS "POStatus",
                    "procurement"."INVOICESTATUS" AS "InvoiceStatus",
                    "procurement"."PAYMENTSTATUS" AS "PaymentStatus",
                    "procurement"."REGION",
                    "procurement"."COUNTRY",
                    "procurement"."ORGANIZATION",
                    "procurement"."MATERIALID" AS "MaterialsSheet",
                    "procurement"."PLANT" AS "Warehouses",
                    "procurement"."ID" AS "StockManagement",
                    "procurement"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."procurement" AS "procurement") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" AS SELECT
    CAST("t_internal_o_custom_Procurement_334e4ed9"."PaymentAmount" AS FLOAT) AS "PaymentAmount",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."InvoiceQuantity" AS BIGINT) AS "InvoiceQuantity",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."GRQuantity" AS BIGINT) AS "GRQuantity",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."POApprovedDate" AS TIMESTAMP(6)) AS "POApprovedDate",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."POCreatedDate" AS TIMESTAMP(6)) AS "POCreatedDate",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."InvoicePostingDate" AS TIMESTAMP(6)) AS "InvoicePostingDate",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."PRCreatedDate" AS TIMESTAMP(6)) AS "PRCreatedDate",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."PaymentDate" AS TIMESTAMP(6)) AS "PaymentDate",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."GRPostingDate" AS TIMESTAMP(6)) AS "GRPostingDate",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."PaymentStatus" AS VARCHAR(7)) AS "PaymentStatus",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."InvoiceStatus" AS VARCHAR(7)) AS "InvoiceStatus",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."POStatus" AS VARCHAR(19)) AS "POStatus",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."Currency" AS VARCHAR(3)) AS "Currency",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."InvoiceAmount" AS FLOAT) AS "InvoiceAmount",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."POValue" AS FLOAT) AS "POValue",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."OrderQuantity" AS BIGINT) AS "OrderQuantity",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."CostCenter" AS VARCHAR(6)) AS "CostCenter",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."BuyerName" AS VARCHAR(7)) AS "BuyerName",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."BuyerID" AS VARCHAR(9)) AS "BuyerID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."PurchasingGroup" AS VARCHAR(5)) AS "PurchasingGroup",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."PurchasingOrg" AS VARCHAR(9)) AS "PurchasingOrg",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."CompanyCode" AS VARCHAR(9)) AS "CompanyCode",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."Plant" AS VARCHAR(7)) AS "Plant",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."MaterialGroup" AS VARCHAR(14)) AS "MaterialGroup",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."MaterialDescription" AS VARCHAR(25)) AS "MaterialDescription",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."MaterialID" AS VARCHAR(9)) AS "MaterialID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."SupplierName" AS VARCHAR(11)) AS "SupplierName",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."SupplierID" AS VARCHAR(9)) AS "SupplierID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."PaymentID" AS VARCHAR(13)) AS "PaymentID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."InvoiceID" AS VARCHAR(13)) AS "InvoiceID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."GoodsReceiptID" AS VARCHAR(13)) AS "GoodsReceiptID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."POItemID" AS VARCHAR(15)) AS "POItemID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."PurchaseOrderID" AS VARCHAR(13)) AS "PurchaseOrderID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."PurchaseRequisitionID" AS VARCHAR(13)) AS "PurchaseRequisitionID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."ID" AS VARCHAR(13)) AS "ID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."StockManagement_ID" AS VARCHAR(13)) AS "StockManagement_ID",
    CAST("t_internal_o_custom_Procurement_334e4ed9"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Procurement_334e4ed9" AS "t_internal_o_custom_Procurement_334e4ed9"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Procurement_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Deliveries" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__SalesOrders" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Procurement" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Inventory" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Deliveries_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Deliveries_tmp";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__SalesOrders_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__SalesOrders_tmp";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Procurement_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Procurement_tmp";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Inventory_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Inventory_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Deliveries_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__SalesOrders_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Procurement_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Inventory_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Deliveries_tmp"');
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__SalesOrders_tmp"');
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Procurement_tmp"');
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Inventory_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Deliveries";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Deliveries";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__SalesOrders";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__SalesOrders";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Procurement";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Procurement";
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Inventory";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Inventory";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Deliveries_tmp" RENAME TO t_c_r_o_custom_Procurement__Deliveries;
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__SalesOrders_tmp" RENAME TO t_c_r_o_custom_Procurement__SalesOrders;
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Procurement_tmp" RENAME TO t_c_o_custom_Procurement;
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_r_o_custom_Procurement__Inventory_tmp" RENAME TO t_c_r_o_custom_Procurement__Inventory;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_MaterialsSheet
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_MaterialsSheet_8ab6e393" AS SELECT CAST("type_query"."ID" AS VARCHAR(9)) AS "ID",
    CAST("type_query"."MaterialName" AS VARCHAR(25)) AS "MaterialName",
    CAST("type_query"."MaterialSubCategory" AS VARCHAR(14)) AS "MaterialSubCategory",
    CAST("type_query"."MaterialType" AS VARCHAR(13)) AS "MaterialType",
    CAST("type_query"."ShelfLifeDays" AS BIGINT) AS "ShelfLifeDays",
    CAST("type_query"."BaseCostUsd" AS FLOAT) AS "BaseCostUsd",
    CAST("type_query"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("type_query"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "materials_Sheet1"."MATERIAL_ID" AS "ID",
            "materials_Sheet1"."MATERIAL_NAME" AS "MaterialName",
            "materials_Sheet1"."MATERIAL_SUB_CATEGORY" AS "MaterialSubCategory",
            "materials_Sheet1"."MATERIAL_TYPE" AS "MaterialType",
            "materials_Sheet1"."SHELF_LIFE_DAYS" AS "ShelfLifeDays",
            "materials_Sheet1"."BASE_COST_USD" AS "BaseCostUsd",
            "materials_Sheet1"."CREATED_TIMESTAMP" AS "CreatedTimestamp",
            "materials_Sheet1"."LAST_UPDATED_TIMESTAMP" AS "LastUpdatedTimestamp",
            "materials_Sheet1"."epoch"
        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."materials_Sheet1" AS "materials_Sheet1") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_MaterialsSheet" AS SELECT
    CAST("t_internal_o_custom_MaterialsSheet_8ab6e393"."ID" AS VARCHAR(9)) AS "ID",
    CAST("t_internal_o_custom_MaterialsSheet_8ab6e393"."MaterialName" AS VARCHAR(25)) AS "MaterialName",
    CAST("t_internal_o_custom_MaterialsSheet_8ab6e393"."MaterialSubCategory" AS VARCHAR(14)) AS "MaterialSubCategory",
    CAST("t_internal_o_custom_MaterialsSheet_8ab6e393"."MaterialType" AS VARCHAR(13)) AS "MaterialType",
    CAST("t_internal_o_custom_MaterialsSheet_8ab6e393"."ShelfLifeDays" AS BIGINT) AS "ShelfLifeDays",
    CAST("t_internal_o_custom_MaterialsSheet_8ab6e393"."BaseCostUsd" AS FLOAT) AS "BaseCostUsd",
    CAST("t_internal_o_custom_MaterialsSheet_8ab6e393"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("t_internal_o_custom_MaterialsSheet_8ab6e393"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("t_internal_o_custom_MaterialsSheet_8ab6e393"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_MaterialsSheet_8ab6e393" AS "t_internal_o_custom_MaterialsSheet_8ab6e393"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_MaterialsSheet_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_MaterialsSheet" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_MaterialsSheet_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_MaterialsSheet_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_MaterialsSheet_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_MaterialsSheet_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_MaterialsSheet";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_MaterialsSheet";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_MaterialsSheet_tmp" RENAME TO t_c_o_custom_MaterialsSheet;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Stores
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Stores_34764295" AS SELECT CAST("type_query"."ID" AS VARCHAR(7)) AS "ID",
    CAST("type_query"."StoreName" AS VARCHAR(34)) AS "StoreName",
    CAST("type_query"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("type_query"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("type_query"."CITY" AS VARCHAR(14)) AS "CITY",
    CAST("type_query"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("type_query"."IsOperational" AS BIGINT) AS "IsOperational",
    CAST("type_query"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("type_query"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "stores_1_Sheet1"."STORE_ID" AS "ID",
            "stores_1_Sheet1"."STORE_NAME" AS "StoreName",
            "stores_1_Sheet1"."REGION" AS "REGION",
            "stores_1_Sheet1"."COUNTRY" AS "COUNTRY",
            "stores_1_Sheet1"."CITY" AS "CITY",
            "stores_1_Sheet1"."ORGANIZATION" AS "ORGANIZATION",
            "stores_1_Sheet1"."IS_OPERATIONAL" AS "IsOperational",
            "stores_1_Sheet1"."CREATED_TIMESTAMP" AS "CreatedTimestamp",
            "stores_1_Sheet1"."LAST_UPDATED_TIMESTAMP" AS "LastUpdatedTimestamp",
            "stores_1_Sheet1"."epoch"
        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."stores_1_Sheet1" AS "stores_1_Sheet1") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Stores" AS SELECT CAST("t_internal_o_custom_Stores_34764295"."ID" AS VARCHAR(7)) AS "ID",
    CAST("t_internal_o_custom_Stores_34764295"."StoreName" AS VARCHAR(34)) AS "StoreName",
    CAST("t_internal_o_custom_Stores_34764295"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("t_internal_o_custom_Stores_34764295"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("t_internal_o_custom_Stores_34764295"."CITY" AS VARCHAR(14)) AS "CITY",
    CAST("t_internal_o_custom_Stores_34764295"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("t_internal_o_custom_Stores_34764295"."IsOperational" AS BIGINT) AS "IsOperational",
    CAST("t_internal_o_custom_Stores_34764295"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("t_internal_o_custom_Stores_34764295"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("t_internal_o_custom_Stores_34764295"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Stores_34764295" AS "t_internal_o_custom_Stores_34764295"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Stores_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Stores" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Stores_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Stores_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Stores_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Stores_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Stores";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Stores";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Stores_tmp" RENAME TO t_c_o_custom_Stores;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_StockManagement
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StockManagement" ("ValidTo" TIMESTAMP,
    "ShelfLifeBucket" VARCHAR(10),
    "MaterialDescription" VARCHAR(27),
    "MaterialNumber" VARCHAR(13),
    "ShelfLife" BIGINT,
    "Stores" VARCHAR(255),
    "WarehouseID" VARCHAR(5),
    "ID" VARCHAR(255),
    "StoreDelivery_ID" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ID";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StockManagement_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StockManagement_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StockManagement_tmp" ("ValidTo" TIMESTAMP,
    "ShelfLifeBucket" VARCHAR(10),
    "MaterialDescription" VARCHAR(27),
    "MaterialNumber" VARCHAR(13),
    "ShelfLife" BIGINT,
    "Stores" VARCHAR(255),
    "WarehouseID" VARCHAR(5),
    "ID" VARCHAR(255),
    "StoreDelivery_ID" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ID";
-- 4) insert into tmp tables
--   a) set schema to Stock Management _global for factory custom_StockManagement - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_8dc44a64-20ee-49ac-bd03-b2cc7c7ed5b6";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StockManagement_tmp" ("ValidTo", "ShelfLifeBucket", "MaterialDescription", "MaterialNumber", "ShelfLife", "Stores", "WarehouseID", "ID", "StoreDelivery_ID")
SELECT CAST("type_query"."ValidTo" AS TIMESTAMP(6)) AS "ValidTo",
    CAST("type_query"."ShelfLifeBucket" AS VARCHAR(10)) AS "ShelfLifeBucket",
    CAST("type_query"."MaterialDescription" AS VARCHAR(27)) AS "MaterialDescription",
    CAST("type_query"."MaterialNumber" AS VARCHAR(13)) AS "MaterialNumber",
    CAST("type_query"."ShelfLife" AS BIGINT) AS "ShelfLife",
    CAST("type_query"."Stores" AS VARCHAR) AS "Stores",
    CAST("type_query"."WarehouseID" AS VARCHAR(5)) AS "WarehouseID",
    CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID"
FROM (SELECT "attributes_query"."ValidTo" AS "ValidTo",
            "attributes_query"."ShelfLifeBucket" AS "ShelfLifeBucket",
            "attributes_query"."MaterialDescription" AS "MaterialDescription",
            "attributes_query"."MaterialNumber" AS "MaterialNumber",
            "attributes_query"."ShelfLife" AS "ShelfLife",
            "attributes_query"."Stores" AS "Stores",
            "attributes_query"."WarehouseID" AS "WarehouseID",
            "attributes_query"."ID" AS "ID",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID"
        FROM (SELECT "O2C_MAKT"."SHELF_LIFE_BUCKET" AS "ShelfLifeBucket",
                    "O2C_MAKT"."MAKTX" AS "MaterialDescription",
                    "MARD"."MATNR" AS "MaterialNumber",
                    "O2C_MAKT"."SHELF_LIFE" AS "ShelfLife",
                    CAST("MARD"."WERKS" AS VARCHAR) AS "Stores",
                    "O2C_MAKT"."WAREHOUSE_ID" AS "WarehouseID",
                    CAST("O2C_MAKT"."VALID_TO" AS TIMESTAMP) AS "ValidTo",
                    ((('StockManagement_'
                                            || "MARD"."MATNR") || "O2C_MAKT"."WAREHOUSE_ID") || CAST("MARD"."WERKS" AS VARCHAR)) AS "ID",
                    MAX(CAST("StoreDeli"."ID" AS VARCHAR)) AS "StoreDelivery"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_8dc44a64-20ee-49ac-bd03-b2cc7c7ed5b6"."MARD_dummy2" AS "MARD"
                    LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_8dc44a64-20ee-49ac-bd03-b2cc7c7ed5b6"."O2C_MAKT" AS "O2C_MAKT" ON ("MARD"."MATNR" = "O2C_MAKT"."MATNR")
                    LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_8dc44a64-20ee-49ac-bd03-b2cc7c7ed5b6"."StoreDeli" AS "StoreDeli" ON ("MARD"."MATNR" = "StoreDeli"."MATNR")
                GROUP BY "O2C_MAKT"."SHELF_LIFE_BUCKET", "O2C_MAKT"."MAKTX", "MARD"."MATNR",
                    "O2C_MAKT"."SHELF_LIFE", "MARD"."WERKS", "O2C_MAKT"."WAREHOUSE_ID",
                    "O2C_MAKT"."VALID_TO") AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StockManagement_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StockManagement";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StockManagement";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StockManagement_tmp" RENAME TO t_o_custom_StockManagement;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_StockManagement_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StockManagement" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StockManagement_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StockManagement_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StockManagement_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StockManagement_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StockManagement";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StockManagement";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StockManagement_tmp" RENAME TO t_c_o_custom_StockManagement;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_StaffSchedule
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_StaffSchedule_2696f200" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."StaffId" AS VARCHAR(255)) AS "StaffId",
    CAST("type_query"."WarehouseId" AS VARCHAR(255)) AS "WarehouseId",
    CAST("type_query"."DATE" AS TIMESTAMP(6)) AS "DATE",
    CAST("type_query"."AssignedShift" AS VARCHAR(7)) AS "AssignedShift",
    CAST("type_query"."IsOnLeave" AS BIGINT) AS "IsOnLeave",
    CAST("type_query"."StaffMaster_ID" AS VARCHAR(9)) AS "StaffMaster_ID",
    CAST("type_query"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."StaffId" AS "StaffId",
            "attributes_query"."WarehouseId" AS "WarehouseId",
            "attributes_query"."DATE" AS "DATE",
            "attributes_query"."AssignedShift" AS "AssignedShift",
            "attributes_query"."IsOnLeave" AS "IsOnLeave",
            "attributes_query"."StaffMaster" AS "StaffMaster_ID",
            "attributes_query"."Warehouses" AS "Warehouses_ID",
            "attributes_query"."epoch"
        FROM (SELECT "base_query"."ID",
                    CAST(NULL AS VARCHAR(255)) AS "StaffId",
                    CAST(NULL AS VARCHAR(255)) AS "WarehouseId",
                    "base_query"."DATE",
                    "base_query"."AssignedShift",
                    "base_query"."IsOnLeave",
                    "base_query"."StaffMaster",
                    "base_query"."Warehouses",
                    "base_query"."epoch"
                FROM (SELECT
                            (("staff_schedule_Sheet1"."STAFF_ID" || "staff_schedule_Sheet1"."WAREHOUSE_ID") || ("staff_schedule_Sheet1"."DATE"::!VARCHAR)) AS "ID",
                            "staff_schedule_Sheet1"."STAFF_ID" AS "StaffMaster",
                            "staff_schedule_Sheet1"."WAREHOUSE_ID" AS "Warehouses",
                            "staff_schedule_Sheet1"."DATE" AS "DATE",
                            "staff_schedule_Sheet1"."ASSIGNED_SHIFT" AS "AssignedShift",
                            "staff_schedule_Sheet1"."IS_ON_LEAVE" AS "IsOnLeave",
                            "staff_schedule_Sheet1"."epoch"
                        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."staff_schedule_Sheet1" AS "staff_schedule_Sheet1") AS "base_query") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_StaffSchedule" AS SELECT
    CAST("t_internal_o_custom_StaffSchedule_2696f200"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_o_custom_StaffSchedule_2696f200"."StaffId" AS VARCHAR(255)) AS "StaffId",
    CAST("t_internal_o_custom_StaffSchedule_2696f200"."WarehouseId" AS VARCHAR(255)) AS "WarehouseId",
    CAST("t_internal_o_custom_StaffSchedule_2696f200"."DATE" AS TIMESTAMP(6)) AS "DATE",
    CAST("t_internal_o_custom_StaffSchedule_2696f200"."AssignedShift" AS VARCHAR(7)) AS "AssignedShift",
    CAST("t_internal_o_custom_StaffSchedule_2696f200"."IsOnLeave" AS BIGINT) AS "IsOnLeave",
    CAST("t_internal_o_custom_StaffSchedule_2696f200"."StaffMaster_ID" AS VARCHAR(9)) AS "StaffMaster_ID",
    CAST("t_internal_o_custom_StaffSchedule_2696f200"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("t_internal_o_custom_StaffSchedule_2696f200"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_StaffSchedule_2696f200" AS "t_internal_o_custom_StaffSchedule_2696f200"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_StaffSchedule_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffSchedule" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffSchedule_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffSchedule_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffSchedule_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffSchedule_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffSchedule";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffSchedule";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_StaffSchedule_tmp" RENAME TO t_c_o_custom_StaffSchedule;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_SalesOrders
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_SalesOrders_b464fdaf" AS SELECT CAST("type_query"."ID" AS VARCHAR(9)) AS "ID",
    CAST("type_query"."StoreId" AS VARCHAR(255)) AS "StoreId",
    CAST("type_query"."MaterialId" AS VARCHAR(255)) AS "MaterialId",
    CAST("type_query"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("type_query"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("type_query"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("type_query"."OrderDate" AS TIMESTAMP(6)) AS "OrderDate",
    CAST("type_query"."RequestedDeliveryDate" AS TIMESTAMP(6)) AS "RequestedDeliveryDate",
    CAST("type_query"."OrderStatus" AS VARCHAR(9)) AS "OrderStatus",
    CAST("type_query"."OrderQuantity" AS BIGINT) AS "OrderQuantity",
    CAST("type_query"."OrderValueUsd" AS FLOAT) AS "OrderValueUsd",
    CAST("type_query"."IsProductionRequired" AS BIGINT) AS "IsProductionRequired",
    CAST("type_query"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("type_query"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("type_query"."Stores_ID" AS VARCHAR(7)) AS "Stores_ID",
    CAST("type_query"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."StoreId" AS "StoreId",
            "attributes_query"."MaterialId" AS "MaterialId",
            "attributes_query"."REGION" AS "REGION",
            "attributes_query"."COUNTRY" AS "COUNTRY",
            "attributes_query"."ORGANIZATION" AS "ORGANIZATION",
            "attributes_query"."OrderDate" AS "OrderDate",
            "attributes_query"."RequestedDeliveryDate" AS "RequestedDeliveryDate",
            "attributes_query"."OrderStatus" AS "OrderStatus",
            "attributes_query"."OrderQuantity" AS "OrderQuantity",
            "attributes_query"."OrderValueUsd" AS "OrderValueUsd",
            "attributes_query"."IsProductionRequired" AS "IsProductionRequired",
            "attributes_query"."CreatedTimestamp" AS "CreatedTimestamp",
            "attributes_query"."LastUpdatedTimestamp" AS "LastUpdatedTimestamp",
            "attributes_query"."Stores" AS "Stores_ID",
            "attributes_query"."MaterialsSheet" AS "MaterialsSheet_ID",
            "attributes_query"."epoch"
        FROM (SELECT "base_query"."ID",
                    CAST(NULL AS VARCHAR(255)) AS "StoreId",
                    CAST(NULL AS VARCHAR(255)) AS "MaterialId",
                    "base_query"."REGION",
                    "base_query"."COUNTRY",
                    "base_query"."ORGANIZATION",
                    "base_query"."OrderDate",
                    "base_query"."RequestedDeliveryDate",
                    "base_query"."OrderStatus",
                    "base_query"."OrderQuantity",
                    "base_query"."OrderValueUsd",
                    "base_query"."IsProductionRequired",
                    "base_query"."CreatedTimestamp",
                    "base_query"."LastUpdatedTimestamp",
                    "base_query"."Stores",
                    "base_query"."MaterialsSheet",
                    "base_query"."epoch"
                FROM (SELECT "sales_orders_1_Sheet1"."SALES_ORDER_ID" AS "ID",
                            "sales_orders_1_Sheet1"."STORE_ID" AS "Stores",
                            "sales_orders_1_Sheet1"."MATERIAL_ID" AS "MaterialsSheet",
                            "sales_orders_1_Sheet1"."REGION" AS "REGION",
                            "sales_orders_1_Sheet1"."COUNTRY" AS "COUNTRY",
                            "sales_orders_1_Sheet1"."ORGANIZATION" AS "ORGANIZATION",
                            "sales_orders_1_Sheet1"."ORDER_DATE" AS "OrderDate",
                            "sales_orders_1_Sheet1"."REQUESTED_DELIVERY_DATE" AS "RequestedDeliveryDate",
                            "sales_orders_1_Sheet1"."ORDER_STATUS" AS "OrderStatus",
                            "sales_orders_1_Sheet1"."ORDER_QUANTITY" AS "OrderQuantity",
                            "sales_orders_1_Sheet1"."ORDER_VALUE_USD" AS "OrderValueUsd",
                            "sales_orders_1_Sheet1"."IS_PRODUCTION_REQUIRED" AS "IsProductionRequired",
                            "sales_orders_1_Sheet1"."CREATED_TIMESTAMP" AS "CreatedTimestamp",
                            "sales_orders_1_Sheet1"."LAST_UPDATED_TIMESTAMP" AS "LastUpdatedTimestamp",
                            "sales_orders_1_Sheet1"."epoch"
                        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."sales_orders_1_Sheet1" AS "sales_orders_1_Sheet1") AS "base_query") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_SalesOrders" AS SELECT
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."ID" AS VARCHAR(9)) AS "ID",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."StoreId" AS VARCHAR(255)) AS "StoreId",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."MaterialId" AS VARCHAR(255)) AS "MaterialId",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."OrderDate" AS TIMESTAMP(6)) AS "OrderDate",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."RequestedDeliveryDate" AS TIMESTAMP(6)) AS "RequestedDeliveryDate",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."OrderStatus" AS VARCHAR(9)) AS "OrderStatus",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."OrderQuantity" AS BIGINT) AS "OrderQuantity",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."OrderValueUsd" AS FLOAT) AS "OrderValueUsd",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."IsProductionRequired" AS BIGINT) AS "IsProductionRequired",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."Stores_ID" AS VARCHAR(7)) AS "Stores_ID",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID",
    CAST("t_internal_o_custom_SalesOrders_b464fdaf"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_SalesOrders_b464fdaf" AS "t_internal_o_custom_SalesOrders_b464fdaf"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_SalesOrders_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_SalesOrders" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_SalesOrders_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_SalesOrders_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_SalesOrders_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_SalesOrders_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_SalesOrders";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_SalesOrders";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_SalesOrders_tmp" RENAME TO t_c_o_custom_SalesOrders;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Deliveries
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Deliveries_fd0ac964" AS SELECT CAST("type_query"."ID" AS VARCHAR(10)) AS "ID",
    CAST("type_query"."SalesOrderId" AS VARCHAR(255)) AS "SalesOrderId",
    CAST("type_query"."WarehouseId" AS VARCHAR(255)) AS "WarehouseId",
    CAST("type_query"."StoreId" AS VARCHAR(255)) AS "StoreId",
    CAST("type_query"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("type_query"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("type_query"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("type_query"."DeliveryStatus" AS VARCHAR(9)) AS "DeliveryStatus",
    CAST("type_query"."PlannedDeliveryDate" AS TIMESTAMP(6)) AS "PlannedDeliveryDate",
    CAST("type_query"."ActualDeliveryDate" AS TIMESTAMP(6)) AS "ActualDeliveryDate",
    CAST("type_query"."PackingTimestamp" AS TIMESTAMP(6)) AS "PackingTimestamp",
    CAST("type_query"."ProcessingDelayHours" AS BIGINT) AS "ProcessingDelayHours",
    CAST("type_query"."DelayReason" AS VARCHAR(18)) AS "DelayReason",
    CAST("type_query"."PickerId" AS VARCHAR(1)) AS "PickerId",
    CAST("type_query"."PackerId" AS VARCHAR(1)) AS "PackerId",
    CAST("type_query"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("type_query"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("type_query"."Stores_ID" AS VARCHAR(7)) AS "Stores_ID",
    CAST("type_query"."SalesOrders_ID" AS VARCHAR(9)) AS "SalesOrders_ID",
    CAST("type_query"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("type_query"."WeatherTrafficSheet1_ID" AS VARCHAR(255)) AS "WeatherTrafficSheet1_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."SalesOrderId" AS "SalesOrderId",
            "attributes_query"."WarehouseId" AS "WarehouseId",
            "attributes_query"."StoreId" AS "StoreId",
            "attributes_query"."REGION" AS "REGION",
            "attributes_query"."COUNTRY" AS "COUNTRY",
            "attributes_query"."ORGANIZATION" AS "ORGANIZATION",
            "attributes_query"."DeliveryStatus" AS "DeliveryStatus",
            "attributes_query"."PlannedDeliveryDate" AS "PlannedDeliveryDate",
            "attributes_query"."ActualDeliveryDate" AS "ActualDeliveryDate",
            "attributes_query"."PackingTimestamp" AS "PackingTimestamp",
            "attributes_query"."ProcessingDelayHours" AS "ProcessingDelayHours",
            "attributes_query"."DelayReason" AS "DelayReason",
            "attributes_query"."PickerId" AS "PickerId",
            "attributes_query"."PackerId" AS "PackerId",
            "attributes_query"."CreatedTimestamp" AS "CreatedTimestamp",
            "attributes_query"."LastUpdatedTimestamp" AS "LastUpdatedTimestamp",
            "attributes_query"."Stores" AS "Stores_ID",
            "attributes_query"."SalesOrders" AS "SalesOrders_ID",
            "attributes_query"."Warehouses" AS "Warehouses_ID",
            "attributes_query"."WeatherTrafficSheet1" AS "WeatherTrafficSheet1_ID",
            "attributes_query"."epoch"
        FROM (SELECT "base_query"."ID",
                    CAST(NULL AS VARCHAR(255)) AS "SalesOrderId",
                    CAST(NULL AS VARCHAR(255)) AS "WarehouseId",
                    CAST(NULL AS VARCHAR(255)) AS "StoreId",
                    "base_query"."REGION",
                    "base_query"."COUNTRY",
                    "base_query"."ORGANIZATION",
                    "base_query"."DeliveryStatus",
                    "base_query"."PlannedDeliveryDate",
                    "base_query"."ActualDeliveryDate",
                    "base_query"."PackingTimestamp",
                    "base_query"."ProcessingDelayHours",
                    "base_query"."DelayReason",
                    "base_query"."PickerId",
                    "base_query"."PackerId",
                    "base_query"."CreatedTimestamp",
                    "base_query"."LastUpdatedTimestamp",
                    "base_query"."Stores",
                    "base_query"."SalesOrders",
                    "base_query"."Warehouses",
                    CAST(NULL AS VARCHAR(255)) AS "WeatherTrafficSheet1",
                    "base_query"."epoch"
                FROM (SELECT "deliveries_1_Sheet1"."DELIVERY_ID" AS "ID",
                            "deliveries_1_Sheet1"."SALES_ORDER_ID" AS "SalesOrders",
                            "deliveries_1_Sheet1"."WAREHOUSE_ID" AS "Warehouses",
                            "deliveries_1_Sheet1"."STORE_ID" AS "Stores",
                            "deliveries_1_Sheet1"."REGION" AS "REGION",
                            "deliveries_1_Sheet1"."COUNTRY" AS "COUNTRY",
                            "deliveries_1_Sheet1"."ORGANIZATION" AS "ORGANIZATION",
                            "deliveries_1_Sheet1"."DELIVERY_STATUS" AS "DeliveryStatus",
                            "deliveries_1_Sheet1"."PLANNED_DELIVERY_DATE" AS "PlannedDeliveryDate",
                            "deliveries_1_Sheet1"."ACTUAL_DELIVERY_DATE" AS "ActualDeliveryDate",
                            "deliveries_1_Sheet1"."PACKING_TIMESTAMP" AS "PackingTimestamp",
                            "deliveries_1_Sheet1"."PROCESSING_DELAY_HOURS" AS "ProcessingDelayHours",
                            "deliveries_1_Sheet1"."DELAY_REASON" AS "DelayReason",
                            "deliveries_1_Sheet1"."PICKER_ID" AS "PickerId",
                            "deliveries_1_Sheet1"."PACKER_ID" AS "PackerId",
                            "deliveries_1_Sheet1"."CREATED_TIMESTAMP" AS "CreatedTimestamp",
                            "deliveries_1_Sheet1"."LAST_UPDATED_TIMESTAMP" AS "LastUpdatedTimestamp",
                            "deliveries_1_Sheet1"."epoch"
                        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a"."deliveries_1_Sheet1" AS "deliveries_1_Sheet1") AS "base_query") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Deliveries" AS SELECT
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."ID" AS VARCHAR(10)) AS "ID",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."SalesOrderId" AS VARCHAR(255)) AS "SalesOrderId",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."WarehouseId" AS VARCHAR(255)) AS "WarehouseId",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."StoreId" AS VARCHAR(255)) AS "StoreId",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."REGION" AS VARCHAR(9)) AS "REGION",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."COUNTRY" AS VARCHAR(13)) AS "COUNTRY",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."ORGANIZATION" AS VARCHAR(9)) AS "ORGANIZATION",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."DeliveryStatus" AS VARCHAR(9)) AS "DeliveryStatus",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."PlannedDeliveryDate" AS TIMESTAMP(6)) AS "PlannedDeliveryDate",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."ActualDeliveryDate" AS TIMESTAMP(6)) AS "ActualDeliveryDate",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."PackingTimestamp" AS TIMESTAMP(6)) AS "PackingTimestamp",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."ProcessingDelayHours" AS BIGINT) AS "ProcessingDelayHours",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."DelayReason" AS VARCHAR(18)) AS "DelayReason",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."PickerId" AS VARCHAR(1)) AS "PickerId",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."PackerId" AS VARCHAR(1)) AS "PackerId",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."CreatedTimestamp" AS TIMESTAMP(6)) AS "CreatedTimestamp",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."LastUpdatedTimestamp" AS TIMESTAMP(6)) AS "LastUpdatedTimestamp",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."Stores_ID" AS VARCHAR(7)) AS "Stores_ID",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."SalesOrders_ID" AS VARCHAR(9)) AS "SalesOrders_ID",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."WeatherTrafficSheet1_ID" AS VARCHAR(255)) AS "WeatherTrafficSheet1_ID",
    CAST("t_internal_o_custom_Deliveries_fd0ac964"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_Deliveries_fd0ac964" AS "t_internal_o_custom_Deliveries_fd0ac964"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_Deliveries_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Deliveries" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Deliveries_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Deliveries_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Deliveries_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Deliveries_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Deliveries";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Deliveries";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_Deliveries_tmp" RENAME TO t_c_o_custom_Deliveries;

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_PickingActivities
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_PickingActivities_2c59f641" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."CreationTime" AS TIMESTAMP(6)) AS "CreationTime",
    CAST("type_query"."Variants" AS BIGINT) AS "Variants",
    CAST("type_query"."Organization" AS VARCHAR(80)) AS "Organization",
    CAST("type_query"."Customer" AS VARCHAR(80)) AS "Customer",
    CAST("type_query"."Region" AS VARCHAR(80)) AS "Region",
    CAST("type_query"."RoutelD" AS VARCHAR(80)) AS "RoutelD",
    CAST("type_query"."EndPickingAutomatedA" AS VARCHAR(80)) AS "EndPickingAutomatedA",
    CAST("type_query"."EndPickingManualDateA" AS VARCHAR(80)) AS "EndPickingManualDateA",
    CAST("type_query"."LastOnDockA" AS VARCHAR(80)) AS "LastOnDockA",
    CAST("type_query"."Weather" AS VARCHAR(80)) AS "Weather",
    CAST("type_query"."Holiday" AS VARCHAR(80)) AS "Holiday",
    CAST("type_query"."FluOutbreak" AS VARCHAR(80)) AS "FluOutbreak",
    CAST("type_query"."Traffic" AS VARCHAR(80)) AS "Traffic",
    CAST("type_query"."RouteChange" AS VARCHAR(80)) AS "RouteChange",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT CAST("o_celonis_PickingActivities"."ID" AS VARCHAR) AS "ID",
            CAST("o_celonis_PickingActivities"."CreationTime" AS TIMESTAMP) AS "CreationTime",
            "o_celonis_PickingActivities"."Variants" AS "Variants",
            "o_celonis_PickingActivities"."Organization" AS "Organization",
            "o_celonis_PickingActivities"."Customer" AS "Customer",
            "o_celonis_PickingActivities"."Region" AS "Region",
            "o_celonis_PickingActivities"."RoutelD" AS "RoutelD",
            "o_celonis_PickingActivities"."EndPickingAutomatedA" AS "EndPickingAutomatedA",
            "o_celonis_PickingActivities"."EndPickingManualDateA" AS "EndPickingManualDateA",
            "o_celonis_PickingActivities"."LastOnDockA" AS "LastOnDockA",
            "o_celonis_PickingActivities"."Weather" AS "Weather",
            "o_celonis_PickingActivities"."Holiday" AS "Holiday",
            "o_celonis_PickingActivities"."FluOutbreak" AS "FluOutbreak",
            "o_celonis_PickingActivities"."Traffic" AS "Traffic",
            "o_celonis_PickingActivities"."RouteChange" AS "RouteChange",
            "o_celonis_PickingActivities"."epoch"
        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."o_celonis_PickingActivities" AS "o_celonis_PickingActivities") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_PickingActivities" AS SELECT
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."CreationTime" AS TIMESTAMP(6)) AS "CreationTime",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."Variants" AS BIGINT) AS "Variants",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."Organization" AS VARCHAR(80)) AS "Organization",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."Customer" AS VARCHAR(80)) AS "Customer",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."Region" AS VARCHAR(80)) AS "Region",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."RoutelD" AS VARCHAR(80)) AS "RoutelD",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."EndPickingAutomatedA" AS VARCHAR(80)) AS "EndPickingAutomatedA",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."EndPickingManualDateA" AS VARCHAR(80)) AS "EndPickingManualDateA",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."LastOnDockA" AS VARCHAR(80)) AS "LastOnDockA",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."Weather" AS VARCHAR(80)) AS "Weather",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."Holiday" AS VARCHAR(80)) AS "Holiday",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."FluOutbreak" AS VARCHAR(80)) AS "FluOutbreak",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."Traffic" AS VARCHAR(80)) AS "Traffic",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."RouteChange" AS VARCHAR(80)) AS "RouteChange",
    CAST("t_internal_o_custom_PickingActivities_2c59f641"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_o_custom_PickingActivities_2c59f641" AS "t_internal_o_custom_PickingActivities_2c59f641"*/

-- ============================================
-- Transformation: transformation_ENTITY_OBJECT_custom_PickingActivities_change
-- Type: CREATE_TABLE
-- Source: 
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_PickingActivities" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_PickingActivities_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_PickingActivities_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_PickingActivities_tmp" ("ID" VARCHAR(255),
    "ObjectID" VARCHAR(255),
    "Time" TIMESTAMP,
    "Attribute" VARCHAR(255),
    "OldValue" VARCHAR(255),
    "NewValue" VARCHAR(255),
    "ChangedBy" VARCHAR(255),
    "OperationType" VARCHAR(255),
    "OperationID" VARCHAR(255),
    "ExecutionType" VARCHAR(255),
PRIMARY KEY ("ID") ENABLED) ORDER BY "ObjectID", "Attribute";
-- 4) insert into tmp tables
SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_PickingActivities_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_PickingActivities";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_PickingActivities";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_c_o_custom_PickingActivities_tmp" RENAME TO t_c_o_custom_PickingActivities;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_SendFDR
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_SendFDR_8458d612" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_SendFDR"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_SendFDR"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_SendFDR"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_SendFDR"."Variant" AS "Variant",
                    CAST("e_celonis_SendFDR"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    "e_celonis_SendFDR"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_SendFDR" AS "e_celonis_SendFDR") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_SendFDR" AS SELECT
    CAST("t_internal_e_custom_SendFDR_8458d612"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_SendFDR_8458d612"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_SendFDR_8458d612"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_SendFDR_8458d612"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_SendFDR_8458d612"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_SendFDR_8458d612"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_SendFDR_8458d612" AS "t_internal_e_custom_SendFDR_8458d612"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_GoodsReceivedAtWarehouse
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceivedAtWarehouse" ("ID" VARCHAR(34),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceivedAtWarehouse_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceivedAtWarehouse_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceivedAtWarehouse_tmp" ("ID" VARCHAR(34),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to OCPM Schema for factory custom_GoodsReceivedAtWarehouse - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceivedAtWarehouse_tmp" ("ID", "Time", "Deliveries_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(34)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Deliveries_ID" AS VARCHAR(10)) AS "Deliveries_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Deliveries" AS "Deliveries_ID"
        FROM (SELECT ('GoodsReceivedAtWarehouse' || "o_custom_Deliveries"."ID") AS "ID",
                    "o_custom_Deliveries"."LastUpdatedTimestamp" AS "Time",
                    "o_custom_Deliveries"."ID" AS "Deliveries",
                    "o_custom_SalesOrders"."ID" AS "SalesOrders"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Deliveries" AS "o_custom_Deliveries"
                    LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_SalesOrders" AS "o_custom_SalesOrders" ON ("o_custom_Deliveries"."SalesOrders_ID" = "o_custom_SalesOrders"."ID")
                WHERE ("o_custom_Deliveries"."DeliveryStatus" = 'Delivered')) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceivedAtWarehouse_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceivedAtWarehouse";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceivedAtWarehouse";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceivedAtWarehouse_tmp" RENAME TO t_e_custom_GoodsReceivedAtWarehouse;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_EndLoadingSD
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EndLoadingSD_327cdd60" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_EndLoadingSD"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_EndLoadingSD"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_EndLoadingSD"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_EndLoadingSD"."Variant" AS "Variant",
                    CAST("e_celonis_EndLoadingSD"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    "e_celonis_EndLoadingSD"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_EndLoadingSD" AS "e_celonis_EndLoadingSD") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_EndLoadingSD" AS SELECT
    CAST("t_internal_e_custom_EndLoadingSD_327cdd60"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_EndLoadingSD_327cdd60"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_EndLoadingSD_327cdd60"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_EndLoadingSD_327cdd60"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_EndLoadingSD_327cdd60"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_EndLoadingSD_327cdd60"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EndLoadingSD_327cdd60" AS "t_internal_e_custom_EndLoadingSD_327cdd60"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_PaymentMade
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade" ("ID" VARCHAR(25),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade_tmp" ("ID" VARCHAR(25),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to Global schema for factory custom_PaymentMade - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade_tmp" ("ID", "Time", "Procurement_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(25)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Procurement_ID" AS VARCHAR(13)) AS "Procurement_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Procurement" AS "Procurement_ID"
        FROM (SELECT ('PaymentMade_' || "p"."PaymentID") AS "ID",
                    "p"."PaymentDate" AS "Time",
                    "p"."ID" AS "Procurement"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" AS "p"
                WHERE ("p"."PaymentDate" IS NOT NULL)) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PaymentMade_tmp" RENAME TO t_e_custom_PaymentMade;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_PlannedDelivery
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PlannedDelivery_5aaa5006" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_PlannedDelivery"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_PlannedDelivery"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_PlannedDelivery"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_PlannedDelivery"."Variant" AS "Variant",
                    CAST("e_celonis_PlannedDelivery"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    "e_celonis_PlannedDelivery"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_PlannedDelivery" AS "e_celonis_PlannedDelivery") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PlannedDelivery" AS SELECT
    CAST("t_internal_e_custom_PlannedDelivery_5aaa5006"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_PlannedDelivery_5aaa5006"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_PlannedDelivery_5aaa5006"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_PlannedDelivery_5aaa5006"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_PlannedDelivery_5aaa5006"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_PlannedDelivery_5aaa5006"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PlannedDelivery_5aaa5006" AS "t_internal_e_custom_PlannedDelivery_5aaa5006"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_LastOnDockPA
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_LastOnDockPA_a58ccdb8" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."PickingActivities_ID" AS VARCHAR) AS "PickingActivities_ID",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."PickingActivities" AS "PickingActivities_ID",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_LastOnDockPA"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_LastOnDockPA"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_LastOnDockPA"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_LastOnDockPA"."Variant" AS "Variant",
                    CAST("e_celonis_LastOnDockPA"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    CAST("e_celonis_LastOnDockPA"."PickingActivities_ID" AS VARCHAR) AS "PickingActivities",
                    "e_celonis_LastOnDockPA"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_LastOnDockPA" AS "e_celonis_LastOnDockPA") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_LastOnDockPA" AS SELECT
    CAST("t_internal_e_custom_LastOnDockPA_a58ccdb8"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_LastOnDockPA_a58ccdb8"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_LastOnDockPA_a58ccdb8"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_LastOnDockPA_a58ccdb8"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_LastOnDockPA_a58ccdb8"."PickingActivities_ID" AS VARCHAR(255)) AS "PickingActivities_ID",
    CAST("t_internal_e_custom_LastOnDockPA_a58ccdb8"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_LastOnDockPA_a58ccdb8"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_LastOnDockPA_a58ccdb8" AS "t_internal_e_custom_LastOnDockPA_a58ccdb8"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_OrderIntegration
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_OrderIntegration_32308d2e" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."OrderItemSet_ID" AS VARCHAR) AS "OrderItemSet_ID",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."OrderItemSet" AS "OrderItemSet_ID",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_OrderIntegration"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_OrderIntegration"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_OrderIntegration"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_OrderIntegration"."Variant" AS "Variant",
                    CAST("e_celonis_OrderIntegration"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    CAST("e_celonis_OrderIntegration"."OrderItemSet_ID" AS VARCHAR) AS "OrderItemSet",
                    "e_celonis_OrderIntegration"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_OrderIntegration" AS "e_celonis_OrderIntegration") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_OrderIntegration" AS SELECT
    CAST("t_internal_e_custom_OrderIntegration_32308d2e"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_OrderIntegration_32308d2e"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_OrderIntegration_32308d2e"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_OrderIntegration_32308d2e"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_OrderIntegration_32308d2e"."OrderItemSet_ID" AS VARCHAR(255)) AS "OrderItemSet_ID",
    CAST("t_internal_e_custom_OrderIntegration_32308d2e"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_OrderIntegration_32308d2e"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_OrderIntegration_32308d2e" AS "t_internal_e_custom_OrderIntegration_32308d2e"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_InvoiceReceived
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived" ("ID" VARCHAR(29),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived_tmp" ("ID" VARCHAR(29),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to Global schema for factory custom_InvoiceReceived - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived_tmp" ("ID", "Time", "Procurement_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(29)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Procurement_ID" AS VARCHAR(13)) AS "Procurement_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Procurement" AS "Procurement_ID"
        FROM (SELECT ('InvoiceReceived_' || "p"."InvoiceID") AS "ID",
                    "p"."InvoicePostingDate" AS "Time",
                    "p"."ID" AS "Procurement"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" AS "p"
                WHERE ("p"."InvoicePostingDate" IS NOT NULL)) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_InvoiceReceived_tmp" RENAME TO t_e_custom_InvoiceReceived;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_CreatedSalesOrder
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_CreatedSalesOrder_4c49a46a" AS SELECT CAST("type_query"."ID" AS VARCHAR(27)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."SalesOrders_ID" AS VARCHAR(9)) AS "SalesOrders_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."SalesOrders" AS "SalesOrders_ID",
            "attributes_query"."epoch"
        FROM (SELECT ('CreatedSalesOrder_' || "o_custom_SalesOrders"."ID") AS "ID",
                    "o_custom_SalesOrders"."CreatedTimestamp" AS "Time",
                    "o_custom_SalesOrders"."ID" AS "SalesOrders",
                    "o_custom_SalesOrders"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_SalesOrders" AS "o_custom_SalesOrders") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CreatedSalesOrder" AS SELECT
    CAST("t_internal_e_custom_CreatedSalesOrder_4c49a46a"."ID" AS VARCHAR(27)) AS "ID",
    CAST("t_internal_e_custom_CreatedSalesOrder_4c49a46a"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_CreatedSalesOrder_4c49a46a"."SalesOrders_ID" AS VARCHAR(9)) AS "SalesOrders_ID",
    CAST("t_internal_e_custom_CreatedSalesOrder_4c49a46a"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_CreatedSalesOrder_4c49a46a" AS "t_internal_e_custom_CreatedSalesOrder_4c49a46a"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_POCreated
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated" ("ID" VARCHAR(23),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
    "MaterialsSheet_ID" VARCHAR(9),
    "Warehouses_ID" VARCHAR(7),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated_tmp" ("ID" VARCHAR(23),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
    "MaterialsSheet_ID" VARCHAR(9),
    "Warehouses_ID" VARCHAR(7),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to OCPM Schema for factory custom_POCreated - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated_tmp" ("ID", "Time", "Procurement_ID", "MaterialsSheet_ID", "Warehouses_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(23)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Procurement_ID" AS VARCHAR(13)) AS "Procurement_ID",
    CAST("type_query"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID",
    CAST("type_query"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Procurement" AS "Procurement_ID",
            "attributes_query"."MaterialsSheet" AS "MaterialsSheet_ID",
            "attributes_query"."Warehouses" AS "Warehouses_ID"
        FROM (SELECT ('POCreated_' || "p"."PurchaseOrderID") AS "ID",
                    "p"."POCreatedDate" AS "Time",
                    "p"."ID" AS "Procurement",
                    "m"."ID" AS "MaterialsSheet",
                    "w"."ID" AS "Warehouses"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" AS "p"
                    LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_MaterialsSheet" AS "m" ON ("p"."MaterialID" = "m"."ID")
                    LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Warehouses" AS "w" ON ("p"."Plant" = "w"."ID")
                WHERE ("p"."POCreatedDate" IS NOT NULL)) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POCreated_tmp" RENAME TO t_e_custom_POCreated;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_PlannedDeliveryDate
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PlannedDeliveryDate_978ce92a" AS SELECT CAST("type_query"."ID" AS VARCHAR(20)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Deliveries_ID" AS VARCHAR(10)) AS "Deliveries_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Deliveries" AS "Deliveries_ID",
            "attributes_query"."epoch"
        FROM (SELECT ('Delivered_' || "o_custom_Deliveries"."ID") AS "ID",
                    "o_custom_Deliveries"."PlannedDeliveryDate" AS "Time",
                    "o_custom_Deliveries"."ID" AS "Deliveries",
                    "o_custom_Deliveries"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Deliveries" AS "o_custom_Deliveries") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PlannedDeliveryDate" AS SELECT
    CAST("t_internal_e_custom_PlannedDeliveryDate_978ce92a"."ID" AS VARCHAR(20)) AS "ID",
    CAST("t_internal_e_custom_PlannedDeliveryDate_978ce92a"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_PlannedDeliveryDate_978ce92a"."Deliveries_ID" AS VARCHAR(10)) AS "Deliveries_ID",
    CAST("t_internal_e_custom_PlannedDeliveryDate_978ce92a"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PlannedDeliveryDate_978ce92a" AS "t_internal_e_custom_PlannedDeliveryDate_978ce92a"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_TripConfirmed
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_TripConfirmed_46150484" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_TripConfirmed"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_TripConfirmed"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_TripConfirmed"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_TripConfirmed"."Variant" AS "Variant",
                    CAST("e_celonis_TripConfirmed"."Driver_ID" AS VARCHAR) AS "Driver",
                    "e_celonis_TripConfirmed"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_TripConfirmed" AS "e_celonis_TripConfirmed") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_TripConfirmed" AS SELECT
    CAST("t_internal_e_custom_TripConfirmed_46150484"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_TripConfirmed_46150484"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_TripConfirmed_46150484"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_TripConfirmed_46150484"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_TripConfirmed_46150484"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_TripConfirmed_46150484"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_TripConfirmed_46150484" AS "t_internal_e_custom_TripConfirmed_46150484"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_Delivered
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Delivered" ("ID" VARCHAR(20),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
    "SalesOrders_ID" VARCHAR(9),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Delivered_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Delivered_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Delivered_tmp" ("ID" VARCHAR(20),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
    "SalesOrders_ID" VARCHAR(9),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to OCPM Schema for factory custom_Delivered - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Delivered_tmp" ("ID", "Time", "Deliveries_ID", "SalesOrders_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(20)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Deliveries_ID" AS VARCHAR(10)) AS "Deliveries_ID",
    CAST("type_query"."SalesOrders_ID" AS VARCHAR(9)) AS "SalesOrders_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Deliveries" AS "Deliveries_ID",
            "attributes_query"."SalesOrders" AS "SalesOrders_ID"
        FROM (SELECT ('Delivered_' || "o_custom_Deliveries"."ID") AS "ID",
                    "o_custom_Deliveries"."LastUpdatedTimestamp" AS "Time",
                    "o_custom_Deliveries"."ID" AS "Deliveries",
                    "o_custom_SalesOrders"."ID" AS "SalesOrders"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Deliveries" AS "o_custom_Deliveries"
                    LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_SalesOrders" AS "o_custom_SalesOrders" ON ("o_custom_Deliveries"."SalesOrders_ID" = "o_custom_SalesOrders"."ID")
                WHERE ("o_custom_Deliveries"."DeliveryStatus" = 'Delivered')) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Delivered_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Delivered";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Delivered";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Delivered_tmp" RENAME TO t_e_custom_Delivered;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_DriverVisible
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_DriverVisible_a8694614" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_DriverVisible"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_DriverVisible"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_DriverVisible"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_DriverVisible"."Variant" AS "Variant",
                    CAST("e_celonis_DriverVisible"."Driver_ID" AS VARCHAR) AS "Driver",
                    "e_celonis_DriverVisible"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_DriverVisible" AS "e_celonis_DriverVisible") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_DriverVisible" AS SELECT
    CAST("t_internal_e_custom_DriverVisible_a8694614"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_DriverVisible_a8694614"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_DriverVisible_a8694614"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_DriverVisible_a8694614"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_DriverVisible_a8694614"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_DriverVisible_a8694614"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_DriverVisible_a8694614" AS "t_internal_e_custom_DriverVisible_a8694614"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_PRCreated
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated" ("ID" VARCHAR(23),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
    "MaterialsSheet_ID" VARCHAR(9),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated_tmp" ("ID" VARCHAR(23),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
    "MaterialsSheet_ID" VARCHAR(9),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to OCPM Schema for factory custom_PRCreated - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated_tmp" ("ID", "Time", "Procurement_ID", "MaterialsSheet_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(23)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Procurement_ID" AS VARCHAR(13)) AS "Procurement_ID",
    CAST("type_query"."MaterialsSheet_ID" AS VARCHAR(9)) AS "MaterialsSheet_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Procurement" AS "Procurement_ID",
            "attributes_query"."MaterialsSheet" AS "MaterialsSheet_ID"
        FROM (SELECT ('PRCreated_' || "p"."PurchaseRequisitionID") AS "ID",
                    "p"."PRCreatedDate" AS "Time",
                    "p"."ID" AS "Procurement",
                    "m"."ID" AS "MaterialsSheet"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" AS "p"
                    LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_MaterialsSheet" AS "m" ON ("p"."MaterialID" = "m"."ID")
                WHERE ("p"."PRCreatedDate" IS NOT NULL)) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PRCreated_tmp" RENAME TO t_e_custom_PRCreated;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_POApproved
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved" ("ID" VARCHAR(24),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved_tmp" ("ID" VARCHAR(24),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to Global schema for factory custom_POApproved - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved_tmp" ("ID", "Time", "Procurement_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(24)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Procurement_ID" AS VARCHAR(13)) AS "Procurement_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Procurement" AS "Procurement_ID"
        FROM (SELECT ('POApproved_' || "p"."PurchaseOrderID") AS "ID",
                    "p"."POApprovedDate" AS "Time",
                    "p"."ID" AS "Procurement"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" AS "p"
                WHERE ("p"."POApprovedDate" IS NOT NULL)) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_POApproved_tmp" RENAME TO t_e_custom_POApproved;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_TripReceived
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_TripReceived_bb66c8e8" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_TripReceived"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_TripReceived"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_TripReceived"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_TripReceived"."Variant" AS "Variant",
                    CAST("e_celonis_TripReceived"."Driver_ID" AS VARCHAR) AS "Driver",
                    "e_celonis_TripReceived"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_TripReceived" AS "e_celonis_TripReceived") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_TripReceived" AS SELECT
    CAST("t_internal_e_custom_TripReceived_bb66c8e8"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_TripReceived_bb66c8e8"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_TripReceived_bb66c8e8"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_TripReceived_bb66c8e8"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_TripReceived_bb66c8e8"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_TripReceived_bb66c8e8"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_TripReceived_bb66c8e8" AS "t_internal_e_custom_TripReceived_bb66c8e8"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_DeliverAtTheStore
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_DeliverAtTheStore_debc6676" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_DeliverAtTheStore"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_DeliverAtTheStore"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_DeliverAtTheStore"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_DeliverAtTheStore"."Variant" AS "Variant",
                    CAST("e_celonis_DeliverAtTheStore"."Driver_ID" AS VARCHAR) AS "Driver",
                    "e_celonis_DeliverAtTheStore"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_DeliverAtTheStore" AS "e_celonis_DeliverAtTheStore") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_DeliverAtTheStore" AS SELECT
    CAST("t_internal_e_custom_DeliverAtTheStore_debc6676"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_DeliverAtTheStore_debc6676"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_DeliverAtTheStore_debc6676"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_DeliverAtTheStore_debc6676"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_DeliverAtTheStore_debc6676"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_DeliverAtTheStore_debc6676"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_DeliverAtTheStore_debc6676" AS "t_internal_e_custom_DeliverAtTheStore_debc6676"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_ExitSiteSD
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_ExitSiteSD_4596fe04" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_ExitSiteSD"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_ExitSiteSD"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_ExitSiteSD"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_ExitSiteSD"."Variant" AS "Variant",
                    CAST("e_celonis_ExitSiteSD"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    "e_celonis_ExitSiteSD"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_ExitSiteSD" AS "e_celonis_ExitSiteSD") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ExitSiteSD" AS SELECT
    CAST("t_internal_e_custom_ExitSiteSD_4596fe04"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_ExitSiteSD_4596fe04"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_ExitSiteSD_4596fe04"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_ExitSiteSD_4596fe04"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_ExitSiteSD_4596fe04"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_ExitSiteSD_4596fe04"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_ExitSiteSD_4596fe04" AS "t_internal_e_custom_ExitSiteSD_4596fe04"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_Dispatch
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_Dispatch_74b7f5da" AS SELECT CAST("type_query"."ID" AS VARCHAR(19)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Shipments_ID" AS VARCHAR(10)) AS "Shipments_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Shipments" AS "Shipments_ID",
            "attributes_query"."epoch"
        FROM (SELECT ('Dispatch_' || "o_custom_Shipments"."ID") AS "ID",
                    "o_custom_Shipments"."DispatchTimestamp" AS "Time",
                    "o_custom_Shipments"."ID" AS "Shipments",
                    "o_custom_Shipments"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Shipments" AS "o_custom_Shipments") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Dispatch" AS SELECT
    CAST("t_internal_e_custom_Dispatch_74b7f5da"."ID" AS VARCHAR(19)) AS "ID",
    CAST("t_internal_e_custom_Dispatch_74b7f5da"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_Dispatch_74b7f5da"."Shipments_ID" AS VARCHAR(10)) AS "Shipments_ID",
    CAST("t_internal_e_custom_Dispatch_74b7f5da"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_Dispatch_74b7f5da" AS "t_internal_e_custom_Dispatch_74b7f5da"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_EstArrivalTime
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EstArrivalTime_ceb59382" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_EstArrivalTime"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_EstArrivalTime"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_EstArrivalTime"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_EstArrivalTime"."Variant" AS "Variant",
                    CAST("e_celonis_EstArrivalTime"."Driver_ID" AS VARCHAR) AS "Driver",
                    "e_celonis_EstArrivalTime"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_EstArrivalTime" AS "e_celonis_EstArrivalTime") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_EstArrivalTime" AS SELECT
    CAST("t_internal_e_custom_EstArrivalTime_ceb59382"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_EstArrivalTime_ceb59382"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_EstArrivalTime_ceb59382"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_EstArrivalTime_ceb59382"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_EstArrivalTime_ceb59382"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_EstArrivalTime_ceb59382"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EstArrivalTime_ceb59382" AS "t_internal_e_custom_EstArrivalTime_ceb59382"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_StartLoadingSD
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_StartLoadingSD_e95eac68" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_StartLoadingSD"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_StartLoadingSD"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_StartLoadingSD"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_StartLoadingSD"."Variant" AS "Variant",
                    CAST("e_celonis_StartLoadingSD"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    CAST("e_celonis_StartLoadingSD"."Driver_ID" AS VARCHAR) AS "Driver",
                    "e_celonis_StartLoadingSD"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_StartLoadingSD" AS "e_celonis_StartLoadingSD") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_StartLoadingSD" AS SELECT
    CAST("t_internal_e_custom_StartLoadingSD_e95eac68"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_StartLoadingSD_e95eac68"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_StartLoadingSD_e95eac68"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_StartLoadingSD_e95eac68"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_StartLoadingSD_e95eac68"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_StartLoadingSD_e95eac68"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_StartLoadingSD_e95eac68"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_StartLoadingSD_e95eac68" AS "t_internal_e_custom_StartLoadingSD_e95eac68"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_FDPsd
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_FDPsd_9079519b" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_FDPsd"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_FDPsd"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_FDPsd"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_FDPsd"."Variant" AS "Variant",
                    CAST("e_celonis_FDPsd"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    "e_celonis_FDPsd"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_FDPsd" AS "e_celonis_FDPsd") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_FDPsd" AS SELECT CAST("t_internal_e_custom_FDPsd_9079519b"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_FDPsd_9079519b"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_FDPsd_9079519b"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_FDPsd_9079519b"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_FDPsd_9079519b"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_FDPsd_9079519b"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_FDPsd_9079519b" AS "t_internal_e_custom_FDPsd_9079519b"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_EstimatedArrivalTime
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EstimatedArrivalTime_5ce31e51" AS SELECT CAST("type_query"."ID" AS VARCHAR(21)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Shipments_ID" AS VARCHAR(255)) AS "Shipments_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Shipments" AS "Shipments_ID",
            "attributes_query"."epoch"
        FROM (SELECT "base_query"."ID",
                    "base_query"."Time",
                    CAST(NULL AS VARCHAR(255)) AS "Shipments",
                    "base_query"."epoch"
                FROM (SELECT ('EstArrival_' || "o_custom_Shipments"."ID") AS "ID",
                            "o_custom_Shipments"."EstimatedArrivalTimestamp" AS "Time",
                            "o_custom_Shipments"."ID" AS "Shipment",
                            "o_custom_Shipments"."epoch"
                        FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Shipments" AS "o_custom_Shipments") AS "base_query") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_EstimatedArrivalTime" AS SELECT
    CAST("t_internal_e_custom_EstimatedArrivalTime_5ce31e51"."ID" AS VARCHAR(21)) AS "ID",
    CAST("t_internal_e_custom_EstimatedArrivalTime_5ce31e51"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_EstimatedArrivalTime_5ce31e51"."Shipments_ID" AS VARCHAR(255)) AS "Shipments_ID",
    CAST("t_internal_e_custom_EstimatedArrivalTime_5ce31e51"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EstimatedArrivalTime_5ce31e51" AS "t_internal_e_custom_EstimatedArrivalTime_5ce31e51"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_EndPickingAutomatedPA
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EndPickingAutomatedPA_d1678303" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."PickingActivities_ID" AS VARCHAR) AS "PickingActivities_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."PickingActivities" AS "PickingActivities_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_EndPickingAutomatedPA"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_EndPickingAutomatedPA"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_EndPickingAutomatedPA"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_EndPickingAutomatedPA"."Variant" AS "Variant",
                    CAST("e_celonis_EndPickingAutomatedPA"."PickingActivities_ID" AS VARCHAR) AS "PickingActivities",
                    "e_celonis_EndPickingAutomatedPA"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_EndPickingAutomatedPA" AS "e_celonis_EndPickingAutomatedPA") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_EndPickingAutomatedPA" AS SELECT
    CAST("t_internal_e_custom_EndPickingAutomatedPA_d1678303"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_EndPickingAutomatedPA_d1678303"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_EndPickingAutomatedPA_d1678303"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_EndPickingAutomatedPA_d1678303"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_EndPickingAutomatedPA_d1678303"."PickingActivities_ID" AS VARCHAR(255)) AS "PickingActivities_ID",
    CAST("t_internal_e_custom_EndPickingAutomatedPA_d1678303"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EndPickingAutomatedPA_d1678303" AS "t_internal_e_custom_EndPickingAutomatedPA_d1678303"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_TripSent
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_TripSent_6c800b7f" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_TripSent"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_TripSent"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_TripSent"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_TripSent"."Variant" AS "Variant",
                    CAST("e_celonis_TripSent"."Driver_ID" AS VARCHAR) AS "Driver",
                    "e_celonis_TripSent"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_TripSent" AS "e_celonis_TripSent") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_TripSent" AS SELECT
    CAST("t_internal_e_custom_TripSent_6c800b7f"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_TripSent_6c800b7f"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_TripSent_6c800b7f"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_TripSent_6c800b7f"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_TripSent_6c800b7f"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_TripSent_6c800b7f"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_TripSent_6c800b7f" AS "t_internal_e_custom_TripSent_6c800b7f"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_GoodsReceiptPosted
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted" ("ID" VARCHAR(22),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
    "Warehouses_ID" VARCHAR(7),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted_tmp" ("ID" VARCHAR(22),
    "Time" TIMESTAMP,
    "Procurement_ID" VARCHAR(13),
    "Warehouses_ID" VARCHAR(7),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to Global schema for factory custom_GoodsReceiptPosted - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted_tmp" ("ID", "Time", "Procurement_ID", "Warehouses_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(22)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Procurement_ID" AS VARCHAR(13)) AS "Procurement_ID",
    CAST("type_query"."Warehouses_ID" AS VARCHAR(7)) AS "Warehouses_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Procurement" AS "Procurement_ID",
            "attributes_query"."Warehouses" AS "Warehouses_ID"
        FROM (SELECT ('GRPosted_' || "p"."GoodsReceiptID") AS "ID",
                    "p"."GRPostingDate" AS "Time",
                    "p"."ID" AS "Procurement",
                    "w"."ID" AS "Warehouses"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Procurement" AS "p"
                    LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Warehouses" AS "w" ON ("p"."Plant" = "w"."ID")
                WHERE ("p"."GRPostingDate" IS NOT NULL)) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_GoodsReceiptPosted_tmp" RENAME TO t_e_custom_GoodsReceiptPosted;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_Failed
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Failed" ("ID" VARCHAR(20),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Failed_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Failed_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Failed_tmp" ("ID" VARCHAR(20),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to OCPM Schema for factory custom_Failed - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Failed_tmp" ("ID", "Time", "Deliveries_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(20)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Deliveries_ID" AS VARCHAR(10)) AS "Deliveries_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Deliveries" AS "Deliveries_ID"
        FROM (SELECT ('Delivered_' || "o_custom_Deliveries"."ID") AS "ID",
                    "o_custom_Deliveries"."CreatedTimestamp" AS "Time",
                    "o_custom_Deliveries"."ID" AS "Deliveries"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Deliveries" AS "o_custom_Deliveries"
                WHERE ("o_custom_Deliveries"."DeliveryStatus" = 'Failed')) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Failed_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Failed";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Failed";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Failed_tmp" RENAME TO t_e_custom_Failed;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_PlannedDeparture
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PlannedDeparture_67776b3e" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_PlannedDeparture"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_PlannedDeparture"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_PlannedDeparture"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_PlannedDeparture"."Variant" AS "Variant",
                    CAST("e_celonis_PlannedDeparture"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    "e_celonis_PlannedDeparture"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_PlannedDeparture" AS "e_celonis_PlannedDeparture") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PlannedDeparture" AS SELECT
    CAST("t_internal_e_custom_PlannedDeparture_67776b3e"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_PlannedDeparture_67776b3e"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_PlannedDeparture_67776b3e"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_PlannedDeparture_67776b3e"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_PlannedDeparture_67776b3e"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_PlannedDeparture_67776b3e"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PlannedDeparture_67776b3e" AS "t_internal_e_custom_PlannedDeparture_67776b3e"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_DriverAvailable
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_DriverAvailable_832ad0bd" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_DriverAvailable"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_DriverAvailable"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_DriverAvailable"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_DriverAvailable"."Variant" AS "Variant",
                    CAST("e_celonis_DriverAvailable"."Driver_ID" AS VARCHAR) AS "Driver",
                    "e_celonis_DriverAvailable"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_DriverAvailable" AS "e_celonis_DriverAvailable") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_DriverAvailable" AS SELECT
    CAST("t_internal_e_custom_DriverAvailable_832ad0bd"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_DriverAvailable_832ad0bd"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_DriverAvailable_832ad0bd"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_DriverAvailable_832ad0bd"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_DriverAvailable_832ad0bd"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_DriverAvailable_832ad0bd"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_DriverAvailable_832ad0bd" AS "t_internal_e_custom_DriverAvailable_832ad0bd"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_PickandPack
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PickandPack_b1ba0fa8" AS SELECT CAST("type_query"."ID" AS VARCHAR(23)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Packaging_ID" AS VARCHAR(10)) AS "Packaging_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Packaging" AS "Packaging_ID",
            "attributes_query"."epoch"
        FROM (SELECT ('Pick and Pack' || "o_custom_Deliveries"."ID") AS "ID",
                    "o_custom_Deliveries"."PackingTimestamp" AS "Time",
                    "o_custom_Deliveries"."ID" AS "Packaging",
                    "o_custom_Deliveries"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Deliveries" AS "o_custom_Deliveries") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PickandPack" AS SELECT
    CAST("t_internal_e_custom_PickandPack_b1ba0fa8"."ID" AS VARCHAR(23)) AS "ID",
    CAST("t_internal_e_custom_PickandPack_b1ba0fa8"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_PickandPack_b1ba0fa8"."Packaging_ID" AS VARCHAR(10)) AS "Packaging_ID",
    CAST("t_internal_e_custom_PickandPack_b1ba0fa8"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PickandPack_b1ba0fa8" AS "t_internal_e_custom_PickandPack_b1ba0fa8"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_CustomerAllocationFinalised
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CustomerAllocationFinalised" ("ID" VARCHAR(32),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CustomerAllocationFinalised_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CustomerAllocationFinalised_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CustomerAllocationFinalised_tmp" ("ID" VARCHAR(32),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to OCPM Schema for factory custom_CustomerAllocationFinalised - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CustomerAllocationFinalised_tmp" ("ID", "Time", "Deliveries_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(32)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Deliveries_ID" AS VARCHAR(10)) AS "Deliveries_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Deliveries" AS "Deliveries_ID"
        FROM (SELECT ('Cross-Docking_Transfer' || "o_custom_Deliveries"."ID") AS "ID",
                    "o_custom_Deliveries"."LastUpdatedTimestamp" AS "Time",
                    "o_custom_Deliveries"."ID" AS "Deliveries",
                    "o_custom_SalesOrders"."ID" AS "SalesOrders"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Deliveries" AS "o_custom_Deliveries"
                    LEFT JOIN "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_SalesOrders" AS "o_custom_SalesOrders" ON ("o_custom_Deliveries"."SalesOrders_ID" = "o_custom_SalesOrders"."ID")
                WHERE ("o_custom_Deliveries"."DeliveryStatus" = 'Delivered')) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CustomerAllocationFinalised_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CustomerAllocationFinalised";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CustomerAllocationFinalised";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_CustomerAllocationFinalised_tmp" RENAME TO t_e_custom_CustomerAllocationFinalised;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_OrderEntry
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_OrderEntry_0a7aea94" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."OrderItemSet_ID" AS VARCHAR) AS "OrderItemSet_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."OrderItemSet" AS "OrderItemSet_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_OrderEntry"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_OrderEntry"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_OrderEntry"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_OrderEntry"."Variant" AS "Variant",
                    CAST("e_celonis_OrderEntry"."OrderItemSet_ID" AS VARCHAR) AS "OrderItemSet",
                    "e_celonis_OrderEntry"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_OrderEntry" AS "e_celonis_OrderEntry") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_OrderEntry" AS SELECT
    CAST("t_internal_e_custom_OrderEntry_0a7aea94"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_OrderEntry_0a7aea94"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_OrderEntry_0a7aea94"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_OrderEntry_0a7aea94"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_OrderEntry_0a7aea94"."OrderItemSet_ID" AS VARCHAR(255)) AS "OrderItemSet_ID",
    CAST("t_internal_e_custom_OrderEntry_0a7aea94"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_OrderEntry_0a7aea94" AS "t_internal_e_custom_OrderEntry_0a7aea94"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_EstArrivalStore
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EstArrivalStore_4734bcf8" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_EstArrivalStore"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_EstArrivalStore"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_EstArrivalStore"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_EstArrivalStore"."Variant" AS "Variant",
                    CAST("e_celonis_EstArrivalStore"."Driver_ID" AS VARCHAR) AS "Driver",
                    CAST("e_celonis_EstArrivalStore"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    "e_celonis_EstArrivalStore"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_EstArrivalStore" AS "e_celonis_EstArrivalStore") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_EstArrivalStore" AS SELECT
    CAST("t_internal_e_custom_EstArrivalStore_4734bcf8"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_EstArrivalStore_4734bcf8"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_EstArrivalStore_4734bcf8"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_EstArrivalStore_4734bcf8"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_EstArrivalStore_4734bcf8"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_EstArrivalStore_4734bcf8"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_EstArrivalStore_4734bcf8"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EstArrivalStore_4734bcf8" AS "t_internal_e_custom_EstArrivalStore_4734bcf8"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_ShipmentInTransit
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ShipmentInTransit" ("ID" VARCHAR(28),
    "Time" TIMESTAMP,
    "Shipments_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ShipmentInTransit_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ShipmentInTransit_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ShipmentInTransit_tmp" ("ID" VARCHAR(28),
    "Time" TIMESTAMP,
    "Shipments_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to OCPM Schema for factory custom_ShipmentInTransit - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ShipmentInTransit_tmp" ("ID", "Time", "Shipments_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(28)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Shipments_ID" AS VARCHAR(10)) AS "Shipments_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Shipments" AS "Shipments_ID"
        FROM (SELECT ('ShipmentInTransit_' || "o_custom_Shipments"."ID") AS "ID",
                    "o_custom_Shipments"."CreatedTimestamp" AS "Time",
                    "o_custom_Shipments"."ID" AS "Shipments"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Shipments" AS "o_custom_Shipments"
                WHERE ("o_custom_Shipments"."ShipmentStatus" = 'In_Transit')) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ShipmentInTransit_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ShipmentInTransit";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ShipmentInTransit";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_ShipmentInTransit_tmp" RENAME TO t_e_custom_ShipmentInTransit;

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_PlannedDeliveryTime
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PlannedDeliveryTime_b5eeb5f9" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."Driver_ID" AS VARCHAR) AS "Driver_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."Driver" AS "Driver_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_PlannedDeliveryTime"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_PlannedDeliveryTime"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_PlannedDeliveryTime"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_PlannedDeliveryTime"."Variant" AS "Variant",
                    CAST("e_celonis_PlannedDeliveryTime"."Driver_ID" AS VARCHAR) AS "Driver",
                    "e_celonis_PlannedDeliveryTime"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_PlannedDeliveryTime" AS "e_celonis_PlannedDeliveryTime") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_PlannedDeliveryTime" AS SELECT
    CAST("t_internal_e_custom_PlannedDeliveryTime_b5eeb5f9"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_PlannedDeliveryTime_b5eeb5f9"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_PlannedDeliveryTime_b5eeb5f9"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_PlannedDeliveryTime_b5eeb5f9"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_PlannedDeliveryTime_b5eeb5f9"."Driver_ID" AS VARCHAR(255)) AS "Driver_ID",
    CAST("t_internal_e_custom_PlannedDeliveryTime_b5eeb5f9"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_PlannedDeliveryTime_b5eeb5f9" AS "t_internal_e_custom_PlannedDeliveryTime_b5eeb5f9"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_EndPickingManualDate
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EndPickingManualDate_cc22ccec" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."PickingActivities_ID" AS VARCHAR) AS "PickingActivities_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."PickingActivities" AS "PickingActivities_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_EndPickingManualDate"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_EndPickingManualDate"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_EndPickingManualDate"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_EndPickingManualDate"."Variant" AS "Variant",
                    CAST("e_celonis_EndPickingManualDate"."PickingActivities_ID" AS VARCHAR) AS "PickingActivities",
                    "e_celonis_EndPickingManualDate"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_EndPickingManualDate" AS "e_celonis_EndPickingManualDate") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_EndPickingManualDate" AS SELECT
    CAST("t_internal_e_custom_EndPickingManualDate_cc22ccec"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_EndPickingManualDate_cc22ccec"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_EndPickingManualDate_cc22ccec"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_EndPickingManualDate_cc22ccec"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_EndPickingManualDate_cc22ccec"."PickingActivities_ID" AS VARCHAR(255)) AS "PickingActivities_ID",
    CAST("t_internal_e_custom_EndPickingManualDate_cc22ccec"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_EndPickingManualDate_cc22ccec" AS "t_internal_e_custom_EndPickingManualDate_cc22ccec"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_DeliverAtTheStoreSD
-- Type: CREATE_VIEW
-- Source: 5fcc8141, 5fcc8141
-- Target: 
-- ============================================
/*
This transformation is commented out to improve data job execution efficiency. The transformation
was already run at publish time. Running it again has no effect.
-- 1) create or replace views

-- Internal View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_DeliverAtTheStoreSD_614e0f85" AS SELECT CAST("type_query"."ID" AS VARCHAR) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("type_query"."Variant" AS BIGINT) AS "Variant",
    CAST("type_query"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery_ID",
    CAST("type_query"."epoch" AS BIGINT) AS "epoch"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."ExecutedBy" AS "ExecutedBy",
            "attributes_query"."Variant" AS "Variant",
            "attributes_query"."StoreDelivery" AS "StoreDelivery_ID",
            "attributes_query"."epoch"
        FROM (SELECT CAST("e_celonis_DeliverAtTheStoreSD"."ID" AS VARCHAR) AS "ID",
                    CAST("e_celonis_DeliverAtTheStoreSD"."Time" AS TIMESTAMP) AS "Time",
                    "e_celonis_DeliverAtTheStoreSD"."ExecutedBy" AS "ExecutedBy",
                    "e_celonis_DeliverAtTheStoreSD"."Variant" AS "Variant",
                    CAST("e_celonis_DeliverAtTheStoreSD"."StoreDelivery_ID" AS VARCHAR) AS "StoreDelivery",
                    "e_celonis_DeliverAtTheStoreSD"."epoch"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_42b45347-813c-44bf-8d36-7f89ee4f14a3"."e_celonis_DeliverAtTheStoreSD" AS "e_celonis_DeliverAtTheStoreSD") AS "attributes_query") AS "type_query"-- Entity View
CREATE OR REPLACE VIEW "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_DeliverAtTheStoreSD" AS SELECT
    CAST("t_internal_e_custom_DeliverAtTheStoreSD_614e0f85"."ID" AS VARCHAR(255)) AS "ID",
    CAST("t_internal_e_custom_DeliverAtTheStoreSD_614e0f85"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("t_internal_e_custom_DeliverAtTheStoreSD_614e0f85"."ExecutedBy" AS VARCHAR(80)) AS "ExecutedBy",
    CAST("t_internal_e_custom_DeliverAtTheStoreSD_614e0f85"."Variant" AS BIGINT) AS "Variant",
    CAST("t_internal_e_custom_DeliverAtTheStoreSD_614e0f85"."StoreDelivery_ID" AS VARCHAR(255)) AS "StoreDelivery_ID",
    CAST("t_internal_e_custom_DeliverAtTheStoreSD_614e0f85"."epoch" AS BIGINT) AS "epoch"
FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_internal_e_custom_DeliverAtTheStoreSD_614e0f85" AS "t_internal_e_custom_DeliverAtTheStoreSD_614e0f85"*/

-- ============================================
-- Transformation: transformation_ENTITY_EVENT_custom_Returned
-- Type: CREATE_TABLE
-- Source: 5fcc8141
-- Target: IF
-- ============================================
-- 1) create tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Returned" ("ID" VARCHAR(20),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 2) drop tmp tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Returned_tmp";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Returned_tmp";
-- 3) create tmp tables
CREATE TABLE IF NOT EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Returned_tmp" ("ID" VARCHAR(20),
    "Time" TIMESTAMP,
    "Deliveries_ID" VARCHAR(10),
PRIMARY KEY ("ID") ENABLED);
-- 4) insert into tmp tables
--   a) set schema to OCPM Schema for factory custom_Returned - 1
SET SEARCH_PATH TO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM";

--   b) inserts
INSERT INTO "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Returned_tmp" ("ID", "Time", "Deliveries_ID")
SELECT CAST("type_query"."ID" AS VARCHAR(20)) AS "ID",
    CAST("type_query"."Time" AS TIMESTAMP(6)) AS "Time",
    CAST("type_query"."Deliveries_ID" AS VARCHAR(10)) AS "Deliveries_ID"
FROM (SELECT "attributes_query"."ID" AS "ID",
            "attributes_query"."Time" AS "Time",
            "attributes_query"."Deliveries" AS "Deliveries_ID"
        FROM (SELECT ('Delivered_' || "o_custom_Deliveries"."ID") AS "ID",
                    "o_custom_Deliveries"."CreatedTimestamp" AS "Time",
                    "o_custom_Deliveries"."ID" AS "Deliveries"
                FROM "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_o_custom_Deliveries" AS "o_custom_Deliveries"
                WHERE ("o_custom_Deliveries"."DeliveryStatus" = 'Returned')) AS "attributes_query") AS "type_query";

SELECT ANALYZE_STATISTICS('"5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Returned_tmp"');
-- 5) drop and rename tables
DROP TABLE IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Returned";
DROP VIEW IF EXISTS "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Returned";
ALTER TABLE "5fcc8141-bb01-4c55-a7a3-b458851d3d6a_OCDM"."t_e_custom_Returned_tmp" RENAME TO t_e_custom_Returned;

