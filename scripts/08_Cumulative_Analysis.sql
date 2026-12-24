/*
====================================================
08 - Cumulative Analysis
====================================================
Purpose:
Analyze cumulative sales, profit and order trends.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Monthly Cumulative Sales

WITH monthly_sales AS (
    SELECT
        d.year_number,
        d.month_number,
        SUM(f.sales) AS total_sales
    FROM dbo.fact_order_items f
    JOIN dbo.dim_date d
        ON f.order_date_key = d.date_key
    GROUP BY
        d.year_number,
        d.month_number
)
SELECT
    year_number,
    month_number,
    total_sales,
    SUM(total_sales) OVER (
        ORDER BY year_number, month_number
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_sales
FROM monthly_sales
ORDER BY year_number, month_number;


-- 2. Year-to-Date Sales and Profit

WITH monthly_performance AS (
    SELECT
        d.year_number,
        d.month_number,
        SUM(f.sales) AS total_sales,
        SUM(f.profit) AS total_profit
    FROM dbo.fact_order_items f
    JOIN dbo.dim_date d
        ON f.order_date_key = d.date_key
    GROUP BY
        d.year_number,
        d.month_number
)
SELECT
    year_number,
    month_number,
    total_sales,
    total_profit,
    SUM(total_sales) OVER (
        PARTITION BY year_number
        ORDER BY month_number
    ) AS ytd_sales,
    SUM(total_profit) OVER (
        PARTITION BY year_number
        ORDER BY month_number
    ) AS ytd_profit
FROM monthly_performance
ORDER BY year_number, month_number;


-- 3. Cumulative Sales by Department

WITH department_sales AS (
    SELECT
        d.year_number,
        d.month_number,
        dep.department_name,
        SUM(f.sales) AS total_sales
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
)
SELECT
    year_number,
    month_number,
    department_name,
    total_sales,
    SUM(total_sales) OVER (
        PARTITION BY department_name, year_number
        ORDER BY month_number
    ) AS ytd_sales
FROM department_sales
ORDER BY department_name, year_number, month_number;


-- 4. Three-Month Moving Average

WITH monthly_sales AS (
    SELECT
        d.year_number,
        d.month_number,
        SUM(f.sales) AS total_sales
    FROM dbo.fact_order_items f
    JOIN dbo.dim_date d
        ON f.order_date_key = d.date_key
    GROUP BY
        d.year_number,
        d.month_number
)
SELECT
    year_number,
    month_number,
    total_sales,
    AVG(total_sales) OVER (
        ORDER BY year_number, month_number
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS moving_avg_3_months
FROM monthly_sales
ORDER BY year_number, month_number;