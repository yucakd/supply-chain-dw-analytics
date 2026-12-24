/*
====================================================
05 - Magnitude Analysis
====================================================
Purpose:
Analyze sales, profit, quantity and orders
across different business dimensions.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Sales and Profit by Department

SELECT
    d.department_name,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    SUM(f.quantity) AS total_quantity,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
JOIN dbo.dim_category c
    ON p.category_id = c.category_id
JOIN dbo.dim_department d
    ON c.department_id = d.department_id
GROUP BY d.department_name
ORDER BY total_sales DESC;


-- 2. Sales and Profit by Category

SELECT
    c.category_name,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    SUM(f.quantity) AS total_quantity
FROM dbo.fact_order_items f
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
JOIN dbo.dim_category c
    ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY total_sales DESC;


-- 3. Sales and Profit by Market

SELECT
    g.market,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_geography g
    ON f.geography_key = g.geography_key
GROUP BY g.market
ORDER BY total_sales DESC;


-- 4. Sales and Profit by Country

SELECT
    g.order_country,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_geography g
    ON f.geography_key = g.geography_key
GROUP BY g.order_country
ORDER BY total_sales DESC;


-- 5. Sales and Profit by Customer Segment

SELECT
    c.customer_segment,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    COUNT(DISTINCT f.customer_key) AS total_customers,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_customer c
    ON f.customer_key = c.customer_key
GROUP BY c.customer_segment
ORDER BY total_sales DESC;


-- 6. Sales and Profit by Shipping Mode

SELECT
    s.shipping_mode,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_shipping s
    ON f.shipping_key = s.shipping_key
GROUP BY s.shipping_mode
ORDER BY total_sales DESC;


-- 7. Sales and Profit by Payment Type

SELECT
    payment_type,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    COUNT(DISTINCT order_id) AS total_orders
FROM dbo.fact_order_items
GROUP BY payment_type
ORDER BY total_sales DESC;