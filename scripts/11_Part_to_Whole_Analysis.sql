/*
====================================================
11 - Part to Whole Analysis
====================================================
Purpose:
Analyze the percentage contribution of each
business dimension to total sales and profit.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Sales Contribution by Department

WITH department_sales AS (
    SELECT
        d.department_name,
        SUM(f.sales) AS total_sales
    FROM dbo.fact_order_items f
    JOIN dbo.dim_product p
        ON f.product_key = p.product_key
    JOIN dbo.dim_category c
        ON p.category_id = c.category_id
    JOIN dbo.dim_department d
        ON c.department_id = d.department_id
    GROUP BY d.department_name
)
SELECT
    department_name,
    total_sales,
    SUM(total_sales) OVER () AS overall_sales,
    ROUND(
        total_sales * 100.0 /
        NULLIF(SUM(total_sales) OVER (), 0), 2
    ) AS sales_percentage
FROM department_sales
ORDER BY sales_percentage DESC;


-- 2. Sales Contribution by Category

WITH category_sales AS (
    SELECT
        c.category_name,
        SUM(f.sales) AS total_sales
    FROM dbo.fact_order_items f
    JOIN dbo.dim_product p
        ON f.product_key = p.product_key
    JOIN dbo.dim_category c
        ON p.category_id = c.category_id
    GROUP BY c.category_name
)
SELECT
    category_name,
    total_sales,
    ROUND(
        total_sales * 100.0 /
        NULLIF(SUM(total_sales) OVER (), 0), 2
    ) AS sales_percentage
FROM category_sales
ORDER BY sales_percentage DESC;


-- 3. Sales Contribution by Market

WITH market_sales AS (
    SELECT
        g.market,
        SUM(f.sales) AS total_sales
    FROM dbo.fact_order_items f
    JOIN dbo.dim_geography g
        ON f.geography_key = g.geography_key
    GROUP BY g.market
)
SELECT
    market,
    total_sales,
    ROUND(
        total_sales * 100.0 /
        NULLIF(SUM(total_sales) OVER (), 0), 2
    ) AS sales_percentage
FROM market_sales
ORDER BY sales_percentage DESC;


-- 4. Sales Contribution by Country

WITH country_sales AS (
    SELECT
        g.order_country,
        SUM(f.sales) AS total_sales
    FROM dbo.fact_order_items f
    JOIN dbo.dim_geography g
        ON f.geography_key = g.geography_key
    GROUP BY g.order_country
)
SELECT
    order_country,
    total_sales,
    ROUND(
        total_sales * 100.0 /
        NULLIF(SUM(total_sales) OVER (), 0), 2
    ) AS sales_percentage
FROM country_sales
ORDER BY sales_percentage DESC;


-- 5. Sales Contribution by Customer Segment

WITH segment_sales AS (
    SELECT
        c.customer_segment,
        SUM(f.sales) AS total_sales
    FROM dbo.fact_order_items f
    JOIN dbo.dim_customer c
        ON f.customer_key = c.customer_key
    GROUP BY c.customer_segment
)
SELECT
    customer_segment,
    total_sales,
    ROUND(
        total_sales * 100.0 /
        NULLIF(SUM(total_sales) OVER (), 0), 2
    ) AS sales_percentage
FROM segment_sales
ORDER BY sales_percentage DESC;


-- 6. Profit Contribution by Department

WITH department_profit AS (
    SELECT
        d.department_name,
        SUM(f.profit) AS total_profit
    FROM dbo.fact_order_items f
    JOIN dbo.dim_product p
        ON f.product_key = p.product_key
    JOIN dbo.dim_category c
        ON p.category_id = c.category_id
    JOIN dbo.dim_department d
        ON c.department_id = d.department_id
    GROUP BY d.department_name
)
SELECT
    department_name,
    total_profit,
    ROUND(
        total_profit * 100.0 /
        NULLIF(SUM(total_profit) OVER (), 0), 2
    ) AS profit_percentage
FROM department_profit
ORDER BY profit_percentage DESC;


-- 7. Order Status Distribution

SELECT
    order_status,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER (), 0), 2
    ) AS record_percentage
FROM dbo.fact_order_items
GROUP BY order_status
ORDER BY record_percentage DESC;


-- 8. Shipping Mode Distribution

SELECT
    s.shipping_mode,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER (), 0), 2
    ) AS record_percentage
FROM dbo.fact_order_items f
JOIN dbo.dim_shipping s
    ON f.shipping_key = s.shipping_key
GROUP BY s.shipping_mode
ORDER BY record_percentage DESC;