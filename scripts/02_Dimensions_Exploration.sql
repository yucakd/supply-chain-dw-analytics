/*
====================================================
02 - Dimensions Exploration
====================================================
Purpose:
Explore dimension tables and their unique values.
====================================================
*/

USE SupplyChainAnalytics;
GO

-- 1. Customer Analysis

SELECT COUNT(*) AS total_customers
FROM dbo.dim_customer;

SELECT
    customer_segment,
    COUNT(*) AS customer_count
FROM dbo.dim_customer
GROUP BY customer_segment
ORDER BY customer_count DESC;


-- 2. Product Analysis

SELECT COUNT(*) AS total_products
FROM dbo.dim_product;

SELECT
    MIN(product_price) AS min_price,
    MAX(product_price) AS max_price,
    AVG(product_price) AS avg_price
FROM dbo.dim_product;


-- 3. Category Analysis

SELECT *
FROM dbo.dim_category
ORDER BY category_name;


-- 4. Department Analysis

SELECT *
FROM dbo.dim_department
ORDER BY department_name;


-- 5. Geography Analysis

SELECT
    market,
    COUNT(*) AS geography_count
FROM dbo.dim_geography
GROUP BY market
ORDER BY geography_count DESC;

SELECT DISTINCT
    order_country
FROM dbo.dim_geography
ORDER BY order_country;


-- 6. Shipping Analysis

SELECT
    shipping_mode,
    delivery_status
FROM dbo.dim_shipping
ORDER BY shipping_mode, delivery_status;


-- 7. Date Analysis

SELECT
    MIN(full_date) AS first_date,
    MAX(full_date) AS last_date,
    COUNT(*) AS total_days
FROM dbo.dim_date;

SELECT
    year_number,
    COUNT(*) AS day_count
FROM dbo.dim_date
GROUP BY year_number
ORDER BY year_number;