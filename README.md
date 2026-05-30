# Superstore SQL Business Analysis
### Answering Real Business Questions with Advanced PostgreSQL

---

## Business Problem

Raw sales data sitting in a database answers nothing on its own.
This project demonstrates how structured SQL analysis can transform **9,994 order records** into clear, decision-ready business intelligence — without a single line of Python.

**Core question:** What does the data tell us about sales performance, profitability, customer behavior, and growth trends?

---

## Dataset

| Detail | Value |
|--------|-------|
| Source | [Superstore Dataset — Kaggle](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final) |
| Records | 9,994 orders |
| Time Period | 2014 – 2017 |
| Database | PostgreSQL |
| Tool | DBeaver |

---

## SQL Skills Demonstrated

| Level | Techniques Used |
|-------|----------------|
| Basic | SELECT, WHERE, GROUP BY, ORDER BY, HAVING, Aggregations |
| Intermediate | CASE WHEN, DATE_TRUNC, DISTINCT, Subqueries |
| Advanced | CTEs (WITH clause), Window Functions (RANK, LAG, PARTITION BY) |

---

## Queries Overview

### Group 1 — Business Overview

**Query 1: Overall Business Summary**

How is the business performing at a high level?

```sql
SELECT
    ROUND(SUM(sales)::NUMERIC, 2)           AS total_sales,
    ROUND(SUM(profit)::NUMERIC, 2)          AS total_profit,
    ROUND(AVG(discount)::NUMERIC * 100, 1)  AS avg_discount_pct,
    COUNT(DISTINCT order_id)                AS total_orders,
    COUNT(DISTINCT customer_id)             AS total_customers
FROM superstore;
```

**Query 2: Sales & Profit by Region**

Which region drives the most revenue — and which is most profitable?

```sql
SELECT
    region,
    ROUND(SUM(sales)::NUMERIC, 2)   AS total_sales,
    ROUND(SUM(profit)::NUMERIC, 2)  AS total_profit,
    ROUND((SUM(profit) / SUM(sales) * 100)::NUMERIC, 1) AS profit_margin_pct,
    COUNT(DISTINCT order_id)        AS total_orders
FROM superstore
GROUP BY region
ORDER BY total_sales DESC;
```

**Query 3: Top 10 Customers by Revenue**

Who are the most valuable customers?

```sql
SELECT
    customer_name,
    segment,
    ROUND(SUM(sales)::NUMERIC, 2)   AS total_sales,
    ROUND(SUM(profit)::NUMERIC, 2)  AS total_profit,
    COUNT(DISTINCT order_id)        AS total_orders
FROM superstore
GROUP BY customer_name, segment
ORDER BY total_sales DESC
LIMIT 10;
```

---

### Group 2 — Profitability Deep Dive

**Query 4: Loss-Making Products**

Which products are generating losses despite being sold regularly?

```sql
SELECT
    sub_category,
    product_name,
    ROUND(SUM(sales)::NUMERIC, 2)   AS total_sales,
    ROUND(SUM(profit)::NUMERIC, 2)  AS total_profit,
    COUNT(order_id)                 AS times_ordered
FROM superstore
GROUP BY sub_category, product_name
HAVING SUM(profit) < 0
ORDER BY total_profit ASC
LIMIT 10;
```

**Query 5: Monthly Sales Trend**

Which months consistently outperform others?

```sql
SELECT
    DATE_TRUNC('month', order_date)  AS month,
    ROUND(SUM(sales)::NUMERIC, 2)    AS monthly_sales,
    ROUND(SUM(profit)::NUMERIC, 2)   AS monthly_profit,
    COUNT(DISTINCT order_id)         AS orders_count
FROM superstore
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
```

**Query 6: Discount Impact on Profit**

Does discounting help or hurt the business?

```sql
SELECT
    CASE
        WHEN discount = 0         THEN '0% - No Discount'
        WHEN discount <= 0.10     THEN '1-10%'
        WHEN discount <= 0.20     THEN '11-20%'
        WHEN discount <= 0.40     THEN '21-40%'
        ELSE 'Above 40%'
    END AS discount_range,
    COUNT(order_id)                                      AS orders,
    ROUND(SUM(sales)::NUMERIC, 2)                        AS total_sales,
    ROUND(SUM(profit)::NUMERIC, 2)                       AS total_profit,
    ROUND((SUM(profit)/SUM(sales)*100)::NUMERIC, 1)      AS profit_margin_pct
FROM superstore
GROUP BY discount_range
ORDER BY profit_margin_pct DESC;
```

---

### Group 3 — Advanced SQL (CTEs + Window Functions)

**Query 7: Customer Ranking Within Each Segment (Window Function)**

Who are the top customers per segment — ranked independently?

```sql
SELECT
    customer_name,
    segment,
    ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
    RANK() OVER (
        PARTITION BY segment
        ORDER BY SUM(sales) DESC
    ) AS rank_in_segment
FROM superstore
GROUP BY customer_name, segment
ORDER BY segment, rank_in_segment
LIMIT 15;
```

**Query 8: Month-over-Month Sales Growth (CTE + LAG)**

Is the business growing month by month?

```sql
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)      AS month,
        ROUND(SUM(sales)::NUMERIC, 2)        AS total_sales
    FROM superstore
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    month,
    total_sales,
    LAG(total_sales) OVER (ORDER BY month)  AS prev_month_sales,
    ROUND(
        ((total_sales - LAG(total_sales) OVER (ORDER BY month))
        / LAG(total_sales) OVER (ORDER BY month) * 100)::NUMERIC
    , 1) AS mom_growth_pct
FROM monthly_sales
ORDER BY month;
```

**Query 9: Customer Segmentation by Value (CTE + CASE WHEN)**

Which customers are VIP, Regular, or Low Value?

```sql
WITH customer_stats AS (
    SELECT
        customer_id,
        customer_name,
        ROUND(SUM(sales)::NUMERIC, 2)   AS total_sales,
        COUNT(DISTINCT order_id)        AS total_orders
    FROM superstore
    GROUP BY customer_id, customer_name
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
```

---

## Key Business Findings

| Finding | Insight |
|---------|---------|
| West region leads in total sales | But Central region has the highest profit margin |
| Tables sub-category generates losses | Despite strong sales volume — a pricing problem |
| Discounts above 20% consistently produce negative profit | The discount strategy needs a complete review |
| 47% of customers qualify as VIP or Regular | A strong base for loyalty programs |
| Q4 (Oct-Dec) consistently outperforms other quarters | Seasonal demand should drive inventory planning |

---

## Project Structure

```
superstore-sql-analysis/
│
├── superstore-sql-analysis.sql    <- All 9 queries with comments
└── README.md
```

---

## How to Run

```bash
# 1. Set up PostgreSQL and create the database
CREATE DATABASE superstore_db;

# 2. Create the table and import the CSV
# (See query file for CREATE TABLE statement)

# 3. Open superstore-sql-analysis.sql in DBeaver or any SQL client
# 4. Run queries individually or all at once
```

---

*Analysis by **Rania Mofeed** | [LinkedIn](https://www.linkedin.com/in/raniamofeed) | [GitHub](https://github.com/RaniaMofeed)*
