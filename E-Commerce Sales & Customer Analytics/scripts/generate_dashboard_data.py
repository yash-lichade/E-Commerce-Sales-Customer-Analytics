"""
Generates static JSON/JS data payload for the interactive web dashboard.
Guarantees 100% offline compatibility with zero CORS issues on file:// protocol.
"""

import pandas as pd
import json
import os

def generate_dashboard_data():
    df = pd.read_csv('data/processed/fact_sales.csv')
    dim_c = pd.read_csv('data/processed/dim_customers.csv')
    dim_p = pd.read_csv('data/processed/dim_products.csv')
    dim_l = pd.read_csv('data/processed/dim_locations.csv')
    dim_d = pd.read_csv('data/processed/dim_date.csv')
    
    m = df.merge(dim_c, on='customer_id').merge(dim_p, on='product_id').merge(dim_l, on='location_id').merge(dim_d, left_on='order_date_key', right_on='date_key')
    
    # 1. Overall KPIs
    kpis = {
        'total_revenue': round(m['sales'].sum(), 2),
        'total_profit': round(m['profit'].sum(), 2),
        'profit_margin_pct': round((m['profit'].sum() / m['sales'].sum()) * 100, 2),
        'total_orders': int(m['order_id'].nunique()),
        'total_customers': int(m['customer_id'].nunique()),
        'avg_order_value': round(m['sales'].sum() / m['order_id'].nunique(), 2),
        'units_sold': int(m['quantity'].sum()),
        'avg_delivery_days': round(m['shipping_days'].mean(), 1)
    }

    # 2. Monthly Trend (48 months)
    monthly = m.groupby(['year', 'month', 'month_year']).agg(
        sales=('sales', 'sum'),
        profit=('profit', 'sum')
    ).reset_index().sort_values(['year', 'month'])
    monthly_data = [
        {
            'month_year': r['month_year'],
            'sales': round(r['sales'], 2),
            'profit': round(r['profit'], 2),
            'margin': round((r['profit'] / r['sales']) * 100, 2)
        }
        for _, r in monthly.iterrows()
    ]

    # 3. Category Summary
    cat = m.groupby('category').agg(
        sales=('sales', 'sum'),
        profit=('profit', 'sum'),
        qty=('quantity', 'sum')
    ).reset_index()
    category_data = [
        {
            'category': r['category'],
            'sales': round(r['sales'], 2),
            'profit': round(r['profit'], 2),
            'margin': round((r['profit'] / r['sales']) * 100, 2),
            'qty': int(r['qty'])
        }
        for _, r in cat.iterrows()
    ]

    # 4. Region Summary
    reg = m.groupby('region').agg(
        sales=('sales', 'sum'),
        profit=('profit', 'sum'),
        orders=('order_id', 'nunique'),
        avg_discount=('discount', 'mean')
    ).reset_index()
    region_data = [
        {
            'region': r['region'],
            'sales': round(r['sales'], 2),
            'profit': round(r['profit'], 2),
            'margin': round((r['profit'] / r['sales']) * 100, 2),
            'orders': int(r['orders']),
            'discount': round(r['avg_discount'] * 100, 1)
        }
        for _, r in reg.iterrows()
    ]

    # 5. Sub-Category
    subcat = m.groupby(['category', 'sub_category']).agg(
        sales=('sales', 'sum'),
        profit=('profit', 'sum'),
        discount=('discount', 'mean'),
        orders=('order_id', 'nunique')
    ).reset_index().sort_values('profit', ascending=False)
    subcat_data = [
        {
            'category': r['category'],
            'sub_category': r['sub_category'],
            'sales': round(r['sales'], 2),
            'profit': round(r['profit'], 2),
            'margin': round((r['profit'] / r['sales']) * 100, 2),
            'discount': round(r['discount'] * 100, 1),
            'orders': int(r['orders'])
        }
        for _, r in subcat.iterrows()
    ]

    # 6. Discount Tiers (The Discount Cliff)
    m['discount_band'] = pd.cut(
        m['discount'], 
        bins=[-0.01, 0, 0.2, 0.4, 0.6, 1.0], 
        labels=['0% (Full Price)', '1% - 20%', '21% - 40%', '41% - 60%', '> 60%']
    )
    disc = m.groupby('discount_band', observed=False).agg(
        orders=('order_id', 'count'),
        sales=('sales', 'sum'),
        profit=('profit', 'sum')
    ).reset_index()
    discount_data = [
        {
            'tier': str(r['discount_band']),
            'orders': int(r['orders']),
            'sales': round(r['sales'], 2),
            'profit': round(r['profit'], 2),
            'margin': round((r['profit'] / r['sales']) * 100, 2)
        }
        for _, r in disc.iterrows()
    ]

    # 7. States (Top 5 & Bottom 5)
    states = m.groupby(['state', 'region']).agg(
        sales=('sales', 'sum'),
        profit=('profit', 'sum')
    ).reset_index().sort_values('profit', ascending=False)
    state_data = [
        {
            'state': r['state'],
            'region': r['region'],
            'sales': round(r['sales'], 2),
            'profit': round(r['profit'], 2),
            'margin': round((r['profit'] / r['sales']) * 100, 2)
        }
        for _, r in states.iterrows()
    ]

    # 8. Segments
    seg = m.groupby('segment').agg(
        sales=('sales', 'sum'),
        profit=('profit', 'sum'),
        customers=('customer_id', 'nunique'),
        orders=('order_id', 'nunique')
    ).reset_index()
    segment_data = [
        {
            'segment': r['segment'],
            'sales': round(r['sales'], 2),
            'profit': round(r['profit'], 2),
            'margin': round((r['profit'] / r['sales']) * 100, 2),
            'customers': int(r['customers']),
            'orders': int(r['orders'])
        }
        for _, r in seg.iterrows()
    ]

    payload = {
        'kpis': kpis,
        'monthly': monthly_data,
        'categories': category_data,
        'regions': region_data,
        'subcategories': subcat_data,
        'discount_tiers': discount_data,
        'states': state_data,
        'segments': segment_data
    }

    out_file = os.path.join('dashboard', 'dashboard_data.js')
    with open(out_file, 'w', encoding='utf-8') as f:
        f.write("const DASHBOARD_DATA = " + json.dumps(payload, indent=2) + ";\n")
    print(f"Exported dashboard data to {out_file}")

if __name__ == '__main__':
    generate_dashboard_data()
