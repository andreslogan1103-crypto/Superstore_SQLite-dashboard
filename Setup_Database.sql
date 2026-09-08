-- Superstore sales analysis

-- 1. Overview
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT product_id) AS total_products,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS avg_profit_per_row
FROM superstore_raw;

-- 2. Revenue by customer segment
SELECT
    segment,
    COUNT(DISTINCT order_id) AS order_count,
    COUNT(DISTINCT customer_id) AS customer_count,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM superstore_raw
GROUP BY segment
ORDER BY total_revenue DESC;

-- 3. Top 10 customers by revenue
SELECT
    customer_id,
    customer_name,
    segment,
    country,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(SUM(sales), 2) AS total_spent,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(sales), 2) AS avg_row_sales
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM superstore_raw
GROUP BY customer_id, customer_name, segment, country
ORDER BY total_spent DESC
LIMIT 10;

-- 4. Customer lifetime value
SELECT
    customer_id,
    customer_name,
    segment,
    COUNT(DISTINCT order_id) AS purchase_frequency,
    ROUND(SUM(sales), 2) AS lifetime_value,
    ROUND(SUM(profit), 2) AS lifetime_profit,
    MAX(order_date) AS last_purchase_date,
    ROUND(AVG(sales), 2) AS avg_row_sales
FROM superstore_raw
GROUP BY customer_id, customer_name, segment
HAVING COUNT(DISTINCT order_id) >= 3
ORDER BY lifetime_value DESC;

-- 5. Product performance by category
SELECT
    category,
    sub_category,
    COUNT(DISTINCT product_id) AS product_count,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(discount), 4) AS avg_discount
FROM superstore_raw
GROUP BY category, sub_category
ORDER BY total_profit DESC;

-- 6. Best product categories by profit margin
SELECT
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct,
    COUNT(DISTINCT order_id) AS order_count
FROM superstore_raw
GROUP BY category, sub_category
HAVING COUNT(DISTINCT order_id) > 10
ORDER BY profit_margin_pct DESC
LIMIT 10;

-- 7. Revenue trend by year
WITH yearly_sales AS (
    SELECT
        strftime('%Y', order_date) AS year,
        COUNT(DISTINCT order_id) AS orders,
        ROUND(SUM(sales), 2) AS revenue,
        ROUND(SUM(profit), 2) AS profit
    FROM superstore_raw
    GROUP BY strftime('%Y', order_date)
), yearly_with_previous AS (
    SELECT
        year,
        orders,
        revenue,
        profit,
        LAG(revenue) OVER (ORDER BY year) AS previous_year_revenue
    FROM yearly_sales
)
SELECT
    year,
    orders,
    revenue,
    profit,
    ROUND(profit / NULLIF(revenue, 0) * 100, 2) AS profit_margin_pct,
    previous_year_revenue,
    ROUND((revenue - previous_year_revenue) / NULLIF(previous_year_revenue, 0) * 100, 2) AS yoy_growth_pct
FROM yearly_with_previous
ORDER BY year DESC;

-- 8. Regional performance
SELECT
    region,
    country,
    COUNT(DISTINCT customer_id) AS customer_count,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(AVG(sales), 2) AS avg_row_sales,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM superstore_raw
GROUP BY region, country
ORDER BY total_sales DESC;

-- 9. Rank customers by revenue
WITH customer_revenue AS (
    SELECT
        customer_id,
        customer_name,
        segment,
        ROUND(SUM(sales), 2) AS total_revenue,
        ROUND(SUM(profit), 2) AS total_profit
    FROM superstore_raw
    GROUP BY customer_id, customer_name, segment
), ranked_customers AS (
    SELECT
        RANK() OVER (ORDER BY total_revenue DESC) AS customer_rank,
        ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS customer_row_num,
        PERCENT_RANK() OVER (ORDER BY total_revenue) * 100 AS percentile,
        customer_id,
        customer_name,
        segment,
        total_revenue,
        total_profit
    FROM customer_revenue
)
SELECT
    customer_rank,
    customer_row_num,
    customer_id,
    customer_name,
    segment,
    total_revenue,
    total_profit,
    ROUND(percentile, 4) AS percentile
FROM ranked_customers
WHERE customer_rank <= 20
ORDER BY customer_rank;

