/*
====================================================
07 - Change Over Time Analysis
====================================================
Purpose:
Analyze sales, profit and order trends over time.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Yearly Sales and Profit

SELECT
    d.year_number,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_date d
    ON f.order_date_key = d.date_key
GROUP BY d.year_number
ORDER BY d.year_number;


-- 2. Monthly Sales and Profit

SELECT
    d.year_number,
    d.month_number,
    d.month_name,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_date d
    ON f.order_date_key = d.date_key
GROUP BY
    d.year_number,
    d.month_number,
    d.month_name
ORDER BY
    d.year_number,
    d.month_number;


-- 3. Quarterly Sales Trend

SELECT
    d.year_number,
    d.quarter_number,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit
FROM dbo.fact_order_items f
JOIN dbo.dim_date d
    ON f.order_date_key = d.date_key
GROUP BY
    d.year_number,
    d.quarter_number
ORDER BY
    d.year_number,
    d.quarter_number;


-- 4. Monthly Sales by Department

SELECT
    d.year_number,
    d.month_number,
    dep.department_name,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit
FROM dbo.fact_order_items f
JOIN dbo.dim_date d
    ON f.order_date_key = d.date_key
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
JOIN dbo.dim_category c
    ON p.category_id = c.category_id
JOIN dbo.dim_department dep
    ON c.department_id = dep.department_id
GROUP BY
    d.year_number,
    d.month_number,
    dep.department_name
ORDER BY
    d.year_number,
    d.month_number,
    total_sales DESC;


-- 5. Monthly Sales by Market

SELECT
    d.year_number,
    d.month_number,
    g.market,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit
FROM dbo.fact_order_items f
JOIN dbo.dim_date d
    ON f.order_date_key = d.date_key
JOIN dbo.dim_geography g
    ON f.geography_key = g.geography_key
GROUP BY
    d.year_number,
    d.month_number,
    g.market
ORDER BY
    d.year_number,
    d.month_number,
    total_sales DESC;