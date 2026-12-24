-- 13 Report | Product report: product details, sales, profit,
-- order frequency and customer performance in one view

USE SupplyChainAnalytics;
GO

IF OBJECT_ID('dbo.report_products', 'V') IS NOT NULL
    DROP VIEW dbo.report_products;
GO

CREATE VIEW dbo.report_products AS

WITH product_aggregation AS (
    SELECT
        p.product_key,
        p.product_card_id,
        p.product_name,
        p.product_price,

        cat.category_name,
        dep.department_name,

        COUNT(DISTINCT f.order_id) AS total_orders,
        COUNT(DISTINCT f.customer_key) AS total_customers,

        SUM(f.quantity) AS total_quantity,
        SUM(f.sales) AS total_sales,
        SUM(f.total_after_discount) AS total_after_discount,
        SUM(f.profit) AS total_profit,

        MIN(d.full_date) AS first_order_date,
        MAX(d.full_date) AS last_order_date

    FROM dbo.fact_order_items f

    JOIN dbo.dim_product p
        ON f.product_key = p.product_key

    LEFT JOIN dbo.dim_category cat
        ON p.category_id = cat.category_id

    LEFT JOIN dbo.dim_department dep
        ON cat.department_id = dep.department_id

    JOIN dbo.dim_date d
        ON f.order_date_key = d.date_key

    GROUP BY
        p.product_key,
        p.product_card_id,
        p.product_name,
        p.product_price,
        cat.category_name,
        dep.department_name
),

product_report AS (
    SELECT
        product_key,
        product_card_id,
        product_name,
        product_price,
        category_name,
        department_name,

        total_orders,
        total_customers,
        total_quantity,
        total_sales,
        total_profit,

        CAST(
            total_sales * 1.0 / NULLIF(total_quantity, 0)
            AS DECIMAL(18,2)
        ) AS average_selling_price,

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

    FROM product_aggregation
)

SELECT *
FROM product_report;
GO