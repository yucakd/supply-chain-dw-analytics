/*
====================================================
06 - Ranking Analysis
====================================================
Purpose:
Identify top and bottom performers by sales,
profit and order count.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Top 5 Products by Sales

SELECT TOP 5
    p.product_key,
    p.product_name,
    SUM(f.sales) AS total_sales
FROM dbo.fact_order_items f
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
GROUP BY p.product_key, p.product_name
ORDER BY total_sales DESC, p.product_key;


-- 2. Rank Products by Sales

WITH product_sales AS (
    SELECT
        p.product_key,
        p.product_name,
        SUM(f.sales) AS total_sales
    FROM dbo.fact_order_items f
    JOIN dbo.dim_product p
        ON f.product_key = p.product_key
    GROUP BY p.product_key, p.product_name
),
ranked_products AS (
    SELECT
        *,
        RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
    FROM product_sales
)
SELECT *
FROM ranked_products
WHERE sales_rank <= 5
ORDER BY sales_rank, product_key;


-- 3. Bottom 5 Products by Sales

SELECT TOP 5
    p.product_key,
    p.product_name,
    SUM(f.sales) AS total_sales
FROM dbo.fact_order_items f
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
GROUP BY p.product_key, p.product_name
ORDER BY total_sales ASC, p.product_key;


-- 4. Top 5 Customers by Sales

SELECT TOP 5
    c.customer_key,
    c.customer_name,
    SUM(f.sales) AS total_sales
FROM dbo.fact_order_items f
JOIN dbo.dim_customer c
    ON f.customer_key = c.customer_key
GROUP BY c.customer_key, c.customer_name
ORDER BY total_sales DESC, c.customer_key;


-- 5. Top 5 Customers by Order Count

SELECT TOP 5
    c.customer_key,
    c.customer_name,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_customer c
    ON f.customer_key = c.customer_key
GROUP BY c.customer_key, c.customer_name
ORDER BY total_orders DESC, c.customer_key;


-- 6. Bottom 5 Categories by Profit

SELECT TOP 5
    c.category_id,
    c.category_name,
    SUM(f.profit) AS total_profit
FROM dbo.fact_order_items f
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
JOIN dbo.dim_category c
    ON p.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY total_profit ASC, c.category_id;


-- 7. Top 5 Countries by Sales

SELECT TOP 5
    g.order_country,
    SUM(f.sales) AS total_sales,
    RANK() OVER (ORDER BY SUM(f.sales) DESC) AS sales_rank
FROM dbo.fact_order_items f
JOIN dbo.dim_geography g
    ON f.geography_key = g.geography_key
GROUP BY g.order_country
ORDER BY total_sales DESC, g.order_country;