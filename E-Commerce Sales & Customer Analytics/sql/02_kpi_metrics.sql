-- ====================================================================
-- SCRIPT 02: EXECUTIVE KPI METRICS & YEAR-OVER-YEAR (YoY) ANALYSIS
-- Purpose: Calculate high-level business health indicators and annual growth
-- ====================================================================

-- --------------------------------------------------------------------
-- Query 2.1: Global Executive Scorecard
-- --------------------------------------------------------------------
SELECT 
    COUNT(DISTINCT order_id)                        AS total_orders,
    COUNT(DISTINCT customer_id)                     AS unique_customers,
    SUM(quantity)                                   AS total_units_sold,
    ROUND(SUM(sales), 2)                            AS total_revenue,
    ROUND(SUM(profit), 2)                           AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2)      AS profit_margin_pct,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS average_order_value,
    ROUND(SUM(profit) / COUNT(DISTINCT order_id), 2) AS average_profit_per_order,
    ROUND(AVG(shipping_days), 1)                    AS avg_delivery_time_days
FROM fact_sales;

-- --------------------------------------------------------------------
-- Query 2.2: Annual Sales & Profit Performance with YoY Growth Rates
-- --------------------------------------------------------------------
WITH yearly_summary AS (
    SELECT 
        d.year,
        COUNT(DISTINCT f.order_id)                   AS total_orders,
        ROUND(SUM(f.sales), 2)                       AS total_sales,
        ROUND(SUM(f.profit), 2)                      AS total_profit,
        ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct
    FROM fact_sales f
    JOIN dim_date d ON f.order_date_key = d.date_key
    GROUP BY d.year
)
SELECT 
    year,
    total_orders,
    total_sales,
    ROUND(
        (total_sales - LAG(total_sales) OVER (ORDER BY year)) 
        / LAG(total_sales) OVER (ORDER BY year) * 100, 
        2
    ) AS yoy_sales_growth_pct,
    total_profit,
    ROUND(
        (total_profit - LAG(total_profit) OVER (ORDER BY year)) 
        / LAG(total_profit) OVER (ORDER BY year) * 100, 
        2
    ) AS yoy_profit_growth_pct,
    profit_margin_pct
FROM yearly_summary
ORDER BY year;

-- --------------------------------------------------------------------
-- Query 2.3: Monthly Seasonality Patterns Across All Years
-- --------------------------------------------------------------------
SELECT 
    d.month,
    d.month_name,
    COUNT(DISTINCT f.order_id)                   AS total_orders,
    ROUND(SUM(f.sales), 2)                       AS total_sales,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct
FROM fact_sales f
JOIN dim_date d ON f.order_date_key = d.date_key
GROUP BY d.month, d.month_name
ORDER BY d.month;
