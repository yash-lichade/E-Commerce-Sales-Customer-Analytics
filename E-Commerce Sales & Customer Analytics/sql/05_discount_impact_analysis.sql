-- ====================================================================
-- SCRIPT 05: DISCOUNT IMPACT & MARGIN EROSION ANALYSIS
-- Purpose: Investigate pricing elasticity and quantify the "Discount Trap"
-- ====================================================================

-- --------------------------------------------------------------------
-- Query 5.1: Overall Performance Segmented by Discount Bands
-- --------------------------------------------------------------------
SELECT 
    CASE 
        WHEN discount = 0.00 THEN '0% (Full Price)'
        WHEN discount <= 0.20 THEN '1% - 20% (Low Discount)'
        WHEN discount <= 0.40 THEN '21% - 40% (Moderate Discount)'
        WHEN discount <= 0.60 THEN '41% - 60% (Deep Discount)'
        ELSE '> 60% (Liquidation / Clearance)'
    END AS discount_tier,
    COUNT(row_id)                                AS total_line_items,
    ROUND(SUM(sales), 2)                         AS total_revenue,
    ROUND(SUM(profit), 2)                        AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2)   AS profit_margin_pct,
    ROUND(AVG(quantity), 1)                      AS avg_units_per_order
FROM fact_sales
GROUP BY discount_tier
ORDER BY MIN(discount) ASC;

-- --------------------------------------------------------------------
-- Query 5.2: Discount Impact by Product Category (Where does bleeding occur?)
-- --------------------------------------------------------------------
SELECT 
    p.category,
    CASE 
        WHEN f.discount <= 0.20 THEN 'Discount <= 20%'
        ELSE 'Discount > 20%'
    END AS discount_threshold,
    COUNT(f.row_id)                              AS items_sold,
    ROUND(SUM(f.sales), 2)                       AS total_sales,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category, discount_threshold
ORDER BY p.category, discount_threshold;

-- --------------------------------------------------------------------
-- Query 5.3: Sub-Categories Destroyed by High Discounts
-- --------------------------------------------------------------------
SELECT 
    p.sub_category,
    ROUND(SUM(CASE WHEN f.discount <= 0.20 THEN f.profit ELSE 0 END), 2) AS profit_at_low_discount,
    ROUND(SUM(CASE WHEN f.discount > 0.20 THEN f.profit ELSE 0 END), 2)  AS profit_at_high_discount,
    ROUND(SUM(f.profit), 2)                                              AS net_profit,
    ROUND(SUM(CASE WHEN f.discount > 0.20 AND f.profit < 0 THEN ABS(f.profit) ELSE 0 END), 2) AS total_lost_capital
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.sub_category
HAVING SUM(CASE WHEN f.discount > 0.20 THEN f.profit ELSE 0 END) < 0
ORDER BY total_lost_capital DESC;

-- --------------------------------------------------------------------
-- Query 5.4: Regional Discounting Culture (Why is Central lagging?)
-- --------------------------------------------------------------------
SELECT 
    l.region,
    COUNT(f.row_id)                              AS total_transactions,
    ROUND(AVG(f.discount) * 100, 2)              AS avg_discount_pct,
    SUM(CASE WHEN f.discount > 0.20 THEN 1 ELSE 0 END) AS high_discount_orders,
    ROUND(CAST(SUM(CASE WHEN f.discount > 0.20 THEN 1 ELSE 0 END) AS FLOAT) / COUNT(f.row_id) * 100, 2) AS pct_orders_discounted_above_20,
    ROUND(SUM(f.profit), 2)                      AS total_profit
FROM fact_sales f
JOIN dim_locations l ON f.location_id = l.location_id
GROUP BY l.region
ORDER BY avg_discount_pct DESC;
