-- Superstore Sales Dashboard Queries (SQLite)
-- Run one block at a time. These queries feed the KPI cards and charts.

-- 1. KPI cards
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM superstore_raw;

-- 2. Monthly sales and profit trend
SELECT
    strftime('%Y-%m', order_date) AS month,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    COUNT(DISTINCT order_id) AS orders
FROM superstore_raw
GROUP BY month
ORDER BY month;

-- 3. Revenue and profit by category
SELECT
    category,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM superstore_raw
GROUP BY category
ORDER BY revenue DESC;

-- 4. Sales and profit by region
SELECT
    region,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM superstore_raw
GROUP BY region
ORDER BY revenue DESC;

-- 5. Customer segment performance
SELECT
    segment,
    COUNT(DISTINCT customer_id) AS customers,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit
FROM superstore_raw
GROUP BY segment
ORDER BY revenue DESC;

-- 6. Discount impact on profitability
SELECT
    CASE
        WHEN discount = 0 THEN 'No discount'
        WHEN discount <= 0.10 THEN 'Low (1-10%)'
        WHEN discount <= 0.20 THEN 'Medium (11-20%)'
        ELSE 'High (>20%)'
    END AS discount_band,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM superstore_raw
GROUP BY discount_band
ORDER BY CASE discount_band
    WHEN 'No discount' THEN 1
    WHEN 'Low (1-10%)' THEN 2
    WHEN 'Medium (11-20%)' THEN 3
    ELSE 4
END;

-- 7. Top 10 sub-categories by revenue
SELECT
    sub_category,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit
FROM superstore_raw
GROUP BY sub_category
ORDER BY revenue DESC
LIMIT 10;
