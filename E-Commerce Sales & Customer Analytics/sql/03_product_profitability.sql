-- ====================================================================
-- SCRIPT 03: PRODUCT & CATEGORY PROFITABILITY ANALYSIS
-- Purpose: Uncover high-margin drivers and identify products leaking profit
-- ====================================================================

-- --------------------------------------------------------------------
-- Query 3.1: Performance by Product Category
-- --------------------------------------------------------------------
SELECT 
    p.category,
    COUNT(DISTINCT f.order_id)                   AS total_orders,
    SUM(f.quantity)                              AS total_units_sold,
    ROUND(SUM(f.sales), 2)                       AS total_sales,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(f.discount) * 100, 1)              AS avg_discount_pct
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category
ORDER BY total_sales DESC;

-- --------------------------------------------------------------------
-- Query 3.2: Sub-Category Profitability Ranking & Margin Comparison
-- --------------------------------------------------------------------
SELECT 
    p.category,
    p.sub_category,
    ROUND(SUM(f.sales), 2)                       AS total_sales,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(f.discount) * 100, 1)              AS avg_discount_pct,
    CASE 
        WHEN SUM(f.profit) < 0 THEN 'Loss Maker'
        WHEN (SUM(f.profit) / SUM(f.sales)) < 0.10 THEN 'Low Margin (<10%)'
        WHEN (SUM(f.profit) / SUM(f.sales)) BETWEEN 0.10 AND 0.25 THEN 'Healthy Margin (10-25%)'
        ELSE 'High Margin (>25%)'
    END AS profitability_tier
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category
ORDER BY total_profit ASC;

-- --------------------------------------------------------------------
-- Query 3.3: Top 10 Most Profitable Individual Products
-- --------------------------------------------------------------------
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    SUM(f.quantity)                              AS units_sold,
    ROUND(SUM(f.sales), 2)                       AS total_revenue,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category, p.sub_category
ORDER BY total_profit DESC
LIMIT 10;

-- --------------------------------------------------------------------
-- Query 3.4: Top 10 Biggest Loss-Making Products (Margin Drain)
-- --------------------------------------------------------------------
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    SUM(f.quantity)                              AS units_sold,
    ROUND(SUM(f.sales), 2)                       AS total_revenue,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND(AVG(f.discount) * 100, 1)              AS avg_discount_pct
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category, p.sub_category
ORDER BY total_profit ASC
LIMIT 10;

-- --------------------------------------------------------------------
-- Query 3.5: Pareto Principle (80/20 Rule) Analysis on Product Revenue
-- --------------------------------------------------------------------
WITH product_revenue AS (
    SELECT 
        p.product_name,
        SUM(f.sales) AS product_sales
    FROM fact_sales f
    JOIN dim_products p ON f.product_id = p.product_id
    GROUP BY p.product_name
),
cumulative_revenue AS (
    SELECT 
        product_name,
        product_sales,
        SUM(product_sales) OVER (ORDER BY product_sales DESC) AS running_total_sales,
        SUM(product_sales) OVER () AS grand_total_sales
    FROM product_revenue
)
SELECT 
    product_name,
    ROUND(product_sales, 2) AS sales,
    ROUND(running_total_sales, 2) AS running_sales,
    ROUND((running_total_sales / grand_total_sales) * 100, 2) AS cumulative_sales_pct
FROM cumulative_revenue
LIMIT 20;
