
# 1-Total Sales and Profit
SELECT  
 ROUND(SUM(sales)::NUMERIC, 2)   AS total_sales,
 ROUND(SUM(profit)::NUMERIC, 2)  AS total_profit,
 ROUND(AVG(discount)::NUMERIC * 100, 1)  AS avg_discount_pct,
 COUNT(DISTINCT "Order ID")        AS total_orders,
 COUNT(DISTINCT "Customer ID")     AS total_customers 
FROM superstore;


SELECT "Order ID", COUNT(*)
FROM superstore
GROUP BY "Order ID"
HAVING COUNT(*) > 1;


SELECT 
    "Order ID",
    COUNT(*) AS items_in_order,
    COUNT(DISTINCT "Product ID") AS unique_products
FROM superstore
WHERE "Order ID" = 'CA-2017-100111'
GROUP BY "Order ID";

# 2-Sales and Profit by Region
select
  region,
 ROUND(SUM(sales)::NUMERIC, 2)   AS total_sales,
 ROUND(SUM(profit)::NUMERIC, 2)  AS total_profit,
 ROUND(AVG(discount)::NUMERIC * 100, 1)  AS avg_discount_pct,
 ROUND((SUM(profit) / SUM(sales) * 100)::NUMERIC, 1) AS profit_margin_pct, 	
 COUNT(DISTINCT "Order ID")        AS total_orders
  
FROM superstore
group by region
 order by total_sales desc;

# 3-Top 10 Customers by Sales
select 
  "Customer Name",segment,
 ROUND(SUM(sales)::NUMERIC, 2)   AS total_sales
  
FROM superstore
group by "Customer Name" ,segment

# 4-Loss-Making Products
SELECT
    "Sub-Category",
    "Product Name",
    ROUND(SUM(sales)::NUMERIC, 2)   AS total_sales,
    ROUND(SUM(profit)::NUMERIC, 2)  AS total_profit,
    COUNT("Order ID")                  AS times_ordered
FROM superstore
GROUP BY "Sub-Category", "Product Name"
HAVING SUM(profit) < 0
ORDER BY total_profit ASC
LIMIT 10;


# 5- Monthly Sales Trend
SELECT
    DATE_TRUNC('month', "Order Date"::DATE) AS month,
    ROUND(SUM(sales)::NUMERIC, 2) AS monthly_sales,
    ROUND(SUM(profit)::NUMERIC, 2) AS monthly_profit,
    COUNT(DISTINCT "Order ID") AS orders_count
FROM superstore
GROUP BY DATE_TRUNC('month', "Order Date"::DATE)
ORDER BY month
 
SELECT
    TO_CHAR("Order Date"::DATE, 'YYYY-MM') AS month,
    ROUND(SUM(sales)::NUMERIC, 2) AS monthly_sales,
    ROUND(SUM(profit)::NUMERIC, 2) AS monthly_profit,
    COUNT(DISTINCT "Order ID") AS orders_count
FROM superstore
GROUP BY TO_CHAR("Order Date"::DATE, 'YYYY-MM')
ORDER BY month;
 
# 6-Discount Impact on Profit
select
   CASE
   		WHEN discount = 0        THEN '0% - No Discount'
        WHEN discount <= 0.10   THEN '1-10%'
        WHEN discount <= 0.20   THEN '11-20%'
        WHEN discount <= 0.40   THEN '21-40%'
        ELSE 'Above 40%'
   END AS discount_range,
   COUNT("Order ID"),
    ROUND(SUM(sales)::NUMERIC, 2)             AS total_sales,
    ROUND(SUM(profit)::NUMERIC, 2)            AS total_profit,
    ROUND((SUM(profit)/SUM(sales)*100)::NUMERIC, 1) AS profit_margin_pct
FROM superstore
GROUP BY discount_range
ORDER BY profit_margin_pct DESC;
   
#7-Ranking Customers
select 
 "Customer Name",
 segment,
 ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
    RANK() OVER (
        PARTITION BY segment
        ORDER BY SUM(sales) DESC
    ) AS rank_in_segment
FROM superstore
GROUP BY "Customer Name", segment
ORDER BY segment, rank_in_segment
LIMIT 15;


#8-Month over Month Growth بـ CTE + lag

WITH Monthly_sales AS (
    SELECT
        TO_CHAR("Order Date"::DATE, 'YYYY-MM') AS month,
        ROUND(SUM(sales)::NUMERIC, 2) AS monthly_sales
    FROM superstore
    GROUP BY TO_CHAR("Order Date"::DATE, 'YYYY-MM')
),

growth AS ( SELECT month,monthly_sales,
LAG(monthly_sales) OVER(order by month) as prev_month_sales
FROM Monthly_sales
ORDER BY month
)

SELECT
    month,
    monthly_sales,
    prev_month_sales,
    ROUND(
        (monthly_sales - prev_month_sales) / NULLIF(prev_month_sales, 0) * 100,
        2
    ) AS mom_growth_percent
FROM growth
ORDER BY month;


#9- تقسي العملا 
WITH customer_stats AS (
    SELECT
        "Customer ID",
        "Customer Name" as customer_name ,
        ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
        COUNT(DISTINCT "Order ID")    AS total_orders
    FROM superstore
    GROUP BY  "Customer ID","Customer Name"
)

SELECT
    customer_name,
    total_sales,
    total_orders,
    CASE
        WHEN total_sales >= 5000  THEN 'VIP'
        WHEN total_sales >= 1000  THEN 'Regular'
        ELSE 'Low Value'
    END AS customer_segment
FROM customer_stats
ORDER BY total_sales DESC; 