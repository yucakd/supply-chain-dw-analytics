# DataCo Supply Chain Analysis
 
SQL exploratory analysis and a 4-page Power BI dashboard on the DataCo *Supply Chain* star schema: sales and profit, customer segments, product performance, delivery performance and order risk (cancellations and suspected fraud).
 
The analysis runs on top of the star schema built in the companion repository, [supply-chain-datawarehouse](https://github.com/yucakd/supply-chain-datawarehouse) (SQL Server, Bronze → Silver → Gold). The project covers database exploration, dimension and date analysis, key measures, magnitude and ranking analysis, time trends, cumulative analysis, performance evaluation, customer segmentation and business insights on discounts, losses, delays and fraud.
 
## The Data
 
An order history from January 2015 to January 2018: **180,519 order items** placed by **20,652 customers** across **5 markets** and **164 destination countries**, covering 118 products in 51 categories and 11 departments. See the warehouse repository for the full source description and the data model.
 
| Table | Grain |
| --- | --- |
| `fact_order_items` | One row per order item |
| `dim_customer` | One row per customer |
| `dim_product`, `dim_category`, `dim_department` | Product hierarchy: product → category → department |
| `dim_geography` | One row per destination city, state and country (with region and market) |
| `dim_shipping` | One row per shipping mode and delivery status combination |
| `dim_date` | One row per calendar day found in the data, used for both order date and shipping date |
 
---
 
## Analysis Scripts
 
| # | Script | Question it answers |
| --- | --- | --- |
| 01 | `01_Database_Exploration.sql` | Which tables and columns does the analysis database contain? |
| 02 | `02_Dimensions_Exploration.sql` | How many customers, products, categories and countries are there, and which shipping combinations exist? |
| 03 | `03_Date_Range_Exploration.sql` | What period do orders and shipments cover? |
| 04 | `04_Measures_Exploration.sql` | What are the key business metrics: sales, profit, margin, shipping days, late delivery rate? |
| 05 | `05_Magnitude_Analysis.sql` | How do sales and profit split by department, category, market, country, segment, shipping mode and payment type? |
| 06 | `06_Ranking_Analysis.sql` | Which products, customers, categories and countries rank highest and lowest? |
| 07 | `07_Change_Over_Time_Analysis.sql` | How do sales, profit and orders change by year, quarter and month? |
| 08 | `08_Cumulative_Analysis.sql` | What are the cumulative, year-to-date and moving-average sales? |
| 09 | `09_Performance_Analysis.sql` | Which departments, categories, markets and shipping modes perform best on margin, order value and delivery? |
| 10 | `10_Data_Segmentation.sql` | How do customers split by spending, order frequency and profitability, and how do orders split by value? |
| 11 | `11_Part_to_Whole_Analysis.sql` | What share of sales and profit does each dimension contribute? |
| 12 | `12_Customer_Report.sql` | One view per customer: sales, profit, margin, frequency, average order value, recency |
| 13 | `13_Product_Report.sql` | One view per product: sales, buyers, selling price, margin, recency |
| 14 | `14_Shipping_Report.sql` | One view per shipping mode and delivery status: volume, delay, shipping days, margin |
| 15 | `15_Business_Insights.sql` | Does a higher discount hurt profit? Where are losses? Which regions deliver late? How large are cancellations and fraud? Which products make 80% of revenue? How does each month compare with last year? |
| – | `00_init_database_tables.sql` | Creates `SupplyChainAnalytics` and copies the Gold views as tables |
 
Scripts 12 to 14 create the `report_customers`, `report_products` and `report_shipping` views for ad-hoc analysis. The dashboard itself uses the star schema tables and DAX measures.
 
---
 
## Dashboard
 
A 4-page Power BI report on the `SupplyChainAnalytics` database, built with a custom Cyan theme (`DataCo_Cyan_Theme.json`).
 
### 01 - Overview
 
![Overview](dashboard/01_Overview.png)
 
### 02 - Sales & Profit
 
![Sales & Profit](dashboard/02_Sales_and_Profit.png)
 
### 03 - Customers
 
![Customers](dashboard/03_Customers.png)
 
### 04 - Shipping & Risk
 
![Shipping & Risk](dashboard/04_Shipping_and_Risk.png)
 
| Page | Focus | Main visuals |
| --- | --- | --- |
| **Overview** | How is the business doing? | KPI cards (revenue, profit, profit margin, orders, quantity), monthly revenue, revenue by market and department, revenue growth vs. last year by month, profit margin by category |
| **Sales & Profit** | Where is money made and lost? | Profit margin by discount band, loss-making items by department, ABC analysis (revenue and products by class), revenue by category, profit margin by market |
| **Customers** | Who buys, and how much? | Customers by segment, spending, profit and order-frequency segments, customer table (orders, revenue, profit, average order value) |
| **Shipping & Risk** | How reliable is delivery, and how large is the risk? | Late delivery % by shipping mode and region, actual vs. scheduled shipping days, revenue by order status, canceled and fraud revenue by category |
 
---
 
## Key Findings
 
The figures below come from the analysis scripts and count every order item, whatever its status. The dashboard counts completed orders only, which gives $31.6M revenue, $3.8M profit, a 12.0% margin, 62,897 orders and 20,261 customers.
 
- **Scale:** 65,752 orders and 180,519 order items from 20,652 customers. Gross sales are **$36.8M**, discounts take back $3.7M (10.1%), which leaves **$33.1M revenue** and **$3.97M profit**, a **12.0% profit margin**. The average order is worth about $503.
- **Revenue is flat to slightly declining:** $11.09M in 2015, $11.06M in 2016 and $10.61M in 2017 (-4.0%). The data ends in January 2018, so 2018 is a partial year.
- **Revenue is concentrated in a few departments and products:** Fan Shop brings in 46.5% of revenue and the top four departments together 91.6%. A single product, the *Field & Stream Sportsman 16 Gun Fire Safe*, generates $6.2M (18.8% of revenue). In the ABC analysis, **8 of 118 products** make up about 85% of revenue.
- **Discounts do not drive margin:** the profit margin stays between 11.7% and 13.1% in every discount band, from no discount to 21% and above, and the share of loss-making items stays around 18% to 19%. Larger discounts do not visibly hurt profitability.
- **Losses take back a large part of the profit:** 18.7% of order items are sold at a loss, adding up to **$3.9M** of losses. Profitable items earned about $7.9M, so losses wipe out roughly half of it. About one in five customers (4,069, or 19.7%) has a negative total profit.
- **Premium shipping is the least reliable:** 95.3% of First Class items and 76.6% of Second Class items carry a late delivery risk, against 38.1% for Standard Class. First Class takes 2 days against 1 scheduled, Second Class 4 against 2, while Standard Class delivers on its 4-day schedule. Overall, **54.8%** of order items have the delivery status *Late delivery*.
- **Shipping mode matters far more than region:** late delivery risk by region ranges only from 48.8% (Canada) to 58.0% (Central Africa), while it ranges from 38.1% to 95.3% across shipping modes.
- **Fraud is tied to one payment type:** all 4,062 suspected-fraud items are *transfer* payments, which is **8.1%** of all transfer items. Debit, payment and cash orders have none.
- **Cancellations and fraud cost 4.3% of revenue:** 7,754 order items (3,692 canceled and 4,062 suspected fraud) represent $1.41M. Only 33.0% of order items have the status *COMPLETE*.
- **Markets and customers:** Europe (29.6% of revenue) and LATAM (27.9%) lead, followed by Pacific Asia (22.5%), USCA (13.8%) and Africa (6.2%). Margins are close across markets, from 11.5% to 12.4%. Consumers bring 51.9% of revenue, Corporate 30.4% and Home Office 17.7%. The typical customer places 3 orders and spends about $1,500, while the top 10% spend more than $4,100.
 
---
 
## Methodology Notes
 
- **Dashboard measures count completed orders only** (`is_completed = 1`). Orders with the status `CANCELED` or `SUSPECTED_FRAUD` are excluded from revenue, profit and all other KPIs, and their share is shown on the Shipping & Risk page. The SQL analysis scripts count **all** order statuses.
- **The data ends in January 2018.** Years 2015 to 2017 are complete, 2018 holds a single month, so yearly totals compare 2015 to 2017 only.
- **Profit comes from the source** (benefit per order). The data has no cost column, so profit cannot be recalculated.
- **Profit margin = profit / revenue after discount**, the same basis as the profit ratio in the source data. Revenue is the amount after discount; gross sales are the amounts before discount.
- **Country names are translated from Spanish to English** for both customer and order country. City and state names keep their original language.
- **`dim_date` only holds days that appear in the data** (order and shipping dates), so it is not a continuous calendar. Year-over-year measures shift each date back by 12 months instead of using built-in time intelligence.
- **The shipping date relationship is inactive.** Reports use the order date by default; shipping-date analysis activates the relationship with `USERELATIONSHIP`.
- **Order counts are not additive across dimensions.** An order can contain items from several departments or categories, so per-department order counts add up to more than the total.
- **Segment thresholds come from the data distribution** (percentiles of customer sales, order counts and profit), not from fixed business rules.
- **Late delivery** is measured with the `late_delivery_risk` flag in the dashboard and SQL scripts. The Key Findings use the delivery status text.
 
---
 
## How to Run
 
Requirements: SQL Server, SQL Server Management Studio and Power BI Desktop.
 
1. Build the warehouse by following the [supply-chain-datawarehouse](https://github.com/yucakd/supply-chain-datawarehouse) repository.
2. Run `00_init_database_tables.sql` to create `SupplyChainAnalytics` and copy the Gold views as tables.
3. Run scripts `01` to `11` and `15` in any order, and `12` to `14` to create the report views.
4. Open the Power BI file. The data source is the `SupplyChainAnalytics` database on a local SQL Server instance, so refreshing the report requires the database from step 2.
 
---
 
## Tech Stack
 
SQL Server · T-SQL · Power BI (DAX)
 
---
 
## Connect with Me
 
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue?logo=linkedin)](https://www.linkedin.com/in/do%C4%9Fukan-yucak-618313434/)
 
