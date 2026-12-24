/*
====================================================
01 - Database Exploration
====================================================
Purpose:
Explore the structure of the analytics database.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. List all tables

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


-- 2. Explore columns and data types

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME, ORDINAL_POSITION;


-- 3. Count tables

SELECT
    COUNT(*) AS total_tables
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
    AND TABLE_SCHEMA = 'dbo';


-- 4. Explore fact table

SELECT TOP 10 *
FROM dbo.fact_order_items;


-- 5. Explore dimension tables

SELECT TOP 10 * FROM dbo.dim_customer;
SELECT TOP 10 * FROM dbo.dim_product;
SELECT TOP 10 * FROM dbo.dim_category;
SELECT TOP 10 * FROM dbo.dim_department;
SELECT TOP 10 * FROM dbo.dim_geography;
SELECT TOP 10 * FROM dbo.dim_shipping;
SELECT TOP 10 * FROM dbo.dim_date;