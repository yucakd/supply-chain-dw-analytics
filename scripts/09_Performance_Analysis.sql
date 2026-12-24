/*
====================================================
09 - Performance Analysis
====================================================
Purpose:
Evaluate business performance across departments,
categories, markets and shipping modes.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Overall Business Performance

SELECT
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS total_quantity,
    SUM(profit) * 100.0 / NULLIF(SUM(total_after_discount), 0)
        AS profit_margin
FROM dbo.fact_order_items;


-- 2. Department Performance

SELECT
    d.department_name,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    SUM(f.profit) * 100.0 / NULLIF(SUM(f.total_after_discount), 0)
        AS profit_margin,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
JOIN dbo.dim_category c
    ON p.category_id = c.category_id
JOIN dbo.dim_department d
    ON c.department_id = d.department_id
GROUP BY d.department_name
ORDER BY profit_margin DESC;


-- 3. Category Performance

SELECT
    c.category_name,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    SUM(f.profit) * 100.0 / NULLIF(SUM(f.total_after_discount), 0)
        AS profit_margin
FROM dbo.fact_order_items f
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
JOIN dbo.dim_category c
    ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY profit_margin DESC;


-- 4. Market Performance

SELECT
    g.market,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    SUM(f.profit) * 100.0 / NULLIF(SUM(f.total_after_discount), 0)
        AS profit_margin,
    COUNT(DISTINCT f.order_id) AS total_orders
FROM dbo.fact_order_items f
JOIN dbo.dim_geography g
    ON f.geography_key = g.geography_key
GROUP BY g.market
ORDER BY profit_margin DESC;


-- 5. Customer Segment Performance

SELECT
    c.customer_segment,
    COUNT(DISTINCT f.customer_key) AS total_customers,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit,
    SUM(f.profit) * 100.0 / NULLIF(SUM(f.total_after_discount), 0)
        AS profit_margin,
    SUM(f.sales) * 1.0 /
        NULLIF(COUNT(DISTINCT f.order_id), 0)
        AS avg_order_value
FROM dbo.fact_order_items f
JOIN dbo.dim_customer c
    ON f.customer_key = c.customer_key
GROUP BY c.customer_segment
ORDER BY total_sales DESC;


-- 6. Shipping Performance

SELECT
    s.shipping_mode,
    COUNT(DISTINCT f.order_id) AS total_orders,
    AVG(CAST(f.days_for_shipping_real AS DECIMAL(10,2)))
        AS avg_shipping_days,
    AVG(CAST(f.days_for_shipment_scheduled AS DECIMAL(10,2)))
        AS avg_scheduled_days,
    100.0 * SUM(CASE WHEN f.late_delivery_risk = 1
                     THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0) AS late_risk_percentage
FROM dbo.fact_order_items f
JOIN dbo.dim_shipping s
    ON f.shipping_key = s.shipping_key
GROUP BY s.shipping_mode
ORDER BY late_risk_percentage DESC;


-- 7. Loss-Making Categories

SELECT
    c.category_name,
    SUM(f.sales) AS total_sales,
    SUM(f.profit) AS total_profit
FROM dbo.fact_order_items f
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
JOIN dbo.dim_category c
    ON p.category_id = c.category_id
GROUP BY c.category_name
HAVING SUM(f.profit) < 0
ORDER BY total_profit ASC;