-- ====================================================================
-- SCRIPT 07: ADVANCED SQL WINDOW FUNCTIONS & TIME-SERIES ANALYSIS
-- Purpose: Advanced analytical queries demonstrating mastery of Window Functions
-- ====================================================================

-- --------------------------------------------------------------------
-- Query 7.1: Month-over-Month (MoM) Growth Analysis via LAG()
-- --------------------------------------------------------------------
WITH monthly_revenue AS (
    SELECT 
        d.year,
        d.month,
        d.month_year,
        ROUND(SUM(f.sales), 2) AS monthly_sales,
        ROUND(SUM(f.profit), 2) AS monthly_profit
    FROM fact_sales f
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY d.year, d.month, d.month_year
)
SELECT 
    year,
    month,
    month_year,
    monthly_sales,
    LAG(monthly_sales, 1) OVER (ORDER BY year, month) AS prior_month_sales,
    ROUND(
        (monthly_sales - LAG(monthly_sales, 1) OVER (ORDER BY year, month)) 
        / LAG(monthly_sales, 1) OVER (ORDER BY year, month) * 100, 
        2
    ) AS mom_sales_growth_pct,
    monthly_profit,
    LAG(monthly_profit, 1) OVER (ORDER BY year, month) AS prior_month_profit
FROM monthly_revenue
ORDER BY year, month;

-- --------------------------------------------------------------------
-- Query 7.2: Running Cumulative Revenue & Profit by Year
-- --------------------------------------------------------------------
WITH daily_totals AS (
    SELECT 
        order_date,
        SUM(sales)  AS daily_sales,
        SUM(profit) AS daily_profit
    FROM fact_sales
    GROUP BY order_date
)
SELECT 
    order_date,
    ROUND(daily_sales, 2) AS daily_sales,
    ROUND(SUM(daily_sales) OVER (ORDER BY order_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS cumulative_sales,
    ROUND(daily_profit, 2) AS daily_profit,
    ROUND(SUM(daily_profit) OVER (ORDER BY order_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS cumulative_profit
FROM daily_totals
ORDER BY order_date;

-- --------------------------------------------------------------------
-- Query 7.3: Top 3 Revenue-Generating Products Per Category (DENSE_RANK)
-- --------------------------------------------------------------------
WITH product_category_sales AS (
    SELECT 
        p.category,
        p.product_id,
        p.product_name,
        ROUND(SUM(f.sales), 2) AS total_sales,
        ROUND(SUM(f.profit), 2) AS total_profit,
        DENSE_RANK() OVER (PARTITION BY p.category ORDER BY SUM(f.sales) DESC) AS rank_in_category
    FROM fact_sales f
    JOIN dim_products p ON f.product_id = p.product_id
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT 
    category,
    rank_in_category,
    product_id,
    product_name,
    total_sales,
    total_profit
FROM product_category_sales
WHERE rank_in_category <= 3
ORDER BY category, rank_in_category;

-- --------------------------------------------------------------------
-- Query 7.4: 3-Month Moving Average of Monthly Sales
-- --------------------------------------------------------------------
WITH monthly_sales_series AS (
    SELECT 
        d.year,
        d.month,
        d.month_year,
        ROUND(SUM(f.sales), 2) AS monthly_sales
    FROM fact_sales f
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY d.year, d.month, d.month_year
)
SELECT 
    year,
    month,
    month_year,
    monthly_sales,
    ROUND(
        AVG(monthly_sales) OVER (
            ORDER BY year, month 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 
        2
    ) AS rolling_3mo_avg_sales
FROM monthly_sales_series
ORDER BY year, month;