-- 10. Running sales total by region
WITH regional_daily_sales AS (
    SELECT
        region,
        order_date,
        ROUND(SUM(sales), 2) AS daily_sales
    FROM superstore_raw
    GROUP BY region, order_date
)
SELECT
    region,
    order_date,
    daily_sales,
    SUM(daily_sales) OVER (PARTITION BY region ORDER BY order_date) AS running_total,
    AVG(daily_sales) OVER (
        PARTITION BY region
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS moving_avg_7day
FROM regional_daily_sales
ORDER BY region, order_date DESC
LIMIT 50;

-- 11. Discount and profitability
WITH discount_analysis AS (
    SELECT
        CASE
            WHEN discount = 0 THEN 'No Discount'
            WHEN discount <= 0.1 THEN 'Low Discount (1-10%)'
            WHEN discount <= 0.2 THEN 'Medium Discount (11-20%)'
            ELSE 'High Discount (>20%)'
        END AS discount_bracket,
        COUNT(DISTINCT order_id) AS order_count,
        ROUND(AVG(sales), 2) AS avg_row_sales,
        ROUND(AVG(profit), 2) AS avg_profit,
        ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
    FROM superstore_raw
    GROUP BY discount_bracket
)
SELECT *
FROM discount_analysis
ORDER BY CASE discount_bracket
    WHEN 'No Discount' THEN 1
    WHEN 'Low Discount (1-10%)' THEN 2
    WHEN 'Medium Discount (11-20%)' THEN 3
    ELSE 4
END;

-- 12. Profitable and unprofitable products
SELECT
    product_id,
    product_name,
    category,
    COUNT(DISTINCT order_id) AS times_sold,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct,
    CASE
        WHEN SUM(profit) < 0 THEN 'LOSS'
        WHEN SUM(profit) / NULLIF(SUM(sales), 0) * 100 < 10 THEN 'LOW MARGIN'
        ELSE 'PROFITABLE'
    END AS status
FROM superstore_raw
GROUP BY product_id, product_name, category
HAVING COUNT(DISTINCT order_id) > 5
ORDER BY total_profit ASC;

-- 13. Shipping mode performance
SELECT
    ship_mode,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(AVG(julianday(ship_date) - julianday(order_date)), 1) AS avg_delivery_days,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(AVG(sales), 2) AS avg_row_sales,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
FROM superstore_raw
GROUP BY ship_mode
ORDER BY order_count DESC;

-- 14. Monthly KPI summary
WITH monthly_metrics AS (
    SELECT
        strftime('%Y-%m', order_date) AS month,
        COUNT(DISTINCT order_id) AS orders,
        COUNT(DISTINCT customer_id) AS customers,
        ROUND(SUM(sales), 2) AS revenue,
        ROUND(SUM(profit), 2) AS profit,
        ROUND(AVG(sales), 2) AS avg_row_sales,
        ROUND(AVG(quantity), 1) AS avg_quantity
    FROM superstore_raw
    GROUP BY strftime('%Y-%m', order_date)
), monthly_with_previous AS (
    SELECT
        *,
        LAG(revenue) OVER (ORDER BY month) AS previous_month_revenue
    FROM monthly_metrics
)
SELECT
    month,
    orders,
    customers,
    revenue,
    profit,
    ROUND(profit / NULLIF(revenue, 0) * 100, 2) AS profit_margin_pct,
    avg_row_sales,
    avg_quantity,
    previous_month_revenue,
    ROUND((revenue - previous_month_revenue) / NULLIF(previous_month_revenue, 0) * 100, 2) AS mom_growth_pct
FROM monthly_with_previous
ORDER BY month DESC;

-- 15. Segment profitability by category
WITH segment_analysis AS (
    SELECT
        segment,
        category,
        COUNT(DISTINCT order_id) AS order_count,
        COUNT(DISTINCT customer_id) AS customer_count,
        ROUND(SUM(sales), 2) AS total_sales,
        ROUND(SUM(profit), 2) AS total_profit,
        ROUND(AVG(profit), 2) AS avg_profit_per_row,
        ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_pct
    FROM superstore_raw
    GROUP BY segment, category
)
SELECT
    segment,
    category,
    order_count,
    customer_count,
    total_sales,
    total_profit,
    avg_profit_per_row,
    profit_margin_pct,
    RANK() OVER (PARTITION BY segment ORDER BY profit_margin_pct DESC) AS rank_by_margin
FROM segment_analysis
ORDER BY segment, rank_by_margin;