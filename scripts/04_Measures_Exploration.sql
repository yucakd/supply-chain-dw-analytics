/*
====================================================
04 - Measures Exploration
====================================================
Purpose:
Explore the key business metrics of the
Supply Chain dataset.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Total Sales

SELECT SUM(sales) AS total_sales
FROM dbo.fact_order_items;


-- 2. Total Quantity Sold

SELECT SUM(quantity) AS total_quantity
FROM dbo.fact_order_items;


-- 3. Total Profit

SELECT SUM(profit) AS total_profit
FROM dbo.fact_order_items;


-- 4. Average Sales

SELECT AVG(sales) AS avg_sales
FROM dbo.fact_order_items;


-- 5. Average Profit

SELECT AVG(profit) AS avg_profit
FROM dbo.fact_order_items;


-- 6. Total Orders

SELECT COUNT(DISTINCT order_id) AS total_orders
FROM dbo.fact_order_items;


-- 7. Total Products

SELECT COUNT(*) AS total_products
FROM dbo.dim_product;


-- 8. Total Customers

SELECT COUNT(*) AS total_customers
FROM dbo.dim_customer;


-- 9. Total Discount

SELECT SUM(discount) AS total_discount
FROM dbo.fact_order_items;


-- 10. Average Shipping Days

SELECT
    AVG(CAST(days_for_shipping_real AS DECIMAL(10,2)))
        AS avg_shipping_days
FROM dbo.fact_order_items;


-- 11. Profit Margin

SELECT
    SUM(profit) * 100.0 / NULLIF(SUM(total_after_discount), 0)
        AS profit_margin_percentage
FROM dbo.fact_order_items;

-- 12. Late Delivery Risk Rate

SELECT
    100.0 * SUM(CASE WHEN late_delivery_risk = 1
                     THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0) AS late_delivery_risk_percentage
FROM dbo.fact_order_items;


-- 13. Business Key Metrics

SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_key) AS total_customers,
    COUNT(DISTINCT product_key) AS total_products,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    AVG(sales) AS avg_sales,
    AVG(profit) AS avg_profit,
    SUM(profit) / NULLIF(SUM(total_after_discount), 0) * 100
        AS profit_margin_percentage
FROM dbo.fact_order_items;