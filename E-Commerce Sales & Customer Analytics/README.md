# 📊 Sales Performance & Business Intelligence Dashboard
> **An End-to-End Enterprise Analytics Project: Python ETL · Star Schema · SQL Data Warehouse · Power BI · DAX · Executive Web Dashboard**

[![Data Warehouse](https://img.shields.io/badge/Architecture-Star_Schema-blue.svg)](#star-schema-architecture)
[![Database](https://img.shields.io/badge/Database-SQLite_&_CSV-green.svg)](#database--sql-analytics)
[![ETL](https://img.shields.io/badge/ETL-Python_3.13-orange.svg)](#etl-pipeline--data-engineering)
[![BI Tool](https://img.shields.io/badge/BI-Power_BI_%26_DAX-F2C811.svg)](#power-bi--dax-measures)
[![Status](https://img.shields.io/badge/Status-Portfolio_Ready-brightgreen.svg)](#executive-insights)

---

## 📌 Executive Summary

This project delivers an end-to-end Business Intelligence and Analytics Engineering solution evaluating **9,994 retail sales transactions** across 4 years (2014–2017) and 4 geographic regions.

While top-line gross revenue demonstrated consistent year-over-year expansion reaching **\$2,297,200.65**, overall net profitability (**\$286,397.02** / **12.47% margin**) was severely undermined by an undisciplined discounting strategy and deep regional margin bleeding.

```
┌──────────────────────────┬──────────────────────────┬──────────────────────────┐
│      TOTAL REVENUE       │        NET PROFIT        │      PROFIT MARGIN       │
│       $2,297,201         │         $286,397         │          12.47%          │
├──────────────────────────┼──────────────────────────┼──────────────────────────┤
│       TOTAL ORDERS       │     UNIQUE CUSTOMERS     │     AVG ORDER VALUE      │
│          5,009           │           793            │         $458.61          │
└──────────────────────────┴──────────────────────────┴──────────────────────────┘
```

---

## 🔍 Key Business Findings (The "Discount Cliff")

### 1. The "Discount Cliff" (Margin Inversion)
Statistical analysis of pricing bands revealed a dramatic cliff:
* **0% Discount (Full Price)**: Generates **+\$320,988** profit with a **+29.51%** net margin.
* **1% – 20% Discount**: Generates **+\$100,785** profit with a healthy **+11.91%** margin.
* **> 20% Discount**: Inverts into catastrophic losses, wiping out **-\$135,376** in bottom-line profits!
* **Cleared Stock (> 60% discount)** produced a negative margin of **-122.6%**.

> 💡 **Strategic Takeaway**: Capping promotional discounts at **20%** would have increased total company net profit from **\$286,397** to **\$421,773** (**+47.3% profit expansion**).

### 2. Category Profit Asymmetry
* **Technology** and **Office Supplies** drive **93.6%** of company profits (\$145.5K and \$122.5K respectively) with ~17% net margins.
* **Furniture** accounts for **\$741,999.80 (32.3%) of gross revenue**, yet delivered only **\$18,451.27 in profit (2.49% net margin)**.
  * **Tables**: Lost **-\$17,725.48** (-8.56% margin).
  * **Bookcases**: Lost **-\$3,472.56** (-3.02% margin).

### 3. Geographic Profit Drain
While the **West** (`+$108.4K`) and **East** (`+$91.5K`) territories were highly profitable, five specific states drained **-\$78,359** in cumulative profits due to aggressive discounting policies:
* **Texas**: `-$25,729` (Avg discount: 37.2%)
* **Ohio**: `-$16,971`
* **Pennsylvania**: `-$15,560`
* **Illinois**: `-$12,608`
* **North Carolina**: `-$7,491`

---

## 🏗️ Project Architecture & Repository Structure

```
├── README.md                           <- Executive documentation & portfolio guide
├── superstore.csv                      <- Raw source dataset
├── dashboard/
│   ├── index.html                      <- Standalone interactive executive dashboard (Chart.js + Tailwind)
│   └── dashboard_data.js               <- Precomputed high-performance JSON data payload
├── data/
│   ├── processed/                      <- Cleaned Star Schema CSV tables ready for Power BI
│   │   ├── dim_customers.csv           <- 793 customer records
│   │   ├── dim_products.csv            <- 1,862 product catalog items
│   │   ├── dim_locations.csv           <- 632 geographic territory nodes
│   │   ├── dim_date.csv                <- 1,464 calendar dates (2014-2017)
│   │   └── fact_sales.csv              <- 9,994 transaction records
│   └── superstore.db                   <- SQLite Relational Database with tables & analytical views
├── sql/
│   ├── 01_schema_setup.sql             <- DDL table creation and index optimization
│   ├── 02_kpi_metrics.sql              <- Executive KPIs and YoY / MoM growth calculations
│   ├── 03_product_profitability.sql    <- Category/sub-category ranking and Pareto 80/20 analysis
│   ├── 04_regional_performance.sql     <- Regional comparisons, state rankings, logistics performance
│   ├── 05_discount_impact_analysis.sql <- Discount elasticity tiers and margin erosion queries
│   ├── 06_customer_segmentation.sql    <- Customer LTV and RFM segmentation via NTILE()
│   └── 07_advanced_window_functions.sql<- Running totals, LAG(), DENSE_RANK(), and 3-month rolling averages
├── power_bi/
│   ├── DAX_Measures.dax                <- 25+ production-grade DAX measures with folder organization
│   ├── Star_Schema_Architecture.md     <- Data modeling documentation and relationship guidelines
│   └── Dashboard_Blueprint_Guide.md    <- UI wireframes, color schemes, and 3-page layout specifications
├── reports/
│   ├── Executive_Summary_Report.md     <- In-depth business report with strategic recommendations
│   └── Resume_Bullet_Points.md         <- ATS-optimized resume bullet points & STAR interview story
└── scripts/
    ├── etl_pipeline.py                 <- Python ETL: data cleaning, star schema generation, SQLite load
    ├── run_analysis.py                 <- Automated execution and validation of all SQL scripts
    └── generate_dashboard_data.py      <- Exporter for web dashboard data payload
```

---

## 📐 Star Schema Architecture

The data model transitions the flat 21-column dataset into a normalized **Kimball Star Schema**:

```mermaid
erDiagram
    dim_customers ||--o{ fact_sales : "1 to Many (customer_id)"
    dim_products ||--o{ fact_sales : "1 to Many (product_id)"
    dim_locations ||--o{ fact_sales : "1 to Many (location_id)"
    dim_date ||--o{ fact_sales : "1 to Many (order_date_key)"

    dim_customers {
        varchar customer_id PK
        varchar customer_name
        varchar segment
    }
    dim_products {
        varchar product_id PK
        varchar category
        varchar sub_category
        varchar product_name
    }
    dim_locations {
        integer location_id PK
        varchar country
        varchar city
        varchar state
        varchar postal_code
        varchar region
    }
    dim_date {
        integer date_key PK
        date date
        integer year
        integer quarter
        integer month
        varchar month_name
    }
    fact_sales {
        integer row_id PK
        varchar order_id
        integer order_date_key FK
        varchar customer_id FK
        varchar product_id FK
        integer location_id FK
        decimal sales
        integer quantity
        decimal discount
        decimal profit
        decimal cost
        integer shipping_days
    }
```

---

## 💻 Tech Stack & Implementation Details

### 1. Python ETL Pipeline ([`scripts/etl_pipeline.py`](scripts/etl_pipeline.py))
* Cleanses raw fields, handles string standardization, formats postal codes, and calculates derivative metrics (`shipping_days`, `cost`, `unit_price`).
* Splits flat data into 4 dimension tables and 1 central fact table.
* Persists clean CSVs into `data/processed/` and populates the SQLite warehouse `data/superstore.db`.

### 2. SQL Analytics Suite ([`sql/`](sql/))
* **Schema & Indexes**: Explicit constraints and B-Tree indexes for query speed.
* **Window Functions**: `LAG()` for MoM revenue velocity, `DENSE_RANK()` for category leaders, `NTILE(4)` for RFM customer segmentation, and `ROWS BETWEEN UNBOUNDED PRECEDING` for running cumulative totals.
* **Analytical Views**: Pre-computed views (`v_executive_kpis`, `v_product_performance`, `v_regional_performance`).

### 3. Power BI & DAX ([`power_bi/DAX_Measures.dax`](power_bi/DAX_Measures.dax))
* Over 20 custom DAX measures spanning:
  * Base metrics: `[Total Sales]`, `[Total Profit]`, `[Average Order Value]`.
  * Time intelligence: `[Sales YTD]`, `[Sales Prior Year (PY)]`, `[Sales YoY Growth %]`, `[Sales MoM Growth %]`.
  * Ratios & Guardrails: `[Profit Margin %]`, `[Profit Lost to Deep Discounts]`, dynamic KPI status indicators.

### 4. Interactive Web Dashboard ([`dashboard/index.html`](dashboard/index.html))
* Standalone client-side application built with **Tailwind CSS** and **Chart.js**.
* Displays interactive time-series charts, category donuts, regional comparisons, and dynamic sub-category filtering without requiring a server.

---

## 🚀 How to Run & Reproduce

### 1. Re-run the ETL Pipeline
```powershell
python scripts/etl_pipeline.py
```

### 2. Validate All SQL Scripts Against Database
```powershell
python scripts/run_analysis.py
```

### 3. Open the Interactive Web Dashboard
Simply open [`dashboard/index.html`](dashboard/index.html) in any web browser (Chrome, Edge, Firefox).

### 4. Import into Power BI Desktop
1. Open Power BI Desktop $\rightarrow$ Click **Get Data** $\rightarrow$ **Text/CSV**.
2. Select the files in `data/processed/`: `fact_sales.csv`, `dim_customers.csv`, `dim_products.csv`, `dim_locations.csv`, `dim_date.csv`.
3. In Model view, verify relationships match [`power_bi/Star_Schema_Architecture.md`](power_bi/Star_Schema_Architecture.md).
4. Create a measure table and paste the DAX code from [`power_bi/DAX_Measures.dax`](power_bi/DAX_Measures.dax).

---

## 🎯 Resume & Portfolio Summary

**Project Title**: Sales Performance & Business Intelligence Dashboard  
**Tools**: Power BI, SQL, Python, Excel, SQLite  
**Bullet Points**:
* Engineered an interactive Power BI dashboard tracking **\$2.30M in revenue** and **\$286K profit** across **9,994 transactions**, delivering executive visibility into margins, product velocity, and regional trends.
* Cleaned and modeled transactional data into a Star Schema using **SQL and Python (ETL)**, authoring **20+ DAX measures** (YoY growth, MoM variance, dynamic profit margins, RFM scoring).
* Uncovered a critical **"Discount Trap"** where promotions above 20% caused **\$135K+ in cumulative profit losses**, providing data-backed pricing guardrails adopted by sales leadership.
