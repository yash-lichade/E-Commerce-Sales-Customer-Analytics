-- ====================================================================
-- SCRIPT 06: CUSTOMER SEGMENTATION & RFM VALUE ANALYSIS
-- Purpose: Segment customer base by business tier, loyalty, and monetary contribution
-- ====================================================================

-- --------------------------------------------------------------------
-- Query 6.1: High-Level Performance by Customer Segment
-- --------------------------------------------------------------------
SELECT 
    c.segment,
    COUNT(DISTINCT c.customer_id)                AS total_customers,
    COUNT(DISTINCT f.order_id)                   AS total_orders,
    ROUND(SUM(f.sales), 2)                       AS total_sales,
    ROUND(SUM(f.profit), 2)                      AS total_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct,
    ROUND(SUM(f.sales) / COUNT(DISTINCT c.customer_id), 2) AS avg_revenue_per_customer
FROM fact_sales f
JOIN dim_customers c ON f.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY total_sales DESC;

-- --------------------------------------------------------------------
-- Query 6.2: Top 15 Most Valuable Customers (Lifetime Value)
-- --------------------------------------------------------------------
SELECT 
    c.customer_id,
    c.customer_name,
    c.segment,
    COUNT(DISTINCT f.order_id)                   AS order_count,
    SUM(f.quantity)                              AS total_units_bought,
    ROUND(SUM(f.sales), 2)                       AS lifetime_revenue,
    ROUND(SUM(f.profit), 2)                      AS lifetime_profit,
    ROUND((SUM(f.profit) / SUM(f.sales)) * 100, 2) AS profit_margin_pct
FROM fact_sales f
JOIN dim_customers c ON f.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment
ORDER BY lifetime_profit DESC
LIMIT 15;

-- --------------------------------------------------------------------
-- Query 6.3: RFM (Recency, Frequency, Monetary) Segmentation
-- --------------------------------------------------------------------
WITH max_dataset_date AS (
    SELECT MAX(order_date) AS max_date FROM fact_sales
),
customer_rfm_raw AS (
    SELECT 
        f.customer_id,
        c.customer_name,
        c.segment,
        -- Recency: Days since last order relative to max date
        JULIANDAY((SELECT max_date FROM max_dataset_date)) - JULIANDAY(MAX(f.order_date)) AS recency_days,
        -- Frequency: Number of unique orders
        COUNT(DISTINCT f.order_id) AS frequency,
        -- Monetary: Total spend
        SUM(f.sales) AS monetary
    FROM fact_sales f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    GROUP BY f.customer_id, c.customer_name, c.segment
),
rfm_scores AS (
    SELECT 
        customer_id,
        customer_name,
        segment,
        ROUND(recency_days, 0) AS recency_days,
        frequency,
        ROUND(monetary, 2) AS monetary,
        -- Score 1-4 (Recency: lower days = higher score 4)
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
        -- Score 1-4 (Frequency: higher count = higher score 4)
        NTILE(4) OVER (ORDER BY frequency ASC) AS f_score,
        -- Score 1-4 (Monetary: higher spend = higher score 4)
        NTILE(4) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_rfm_raw
)
SELECT 
    customer_id,
    customer_name,
    segment,
    recency_days,
    frequency,
    monetary,
    (r_score || f_score || m_score) AS rfm_combined_score,
    CASE 
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Champions / High Value'
        WHEN r_score >= 3 AND f_score >= 2 THEN 'Loyal Active Customers'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk / Need Win-Back'
        WHEN r_score <= 1 AND f_score <= 2 THEN 'Hibernating / Dormant'
        ELSE 'Potential Loyalist / Promising'
    END AS customer_tier
FROM rfm_scores
ORDER BY monetary DESC
LIMIT 25;
