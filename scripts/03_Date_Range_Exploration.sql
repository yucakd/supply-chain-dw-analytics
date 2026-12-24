/*
====================================================
03 - Date Range Exploration
====================================================
Purpose:
Determine the temporal boundaries of the dataset
and understand the historical coverage.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Order Date Range

SELECT
    MIN(d.full_date) AS first_order_date,
    MAX(d.full_date) AS last_order_date,
    DATEDIFF(
        MONTH,
        MIN(d.full_date),
        MAX(d.full_date)
    ) AS order_range_months
FROM dbo.fact_order_items f
JOIN dbo.dim_date d
    ON f.order_date_key = d.date_key;


-- 2. Shipping Date Range

SELECT
    MIN(d.full_date) AS first_shipping_date,
    MAX(d.full_date) AS last_shipping_date,
    DATEDIFF(
        MONTH,
        MIN(d.full_date),
        MAX(d.full_date)
    ) AS shipping_range_months
FROM dbo.fact_order_items f
JOIN dbo.dim_date d
    ON f.shipping_date_key = d.date_key;


-- 3. Orders by Year

SELECT
    d.year_number,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_date d
    ON f.order_date_key = d.date_key
GROUP BY d.year_number
ORDER BY d.year_number;