-- 14 Report | Shipping report: shipping modes,
-- delivery performance, shipping duration and sales

USE SupplyChainAnalytics;
GO

IF OBJECT_ID('dbo.report_shipping', 'V') IS NOT NULL
    DROP VIEW dbo.report_shipping;
GO

CREATE VIEW dbo.report_shipping AS

WITH shipping_aggregation AS (
    SELECT
        s.shipping_key,
        s.shipping_mode,
        s.delivery_status,

        COUNT(DISTINCT f.order_id) AS total_orders,
        COUNT(DISTINCT f.customer_key) AS total_customers,

        SUM(f.quantity) AS total_quantity,
        SUM(f.sales) AS total_sales,
        SUM(f.total_after_discount) AS total_after_discount,
        SUM(f.profit) AS total_profit,

        AVG(CAST(f.days_for_shipping_real AS FLOAT))
            AS avg_shipping_days,

        AVG(CAST(f.days_for_shipment_scheduled AS FLOAT))
            AS avg_scheduled_days

    FROM dbo.fact_order_items f

    JOIN dbo.dim_shipping s
        ON f.shipping_key = s.shipping_key

    GROUP BY
        s.shipping_key,
        s.shipping_mode,
        s.delivery_status
),

shipping_report AS (
    SELECT
        shipping_key,
        shipping_mode,
        delivery_status,

        total_orders,
        total_customers,
        total_quantity,
        total_sales,
        total_profit,

        CAST(avg_shipping_days AS DECIMAL(10,2))
            AS avg_shipping_days,

        CAST(avg_scheduled_days AS DECIMAL(10,2))
            AS avg_scheduled_days,

        CAST(
            avg_shipping_days - avg_scheduled_days
            AS DECIMAL(10,2)
        ) AS avg_delay_days,

        CAST(
            100.0 * total_profit / NULLIF(total_after_discount, 0)
            AS DECIMAL(10,2)
        ) AS profit_margin

    FROM shipping_aggregation
)

SELECT *
FROM shipping_report;
GO