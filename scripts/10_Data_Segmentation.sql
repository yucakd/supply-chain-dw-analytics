/*
====================================================
10 - Data Segmentation
====================================================
Purpose:
Segment customers and orders based on spending,
order frequency and profitability.
Thresholds are based on the data distribution of customers:
- Sales: median ~1,500, p90 ~4,200 (High >= 4,000, Medium >= 1,500)
- Orders: median 3, p90 7 (Frequent >= 7, Regular >= 3)
- Profit: median ~110, p75 ~400 (High Profit >= 400)
====================================================
*/

USE SupplyChainAnalytics;
GO


-- Check distribution of customer sales and order counts
SELECT DISTINCT
    PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY total_sales)  OVER () AS median_sales,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_sales)  OVER () AS p75_sales,
    PERCENTILE_CONT(0.9)  WITHIN GROUP (ORDER BY total_sales)  OVER () AS p90_sales,
    PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY total_orders) OVER () AS median_orders,
    PERCENTILE_CONT(0.9)  WITHIN GROUP (ORDER BY total_orders) OVER () AS p90_orders
FROM (
    SELECT customer_key, SUM(sales) AS total_sales, COUNT(DISTINCT order_id) AS total_orders
    FROM dbo.fact_order_items
    GROUP BY customer_key
) t; 


-- Check distribution of customer profit
SELECT DISTINCT
    PERCENTILE_CONT(0.1)  WITHIN GROUP (ORDER BY total_profit) OVER () AS p10_profit,
    PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY total_profit) OVER () AS median_profit,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_profit) OVER () AS p75_profit,
    PERCENTILE_CONT(0.9)  WITHIN GROUP (ORDER BY total_profit) OVER () AS p90_profit,
    SUM(CASE WHEN total_profit < 0 THEN 1 ELSE 0 END) OVER ()          AS loss_making_customers
FROM (
    SELECT customer_key, SUM(profit) AS total_profit
    FROM dbo.fact_order_items
    GROUP BY customer_key
) t;


-- 1. Customer Spending Segmentation

WITH customer_spending AS (
    SELECT
        customer_key,
        SUM(sales) AS total_sales
    FROM dbo.fact_order_items
    GROUP BY customer_key
)
SELECT
    customer_key,
    total_sales,
    CASE
        WHEN total_sales >= 4000 THEN 'High Spender'
        WHEN total_sales >= 1500 THEN 'Medium Spender'
        ELSE 'Low Spender'
    END AS spending_segment
FROM customer_spending
ORDER BY total_sales DESC;


-- 2. Customer Order Frequency Segmentation

WITH customer_orders AS (
    SELECT
        customer_key,
        COUNT(DISTINCT order_id) AS total_orders
    FROM dbo.fact_order_items
    GROUP BY customer_key
)
SELECT
    customer_key,
    total_orders,
    CASE
        WHEN total_orders >= 7 THEN 'Frequent'
        WHEN total_orders >= 3 THEN 'Regular'
        ELSE 'Occasional'
    END AS frequency_segment
FROM customer_orders
ORDER BY total_orders DESC;


-- 3. Customer Profitability Segmentation

WITH customer_profit AS (
    SELECT
        customer_key,
        SUM(profit) AS total_profit
    FROM dbo.fact_order_items
    GROUP BY customer_key
)
SELECT
    customer_key,
    total_profit,
    CASE
        WHEN total_profit >= 400 THEN 'High Profit'
        WHEN total_profit > 0 THEN 'Profitable'
        WHEN total_profit = 0 THEN 'Break Even'
        ELSE 'Loss Making'
    END AS profit_segment
FROM customer_profit
ORDER BY total_profit DESC;


-- 4. Order Value Segmentation

WITH order_values AS (
    SELECT
        order_id,
        SUM(sales) AS order_value
    FROM dbo.fact_order_items
    GROUP BY order_id
),
order_segments AS (
    SELECT
        order_id,
        order_value,
        CASE
            WHEN order_value >= 1000 THEN 'High Value'
            WHEN order_value >= 500 THEN 'Medium Value'
            ELSE 'Low Value'
        END AS order_segment
    FROM order_values
)
SELECT
    order_segment,
    COUNT(*) AS total_orders,
    SUM(order_value) AS total_sales,
    AVG(order_value) AS avg_order_value
FROM order_segments
GROUP BY order_segment
ORDER BY total_sales DESC;


-- 5. Customer Segmentation Summary

WITH customer_metrics AS (
    SELECT
        customer_key,
        SUM(sales) AS total_sales,
        SUM(profit) AS total_profit,
        COUNT(DISTINCT order_id) AS total_orders
    FROM dbo.fact_order_items
    GROUP BY customer_key
),
customer_segments AS (
    SELECT
        *,
        CASE
            WHEN total_sales >= 4000 THEN 'High Spender'
            WHEN total_sales >= 1500 THEN 'Medium Spender'
            ELSE 'Low Spender'
        END AS spending_segment
    FROM customer_metrics
)
SELECT
    spending_segment,
    COUNT(*) AS total_customers,
    SUM(total_sales) AS total_sales,
    SUM(total_profit) AS total_profit,
    AVG(CAST(total_orders AS DECIMAL(18,2)))
        AS avg_orders_per_customer
FROM customer_segments
GROUP BY spending_segment
ORDER BY total_sales DESC;