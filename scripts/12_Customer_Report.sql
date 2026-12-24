-- 12 Report | Customer report: sales, profit, frequency,
-- average order value and recency in one view

USE SupplyChainAnalytics;
GO

IF OBJECT_ID('dbo.report_customers', 'V') IS NOT NULL
    DROP VIEW dbo.report_customers;
GO

CREATE VIEW dbo.report_customers AS

WITH customer_aggregation AS (
    SELECT
        c.customer_key,
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        c.customer_city,
        c.customer_state,
        c.customer_country,

        COUNT(DISTINCT f.order_id) AS total_orders,
        SUM(f.quantity) AS total_quantity,
        SUM(f.sales) AS total_sales,
        SUM(f.total_after_discount) AS total_after_discount,
        SUM(f.profit) AS total_profit,

        COUNT(DISTINCT f.order_date_key) AS shopping_days,
        MIN(d.full_date) AS first_order_date,
        MAX(d.full_date) AS last_order_date

    FROM dbo.fact_order_items f

    JOIN dbo.dim_customer c
        ON f.customer_key = c.customer_key

    JOIN dbo.dim_date d
        ON f.order_date_key = d.date_key

    GROUP BY
        c.customer_key,
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        c.customer_city,
        c.customer_state,
        c.customer_country
),

customer_report AS (
    SELECT
        customer_key,
        customer_id,
        customer_name,
        customer_segment,
        customer_city,
        customer_state,
        customer_country,

        total_orders,
        total_quantity,
        total_sales,
        total_profit,
        shopping_days,

        CAST(
            total_sales * 1.0 / NULLIF(total_orders, 0)
            AS DECIMAL(18,2)
        ) AS average_order_value,

        CAST(
            100.0 * total_profit / NULLIF(total_after_discount, 0)
            AS DECIMAL(10,2)
        ) AS profit_margin,

        first_order_date,
        last_order_date,

        DATEDIFF(
            DAY,
            last_order_date,
            (SELECT MAX(d2.full_date)
             FROM dbo.fact_order_items f2
             JOIN dbo.dim_date d2
                 ON f2.order_date_key = d2.date_key)
        ) AS recency

    FROM customer_aggregation
)

SELECT *
FROM customer_report;
GO