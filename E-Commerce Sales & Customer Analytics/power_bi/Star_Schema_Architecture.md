# Star Schema Data Model Architecture

## 1. Overview
This project models the raw transaction records into a Kimball-style **Star Schema** optimized for high-performance Power BI reporting, fast DAX calculations, and clean SQL aggregation.

Moving from a flat file (21 columns in a single CSV) to an enterprise Star Schema delivers:
* **Storage Reduction & Performance**: Redundant strings (customer names, address details, category titles) are stored once in dimension tables.
* **Granular Time Intelligence**: An explicit `dim_date` table unlocks native DAX time-intelligence (`SAMEPERIODLASTYEAR`, `TOTALYTD`, `DATEADD`).
* **Optimized Cardinality**: Filter propagation is strictly one-to-many (`1:*`) with single cross-filtering direction, preventing circular dependencies and slow query plans.

---

## 2. Entity-Relationship Diagram (ERD)

```mermaid
erDiagram
    dim_customers ||--o{ fact_sales : "1 to Many (customer_id)"
    dim_products ||--o{ fact_sales : "1 to Many (product_id)"
    dim_locations ||--o{ fact_sales : "1 to Many (location_id)"
    dim_date ||--o{ fact_sales : "1 to Many (order_date_key)"

    dim_customers {
        varchar customer_id PK "Unique Customer Identifier"
        varchar customer_name "Customer Full Name"
        varchar segment "Consumer / Corporate / Home Office"
    }

    dim_products {
        varchar product_id PK "Unique Product Identifier"
        varchar category "Furniture / Office Supplies / Technology"
        varchar sub_category "17 Sub-categories"
        varchar product_name "Full Catalog Name"
    }

    dim_locations {
        integer location_id PK "Surrogate Location Key"
        varchar country "Country"
        varchar city "City"
        varchar state "State / Territory"
        varchar postal_code "Standardized Postal Code"
        varchar region "Central / East / South / West"
    }

    dim_date {
        integer date_key PK "YYYYMMDD Integer"
        date date "Calendar Date"
        integer year "Year (2014-2017)"
        integer quarter "Quarter (1-4)"
        integer month "Month Number (1-12)"
        varchar month_name "Full Month Name"
        varchar month_year "MMM YYYY"
        integer day "Day of Month"
        integer day_of_week "1 (Mon) to 7 (Sun)"
        varchar day_name "Monday to Sunday"
        integer is_weekend "1 = Weekend, 0 = Weekday"
    }

    fact_sales {
        integer row_id PK "Transaction Row Key"
        varchar order_id "Order Identifier"
        integer order_date_key FK "Links to dim_date(date_key)"
        integer ship_date_key "Links to dim_date(date_key)"
        date order_date "Order Placement Date"
        date ship_date "Shipment Fulfillment Date"
        varchar customer_id FK "Links to dim_customers"
        varchar product_id FK "Links to dim_products"
        integer location_id FK "Links to dim_locations"
        varchar ship_mode "Same Day / First / Second / Standard"
        decimal sales "Revenue Amount ($)"
        integer quantity "Units Purchased"
        decimal discount "Discount Rate (0.00 to 0.80)"
        decimal profit "Net Profit Margin ($)"
        decimal cost "Calculated COGS ($)"
        integer shipping_days "Fulfillment Lead Time (Days)"
    }
```

---

## 3. Dimension & Fact Specifications

### Fact Table: `fact_sales`
* **Grain**: One row per distinct product line-item in an order.
* **Volume**: 9,994 transaction records.
* **Numeric Measures**: `sales`, `quantity`, `discount`, `profit`, `cost`, `shipping_days`.
* **Foreign Keys**: `customer_id`, `product_id`, `location_id`, `order_date_key`.

### Dimension Tables:
1. **`dim_customers`** (793 records): Contains customer profile and segment classifications.
2. **`dim_products`** (1,862 records): Hierarchical catalog taxonomy: Category $\rightarrow$ Sub-Category $\rightarrow$ Product Name.
3. **`dim_locations`** (632 unique geographic nodes): Normalized geographic hierarchy: Country $\rightarrow$ Region $\rightarrow$ State $\rightarrow$ City $\rightarrow$ Postal Code.
4. **`dim_date`** (1,464 records): Continuous calendar spanning 2014-01-01 through 2017-12-31 with calendar attributes.

---

## 4. Power BI Implementation Guide
1. In Power BI Desktop, click **Get Data** $\rightarrow$ **Folder** or **CSV** pointing to `data/processed/`.
2. Load all 5 tables: `dim_customers`, `dim_products`, `dim_locations`, `dim_date`, and `fact_sales`.
3. In Model View, create the 4 relationships:
   * `dim_customers[customer_id]` $\rightarrow$ `fact_sales[customer_id]` (`1:*`, Single)
   * `dim_products[product_id]` $\rightarrow$ `fact_sales[product_id]` (`1:*`, Single)
   * `dim_locations[location_id]` $\rightarrow$ `fact_sales[location_id]` (`1:*`, Single)
   * `dim_date[date_key]` $\rightarrow$ `fact_sales[order_date_key]` (`1:*`, Single)
4. Right-click `dim_date` $\rightarrow$ **Mark as Date Table** $\rightarrow$ select `date` column.
5. Create a dedicated measure table `_Measures` and paste the DAX code from `power_bi/DAX_Measures.dax`.
