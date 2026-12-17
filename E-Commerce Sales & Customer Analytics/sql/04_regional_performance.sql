-- ====================================================================
-- SCRIPT 04: REGIONAL & TERRITORY PERFORMANCE ANALYSIS
-- Purpose: Evaluate geographical strengths, state-level deficits, and logistics
-- ====================================================================

-- --------------------------------------------------------------------
-- Query 4.1: Macro Regional Comparison
-- --------------------------------------------------------------------
SELECT 
    l.region,
    COUNT(DISTINCT f.order_id)                   AS total_orders,
    COUNT(DISTINCT f.customer_id)                AS active_customers,
    ROUND(SUM(f.sales), 2)                       AS total_sales,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(f.discount) * 100, 1)              AS avg_discount_pct,
    ROUND(AVG(f.shipping_days), 1)               AS avg_shipping_days
FROM fact_sales f
JOIN dim_locations l ON f.location_id = l.location_id
GROUP BY l.region
ORDER BY total_profit DESC;

-- --------------------------------------------------------------------
-- Query 4.2: Top 10 Most Profitable States
-- --------------------------------------------------------------------
SELECT 
    l.state,
    l.region,
    COUNT(DISTINCT f.order_id)                   AS total_orders,
    ROUND(SUM(f.sales), 2)                       AS total_sales,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(f.discount) * 100, 1)              AS avg_discount_pct
FROM fact_sales f
JOIN dim_locations l ON f.location_id = l.location_id
GROUP BY l.state, l.region
ORDER BY total_profit DESC
LIMIT 10;

-- --------------------------------------------------------------------
-- Query 4.3: Bottom 10 Unprofitable States (Severe Profit Bleeders)
-- --------------------------------------------------------------------
SELECT 
    l.state,
    l.region,
    COUNT(DISTINCT f.order_id)                   AS total_orders,
    ROUND(SUM(f.sales), 2)                       AS total_sales,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(f.discount) * 100, 1)              AS avg_discount_pct
FROM fact_sales f
JOIN dim_locations l ON f.location_id = l.location_id
GROUP BY l.state, l.region
HAVING SUM(f.profit) < 0
ORDER BY total_profit ASC
LIMIT 10;

-- --------------------------------------------------------------------
-- Query 4.4: Shipping Mode Performance & Order Fulfillment Speed
-- --------------------------------------------------------------------
SELECT 
    f.ship_mode,
    COUNT(DISTINCT f.order_id)                   AS total_orders,
    ROUND(SUM(f.sales), 2)                       AS total_sales,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND(AVG(f.shipping_days), 1)               AS avg_transit_days,
    MIN(f.shipping_days)                         AS min_days,
    MAX(f.shipping_days)                         AS max_days
FROM fact_sales f
GROUP BY f.ship_mode
ORDER BY total_orders DESC;
