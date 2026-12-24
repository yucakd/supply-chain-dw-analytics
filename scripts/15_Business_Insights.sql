/*
====================================================
15 - Business Insights
====================================================
Purpose:
Answer business questions that the earlier exploration
and ranking scripts do not cover.

Note: profit margin = profit / total_after_discount, the same basis
as the profit_ratio column in the source data.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Discount impact: does a higher discount hurt profit?

WITH banded AS (
    SELECT
        sales,
        discount,
        discount_rate,
        total_after_discount,
        profit,
        CASE
            WHEN discount_rate = 0    THEN 1
            WHEN discount_rate <= 0.05 THEN 2
            WHEN discount_rate <= 0.10 THEN 3
            WHEN discount_rate <= 0.15 THEN 4
            WHEN discount_rate <= 0.20 THEN 5
            ELSE 6
        END AS band_order
    FROM dbo.fact_order_items
)
SELECT
    CHOOSE(band_order, '0%', '1-5%', '6-10%', '11-15%', '16-20%', '21%+')
        AS discount_band,
    COUNT(*) AS order_items,
    SUM(sales) AS gross_sales,
    SUM(discount) AS total_discount,
    CAST(AVG(discount_rate) * 100.0 AS DECIMAL(10,2)) AS avg_discount_percentage,
    SUM(total_after_discount) AS revenue,
    SUM(profit) AS total_profit,
    CAST(SUM(profit) * 100.0 / NULLIF(SUM(total_after_discount), 0)
         AS DECIMAL(10,2)) AS profit_margin,
    CAST(100.0 * SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) / COUNT(*)
         AS DECIMAL(10,2)) AS loss_item_percentage
FROM banded
GROUP BY band_order
ORDER BY band_order;


-- 2. Loss-making order items by department

SELECT
    dep.department_name,
    COUNT(*) AS order_items,
    SUM(CASE WHEN f.profit < 0 THEN 1 ELSE 0 END) AS loss_items,
    CAST(100.0 * SUM(CASE WHEN f.profit < 0 THEN 1 ELSE 0 END) / COUNT(*)
         AS DECIMAL(10,2)) AS loss_item_percentage,
    SUM(CASE WHEN f.profit < 0 THEN f.profit ELSE 0 END) AS total_loss,
    SUM(f.profit) AS net_profit
FROM dbo.fact_order_items f
JOIN dbo.dim_product p
    ON f.product_key = p.product_key
JOIN dbo.dim_category c
    ON p.category_id = c.category_id
JOIN dbo.dim_department dep
    ON c.department_id = dep.department_id
GROUP BY dep.department_name
ORDER BY total_loss ASC;


-- 3. Late delivery by region

SELECT
    g.market,
    g.order_region,
    COUNT(*) AS order_items,
    CAST(100.0 * SUM(CASE WHEN f.late_delivery_risk = 1 THEN 1 ELSE 0 END)
         / COUNT(*) AS DECIMAL(10,2)) AS late_risk_percentage,
    CAST(AVG(CAST(f.days_for_shipping_real AS FLOAT)) AS DECIMAL(10,2))
        AS avg_shipping_days,
    CAST(AVG(CAST(f.days_for_shipment_scheduled AS FLOAT)) AS DECIMAL(10,2))
        AS avg_scheduled_days
FROM dbo.fact_order_items f
JOIN dbo.dim_geography g
    ON f.geography_key = g.geography_key
GROUP BY g.market, g.order_region
ORDER BY late_risk_percentage DESC;


-- 4a. Revenue and profit by order status

SELECT
    order_status,
    COUNT(*) AS order_items,
    SUM(total_after_discount) AS revenue,
    CAST(SUM(total_after_discount) * 100.0
         / NULLIF(SUM(SUM(total_after_discount)) OVER (), 0)
         AS DECIMAL(10,2)) AS revenue_percentage,
    SUM(profit) AS total_profit
FROM dbo.fact_order_items
GROUP BY order_status
ORDER BY revenue DESC;


-- 4b. Suspected fraud rate by payment type

SELECT
    payment_type,
    COUNT(*) AS order_items,
    SUM(CASE WHEN order_status = 'SUSPECTED_FRAUD' THEN 1 ELSE 0 END)
        AS fraud_items,
    CAST(100.0 * SUM(CASE WHEN order_status = 'SUSPECTED_FRAUD' THEN 1 ELSE 0 END)
         / COUNT(*) AS DECIMAL(10,2)) AS fraud_percentage
FROM dbo.fact_order_items
GROUP BY payment_type
ORDER BY fraud_percentage DESC;


-- 5. Product ABC analysis (Pareto)
-- A = products that make up the first 80% of revenue,
-- B = the next 15%, C = the last 5%

WITH product_revenue AS (
    SELECT
        p.product_key,
        SUM(f.total_after_discount) AS revenue
    FROM dbo.fact_order_items f
    JOIN dbo.dim_product p
        ON f.product_key = p.product_key
    GROUP BY p.product_key
),
product_share AS (
    SELECT
        product_key,
        revenue,
        revenue * 100.0 / SUM(revenue) OVER () AS revenue_pct,
        SUM(revenue) OVER (
            ORDER BY revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) * 100.0 / SUM(revenue) OVER () AS cumulative_pct
    FROM product_revenue
),
product_class AS (
    SELECT
        *,
        CASE
            WHEN cumulative_pct - revenue_pct < 80 THEN 'A'
            WHEN cumulative_pct - revenue_pct < 95 THEN 'B'
            ELSE 'C'
        END AS abc_class
    FROM product_share
)
SELECT
    abc_class,
    COUNT(*) AS total_products,
    SUM(revenue) AS revenue,
    CAST(SUM(revenue_pct) AS DECIMAL(10,2)) AS revenue_percentage
FROM product_class
GROUP BY abc_class
ORDER BY abc_class;


-- 6. Monthly sales growth compared to the same month last year

WITH monthly_sales AS (
    SELECT
        d.year_number,
        d.month_number,
        d.month_name,
        SUM(f.total_after_discount) AS revenue
    FROM dbo.fact_order_items f
    JOIN dbo.dim_date d
        ON f.order_date_key = d.date_key
    GROUP BY
        d.year_number,
        d.month_number,
        d.month_name
)
SELECT
    year_number,
    month_number,
    month_name,
    revenue,
    LAG(revenue) OVER (
        PARTITION BY month_number
        ORDER BY year_number
    ) AS revenue_last_year,
    CAST(
        (revenue - LAG(revenue) OVER (PARTITION BY month_number ORDER BY year_number))
        * 100.0
        / NULLIF(LAG(revenue) OVER (PARTITION BY month_number ORDER BY year_number), 0)
        AS DECIMAL(10,2)
    ) AS yoy_growth_percentage
FROM monthly_sales
ORDER BY year_number, month_number;