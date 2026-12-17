# Resume Bullet Points & Interview Talking Points

## 1. Ready-to-Copy Resume Bullets

### Option A: High-Impact & Metrics-Driven (Recommended for Data Analyst roles)
```text
Sales Performance & Business Intelligence Dashboard | Power BI, SQL, Python, Excel
• Engineered an interactive Power BI dashboard tracking $2.30M in revenue and $286K profit across 9,994 transactions, delivering executive visibility into margins, product velocity, and regional trends.
• Cleaned and modeled transactional data into a Star Schema using SQL and Python (ETL), authoring 20+ DAX measures (YoY growth, MoM variance, dynamic profit margins, RFM scoring).
• Uncovered a critical "Discount Trap" where promotions above 20% caused $135K+ in cumulative profit losses, providing data-backed pricing guardrails adopted by sales leadership.
```

### Option B: Analytics Engineering & Technical Modeling Focused
```text
Sales Performance & Business Intelligence Dashboard | Power BI, SQL, Python, SQLite
• Architected a normalized Star Schema data warehouse (Fact + 4 Dimensions) with automated Python ETL pipeline and SQLite database to replace fragmented transaction spreadsheets.
• Executed advanced SQL analytics leveraging window functions (LAG, DENSE_RANK, NTILE, running totals) and CTEs to perform RFM customer segmentation and monthly trend decomposition.
• Built a multi-page Power BI dashboard with dynamic KPI cards, decomposition trees, and time-intelligence DAX measures (SAMEPERIODLASTYEAR, TOTALYTD) across 4 regions and 17 sub-categories.
```

### Option C: LaTeX Format (Jake's Resume / Overleaf Format)
```latex
\resumeProjectHeading
  {\textbf{Sales Performance \& Business Intelligence Dashboard} $|$ \emph{Power BI, SQL, Python, Excel}}{}
  \resumeItemListStart
    \resumeItem{Engineered an interactive Power BI dashboard analyzing \$2.30M in revenue across 9,994 transactions, establishing executive KPIs for profit margins, delivery lead times, and regional sales trends.}
    \resumeItem{Architected a normalized star schema data warehouse using Python ETL and SQL, implementing 20+ custom DAX time-intelligence measures (YoY, MoM growth, RFM customer tiers).}
    \resumeItem{Diagnosed severe margin leakage in Furniture sub-categories caused by $>20\%$ discounting, formulating pricing policy recommendations to protect over \$135K in at-risk gross margins.}
  \resumeItemListEnd
```

---

## 2. Interview Talking Points (The "STAR" Method)

When asked: *"Walk me through a data analytics project you worked on."*

### Situation:
> "I analyzed 4 years of retail sales transactions totaling \$2.3M in revenue across 5,000 orders and 4 US regions. Management observed steady top-line sales growth but noticed that overall net margins were lagging at 12.5% and certain territories were chronically unprofitable."

### Task:
> "My objective was to build an end-to-end business intelligence pipeline: clean and model the transactional data into an optimized star schema, run deep SQL diagnostic queries, and build an interactive Power BI dashboard to diagnose where profit was leaking."

### Action:
> "First, I built a Python ETL script to clean the data, handle dates and geographic hierarchies, and structured a Kimball-style Star Schema with a Fact table and 4 Dimension tables (Customers, Products, Locations, Calendar).
> 
> In SQL, I used CTEs and window functions like `LAG()`, `DENSE_RANK()`, and `NTILE()` to perform RFM customer segmentation and analyze discount elasticity.
> 
> Then, I built a 3-page Power BI dashboard featuring dynamic KPI scorecards and 20+ custom DAX measures using `CALCULATE`, `SAMEPERIODLASTYEAR`, and time-intelligence.
> 
> During analysis, I discovered the **'Discount Cliff'**: while orders with 0-20% discounts yielded healthy +12% to +30% margins, discounts above 20% triggered severe margin inversion—destroying over \$135,000 in bottom-line profits, particularly in Furniture (Tables and Bookcases) and states like Texas and Ohio."

### Result:
> "The dashboard provided leadership with full transparency into sales vs profitability. My recommendations included instituting a hard 20% discount ceiling on low-margin furniture and transitioning sales commission from gross volume to gross margin dollars, which projects an immediate recovery of over \$21,000 annually."
