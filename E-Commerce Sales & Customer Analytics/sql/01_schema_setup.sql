-- ====================================================================
-- SCRIPT 01: STAR SCHEMA DEFINITION & INDEXES
-- Purpose: Create normalized tables for Superstore Data Warehouse
-- Engine: SQLite / PostgreSQL / MySQL Compatible ANSI SQL
-- ====================================================================

-- 1. Dimension: Customers
CREATE TABLE IF NOT EXISTS dim_customers (
    customer_id     VARCHAR(20) PRIMARY KEY,
    customer_name   VARCHAR(100) NOT NULL,
    segment         VARCHAR(50) NOT NULL
);

-- 2. Dimension: Products
CREATE TABLE IF NOT EXISTS dim_products (
    product_id      VARCHAR(30) PRIMARY KEY,
    category        VARCHAR(50) NOT NULL,
    sub_category    VARCHAR(50) NOT NULL,
    product_name    VARCHAR(255) NOT NULL
);

-- 3. Dimension: Locations
CREATE TABLE IF NOT EXISTS dim_locations (
    location_id     INTEGER PRIMARY KEY,
    country         VARCHAR(50) NOT NULL,
    city            VARCHAR(100) NOT NULL,
    state           VARCHAR(50) NOT NULL,
    postal_code     VARCHAR(20),
    region          VARCHAR(20) NOT NULL
);

-- 4. Dimension: Date
CREATE TABLE IF NOT EXISTS dim_date (
    date_key        INTEGER PRIMARY KEY,
    date            DATE NOT NULL,
    year            INTEGER NOT NULL,
    quarter         INTEGER NOT NULL,
    month           INTEGER NOT NULL,
    month_name      VARCHAR(20) NOT NULL,
    month_year      VARCHAR(20) NOT NULL,
    day             INTEGER NOT NULL,
    day_of_week     INTEGER NOT NULL,
    day_name        VARCHAR(20) NOT NULL,
    is_weekend      INTEGER NOT NULL
);

-- 5. Fact Table: Sales Transactions
CREATE TABLE IF NOT EXISTS fact_sales (
    row_id          INTEGER PRIMARY KEY,
    order_id        VARCHAR(30) NOT NULL,
    order_date_key  INTEGER NOT NULL,
    ship_date_key   INTEGER NOT NULL,
    order_date      DATE NOT NULL,
    ship_date       DATE NOT NULL,
    customer_id     VARCHAR(20) NOT NULL,
    product_id      VARCHAR(30) NOT NULL,
    location_id     INTEGER NOT NULL,
    ship_mode       VARCHAR(50) NOT NULL,
    sales           DECIMAL(10,2) NOT NULL,
    quantity        INTEGER NOT NULL,
    discount        DECIMAL(4,2) NOT NULL,
    profit          DECIMAL(10,4) NOT NULL,
    cost            DECIMAL(10,4) NOT NULL,
    shipping_days   INTEGER NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id),
    FOREIGN KEY (product_id)  REFERENCES dim_products(product_id),
    FOREIGN KEY (location_id) REFERENCES dim_locations(location_id),
    FOREIGN KEY (order_date_key) REFERENCES dim_date(date_key)
);

-- 6. Performance Optimization: Indexes for Fact Table
CREATE INDEX IF NOT EXISTS idx_fact_sales_order_date ON fact_sales(order_date);
CREATE INDEX IF NOT EXISTS idx_fact_sales_customer   ON fact_sales(customer_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_product    ON fact_sales(product_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_location   ON fact_sales(location_id);
CREATE INDEX IF NOT EXISTS idx_fact_sales_discount   ON fact_sales(discount);
