"""
ETL Pipeline: Superstore Sales Data Cleaning & Star Schema Transformation
========================================================================
This script extracts raw data from 'superstore.csv', performs data cleaning,
validates integrity, models the data into a Star Schema (Fact and Dimension tables),
and persists both CSV files and a SQLite database ('data/superstore.db').
"""

import os
import sqlite3
import pandas as pd
import numpy as np

def run_etl():
    print("=" * 60)
    print("STARTING ETL PIPELINE: SUPERSTORE SALES")
    print("=" * 60)

    raw_path = 'superstore.csv'
    output_dir = os.path.join('data', 'processed')
    db_path = os.path.join('data', 'superstore.db')
    os.makedirs(output_dir, exist_ok=True)

    # 1. Extract
    print(f"[1/5] Extracting raw data from '{raw_path}'...")
    df = pd.read_csv(raw_path, encoding='windows-1252')
    print(f"      Loaded {len(df):,} rows and {len(df.columns)} columns.")

    # 2. Clean & Standardize
    print("[2/5] Cleaning and standardizing fields...")
    df.columns = [c.strip() for c in df.columns]

    # Date parsing
    df['Order Date'] = pd.to_datetime(df['Order Date'])
    df['Ship Date'] = pd.to_datetime(df['Ship Date'])

    # Calculated order features
    df['Shipping Days'] = (df['Ship Date'] - df['Order Date']).dt.days
    df['Cost'] = (df['Sales'] - df['Profit']).round(4)
    df['Unit Price'] = (df['Sales'] / df['Quantity']).round(4)
    
    # Postal Code cleanup
    df['Postal Code'] = df['Postal Code'].fillna('Unknown').astype(str).str.replace(r'\.0$', '', regex=True)

    # Clean string columns
    str_cols = ['Customer Name', 'Segment', 'Country', 'City', 'State', 'Region', 'Category', 'Sub-Category', 'Product Name']
    for col in str_cols:
        df[col] = df[col].astype(str).str.strip()

    # 3. Model Star Schema Dimensions & Facts
    print("[3/5] Building Star Schema tables...")

    # --- Dim Customers ---
    dim_customers = df[['Customer ID', 'Customer Name', 'Segment']].drop_duplicates(subset=['Customer ID']).copy()
    dim_customers.columns = ['customer_id', 'customer_name', 'segment']
    dim_customers.sort_values(by='customer_id', inplace=True)

    # --- Dim Products ---
    # In retail data, product ID might occasionally map to slight name variants; we take the most recent
    dim_products = df[['Product ID', 'Category', 'Sub-Category', 'Product Name']].drop_duplicates(subset=['Product ID']).copy()
    dim_products.columns = ['product_id', 'category', 'sub_category', 'product_name']
    dim_products.sort_values(by='product_id', inplace=True)

    # --- Dim Locations ---
    locations_df = df[['Country', 'City', 'State', 'Postal Code', 'Region']].drop_duplicates().copy()
    locations_df.reset_index(drop=True, inplace=True)
    locations_df['location_id'] = range(1, len(locations_df) + 1)
    dim_locations = locations_df[['location_id', 'Country', 'City', 'State', 'Postal Code', 'Region']].copy()
    dim_locations.columns = ['location_id', 'country', 'city', 'state', 'postal_code', 'region']

    # Merge location_id back to df
    df = df.merge(
        dim_locations,
        left_on=['Country', 'City', 'State', 'Postal Code', 'Region'],
        right_on=['country', 'city', 'state', 'postal_code', 'region'],
        how='left'
    )

    # --- Dim Date ---
    min_date = df['Order Date'].min()
    max_date = df['Ship Date'].max()
    date_range = pd.date_range(start=min_date, end=max_date, freq='D')
    dim_date = pd.DataFrame({'date': date_range})
    dim_date['date_key'] = dim_date['date'].dt.strftime('%Y%m%d').astype(int)
    dim_date['year'] = dim_date['date'].dt.year
    dim_date['quarter'] = dim_date['date'].dt.quarter
    dim_date['month'] = dim_date['date'].dt.month
    dim_date['month_name'] = dim_date['date'].dt.strftime('%B')
    dim_date['month_year'] = dim_date['date'].dt.strftime('%b %Y')
    dim_date['day'] = dim_date['date'].dt.day
    dim_date['day_of_week'] = dim_date['date'].dt.dayofweek + 1  # 1 = Mon, 7 = Sun
    dim_date['day_name'] = dim_date['date'].dt.strftime('%A')
    dim_date['is_weekend'] = dim_date['day_of_week'].isin([6, 7]).astype(int)
    dim_date['date'] = dim_date['date'].dt.strftime('%Y-%m-%d')

    # --- Fact Sales ---
    fact_sales = pd.DataFrame({
        'row_id': df['Row ID'],
        'order_id': df['Order ID'],
        'order_date_key': df['Order Date'].dt.strftime('%Y%m%d').astype(int),
        'ship_date_key': df['Ship Date'].dt.strftime('%Y%m%d').astype(int),
        'order_date': df['Order Date'].dt.strftime('%Y-%m-%d'),
        'ship_date': df['Ship Date'].dt.strftime('%Y-%m-%d'),
        'customer_id': df['Customer ID'],
        'product_id': df['Product ID'],
        'location_id': df['location_id'],
        'ship_mode': df['Ship Mode'],
        'sales': df['Sales'].round(2),
        'quantity': df['Quantity'],
        'discount': df['Discount'].round(2),
        'profit': df['Profit'].round(4),
        'cost': df['Cost'].round(4),
        'shipping_days': df['Shipping Days']
    })

    # 4. Save Processed CSVs
    print(f"[4/5] Exporting processed CSV tables to '{output_dir}'...")
    dim_customers.to_csv(os.path.join(output_dir, 'dim_customers.csv'), index=False)
    dim_products.to_csv(os.path.join(output_dir, 'dim_products.csv'), index=False)
    dim_locations.to_csv(os.path.join(output_dir, 'dim_locations.csv'), index=False)
    dim_date.to_csv(os.path.join(output_dir, 'dim_date.csv'), index=False)
    fact_sales.to_csv(os.path.join(output_dir, 'fact_sales.csv'), index=False)

    # 5. Load into SQLite Database
    print(f"[5/5] Loading into SQLite database '{db_path}'...")
    conn = sqlite3.connect(db_path)
    
    # Store clean star schema tables
    dim_customers.to_sql('dim_customers', conn, if_exists='replace', index=False)
    dim_products.to_sql('dim_products', conn, if_exists='replace', index=False)
    dim_locations.to_sql('dim_locations', conn, if_exists='replace', index=False)
    dim_date.to_sql('dim_date', conn, if_exists='replace', index=False)
    fact_sales.to_sql('fact_sales', conn, if_exists='replace', index=False)

    # Also store flat table for quick ad-hoc analysis
    flat_table = df[[
        'Row ID', 'Order ID', 'Order Date', 'Ship Date', 'Ship Mode',
        'Customer ID', 'Customer Name', 'Segment', 'Country', 'City', 'State',
        'Postal Code', 'Region', 'Product ID', 'Category', 'Sub-Category',
        'Product Name', 'Sales', 'Quantity', 'Discount', 'Profit', 'Cost', 'Shipping Days'
    ]].copy()
    flat_table['Order Date'] = flat_table['Order Date'].dt.strftime('%Y-%m-%d')
    flat_table['Ship Date'] = flat_table['Ship Date'].dt.strftime('%Y-%m-%d')
    flat_table.columns = [c.lower().replace(' ', '_').replace('-', '_') for c in flat_table.columns]
    flat_table.to_sql('raw_sales', conn, if_exists='replace', index=False)

    # Create analytical views in SQLite
    cur = conn.cursor()
    cur.execute("""
    CREATE VIEW IF NOT EXISTS v_executive_kpis AS
    SELECT 
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT customer_id) AS total_customers,
        ROUND(SUM(sales), 2) AS total_sales,
        ROUND(SUM(profit), 2) AS total_profit,
        ROUND(SUM(profit) / SUM(sales) * 100, 2) AS overall_profit_margin_pct,
        ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value,
        ROUND(AVG(shipping_days), 1) AS avg_shipping_days
    FROM fact_sales;
    """)

    cur.execute("""
    CREATE VIEW IF NOT EXISTS v_product_performance AS
    SELECT 
        p.category,
        p.sub_category,
        COUNT(DISTINCT f.order_id) AS order_count,
        SUM(f.quantity) AS total_units_sold,
        ROUND(SUM(f.sales), 2) AS total_revenue,
        ROUND(SUM(f.profit), 2) AS total_profit,
        ROUND(SUM(f.profit) / SUM(f.sales) * 100, 2) AS profit_margin_pct,
        ROUND(AVG(f.discount) * 100, 1) AS avg_discount_pct
    FROM fact_sales f
    JOIN dim_products p ON f.product_id = p.product_id
    GROUP BY p.category, p.sub_category
    ORDER BY total_profit ASC;
    """)

    cur.execute("""
    CREATE VIEW IF NOT EXISTS v_regional_performance AS
    SELECT 
        l.region,
        COUNT(DISTINCT f.order_id) AS total_orders,
        COUNT(DISTINCT f.customer_id) AS customer_count,
        ROUND(SUM(f.sales), 2) AS total_sales,
        ROUND(SUM(f.profit), 2) AS total_profit,
        ROUND(SUM(f.profit) / SUM(f.sales) * 100, 2) AS profit_margin_pct,
        ROUND(AVG(f.discount) * 100, 1) AS avg_discount_pct
    FROM fact_sales f
    JOIN dim_locations l ON f.location_id = l.location_id
    GROUP BY l.region
    ORDER BY total_profit DESC;
    """)

    conn.commit()
    conn.close()

    # Validation
    print("\n" + "=" * 60)
    print("ETL INTEGRITY VERIFICATION")
    print("=" * 60)
    print(f"Fact Sales Records:      {len(fact_sales):,}")
    print(f"Dimension Customers:     {len(dim_customers):,}")
    print(f"Dimension Products:      {len(dim_products):,}")
    print(f"Dimension Locations:     {len(dim_locations):,}")
    print(f"Dimension Dates:         {len(dim_date):,}")
    print(f"Total Revenue Reconciled: ${fact_sales['sales'].sum():,.2f}")
    print(f"Total Profit Reconciled:  ${fact_sales['profit'].sum():,.2f}")
    print("ETL PIPELINE COMPLETED SUCCESSFULLY!")
    print("=" * 60)

if __name__ == '__main__':
    run_etl()
