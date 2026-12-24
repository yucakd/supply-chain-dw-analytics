/*
====================================================
00 - Initialize Supply Chain Analytics
====================================================
*/

-- 1. Create Analytics Database

CREATE DATABASE SupplyChainAnalytics;
GO

USE SupplyChainAnalytics;
GO

-- 2. Transfer Dimension Views to Tables

SELECT * INTO dbo.dim_customer
FROM SupplyChainWarehouse.gold.dim_customer;

SELECT * INTO dbo.dim_product
FROM SupplyChainWarehouse.gold.dim_product;

SELECT * INTO dbo.dim_category
FROM SupplyChainWarehouse.gold.dim_category;

SELECT * INTO dbo.dim_department
FROM SupplyChainWarehouse.gold.dim_department;

SELECT * INTO dbo.dim_geography
FROM SupplyChainWarehouse.gold.dim_geography;

SELECT * INTO dbo.dim_shipping
FROM SupplyChainWarehouse.gold.dim_shipping;

SELECT * INTO dbo.dim_date
FROM SupplyChainWarehouse.gold.dim_date;

-- 3. Transfer Fact View to Table

SELECT * INTO dbo.fact_order_items
FROM SupplyChainWarehouse.gold.fact_order_items;
GO