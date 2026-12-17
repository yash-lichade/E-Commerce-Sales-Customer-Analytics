# Complete Step-by-Step Guide: Building Your Dashboard in Power BI Desktop

Power BI Desktop has been opened on your computer. Follow these steps to build your 3-page executive dashboard in under 10 minutes.

---

## ⚡ STEP 1: Load the 5 Cleaned Tables (2 Minutes)

You have two fast ways to import the data into Power BI:

### Recommended Method: "Get Data -> Text/CSV"
1. In Power BI Desktop, click **Get Data** on the Home ribbon $\rightarrow$ select **Text/CSV**.
2. Navigate to your project folder:
   `C:\Users\yslic\OneDrive\Desktop\Data Analytics Project 2\data\processed\`
3. Select and load each of the 5 files (click **Load** for each):
   * `fact_sales.csv` (The central transaction fact table)
   * `dim_customers.csv` (Customer master)
   * `dim_products.csv` (Product catalog)
   * `dim_locations.csv` (Geographic hierarchy)
   * `dim_date.csv` (Calendar dimension)

*(Alternative: Click **Transform Data** $\rightarrow$ **New Source** $\rightarrow$ **Blank Query** $\rightarrow$ **Advanced Editor** and paste the ready-to-use M scripts from [`power_bi/PowerQuery_M_Script.m`](file:///c:/Users/yslic/OneDrive/Desktop/Data%20Analytics%20Project%202/power_bi/PowerQuery_M_Script.m)).*

---

## 📐 STEP 2: Configure Relationships (Model View)

1. On the left navigation bar, switch to **Model view** (the icon with 3 connected boxes).
2. Ensure you have the classic **Star Schema** with `fact_sales` in the center:
   * Drag `dim_customers[customer_id]` $\rightarrow$ `fact_sales[customer_id]` (`1:*`, Single)
   * Drag `dim_products[product_id]` $\rightarrow$ `fact_sales[product_id]` (`1:*`, Single)
   * Drag `dim_locations[location_id]` $\rightarrow$ `fact_sales[location_id]` (`1:*`, Single)
   * Drag `dim_date[date_key]` $\rightarrow$ `fact_sales[order_date_key]` (`1:*`, Single)
3. **Mark Date Table**:
   * Right-click `dim_date` in the data pane $\rightarrow$ click **Mark as date table** $\rightarrow$ select `date` column $\rightarrow$ Click OK.

---

## 🔢 STEP 3: Create Measures Table & DAX (2 Minutes)

1. On the **Home** ribbon, click **Enter Data**.
2. Name the table `_Measures` and click **Load**.
3. Right-click `_Measures` $\rightarrow$ click **New Measure**.
4. Copy and paste the core measures from [`power_bi/DAX_Measures.dax`](file:///c:/Users/yslic/OneDrive/Desktop/Data%20Analytics%20Project%202/power_bi/DAX_Measures.dax):

```dax
Total Sales = SUM(fact_sales[sales])

Total Profit = SUM(fact_sales[profit])

Profit Margin % = DIVIDE([Total Profit], [Total Sales], 0)

Total Orders = DISTINCTCOUNT(fact_sales[order_id])

Average Order Value = DIVIDE([Total Sales], [Total Orders], 0)

Sales Prior Year (PY) = CALCULATE([Total Sales], SAMEPERIODLASTYEAR(dim_date[date]))

Sales YoY Growth % = DIVIDE([Total Sales] - [Sales Prior Year (PY)], [Sales Prior Year (PY)], 0)
```
*(Format `Total Sales` and `Total Profit` as Currency `$`, and `Profit Margin %` as Percentage `%` in the Measure Tools ribbon).*

---

## 📊 STEP 4: Build Page 1 — Executive Overview

Rename Page 1 to **"Executive Overview"**:

1. **Header Banner**:
   * Insert $\rightarrow$ Shape (Rounded Rectangle) across the top.
   * Add a Text box: *"Sales Performance & Business Intelligence Dashboard"*.
2. **Top Row: 4 KPI Cards** (Select the **Card** or **New Card** visual):
   * Card 1: `[Total Sales]` (Shows **\$2.30M**)
   * Card 2: `[Total Profit]` (Shows **\$286.4K**)
   * Card 3: `[Profit Margin %]` (Shows **12.47%**)
   * Card 4: `[Total Orders]` (Shows **5,009**)
3. **Monthly Sales vs Profit Trend**:
   * Add a **Line and Clustered Column Chart**:
     * X-axis: `dim_date[month_year]` or `dim_date[date]` (Year/Month hierarchy)
     * Column values: `[Total Sales]`
     * Line values: `[Total Profit]`
4. **Category Breakdown**:
   * Add a **Donut Chart**:
     * Legend: `dim_products[category]`
     * Values: `[Total Sales]`
5. **Interactive Slicers**:
   * Slicer 1: `dim_date[year]` (Tile or Dropdown format: 2014, 2015, 2016, 2017)
   * Slicer 2: `dim_locations[region]` (Central, East, South, West)

---

## ⚠️ STEP 5: Build Page 2 — Product & Discount Deep Dive

Click the **`+`** at the bottom to add Page 2. Rename it to **"Product & Profitability"**:

1. **Sub-Category Profitability (Diverging Bar Chart)**:
   * Visual: **Clustered Bar Chart**
   * Y-axis: `dim_products[sub_category]`
   * X-axis: `[Total Profit]`
   * *Notice*: Copiers, Phones, Paper are at the top positive; Tables (-$17.7K) and Bookcases (-$3.5K) are negative!
   * *Formatting*: Data Colors $\rightarrow$ Conditional Formatting based on `[Total Profit]` (Green if $\ge 0$, Red if $< 0$).
2. **Scatter Plot (The Discount Cliff)**:
   * Visual: **Scatter Chart**
   * X-axis: `[Total Sales]`
   * Y-axis: `[Total Profit]`
   * Legend: `dim_products[category]`
   * Values / Tooltip: `dim_products[sub_category]`
   * Size: `Average Discount`
3. **Category Profit vs Sales Matrix**:
   * Visual: **Matrix**
   * Rows: `dim_products[category]` $\rightarrow$ `dim_products[sub_category]`
   * Values: `[Total Sales]`, `[Total Profit]`, `[Profit Margin %]`, `Average Discount`

---

## 🗺️ STEP 6: Build Page 3 — Regional & Customer Intelligence

Add Page 3 and rename to **"Regional Intelligence"**:

1. **Map Visual**:
   * Visual: **Filled Map** (or **Shape Map**)
   * Location: `dim_locations[state]`
   * Color saturation: `[Profit Margin %]` (Green for high margins like CA & NY; Red for Texas, Ohio, Pennsylvania).
2. **Regional Comparison**:
   * Visual: **Clustered Column Chart**
   * X-axis: `dim_locations[region]`
   * Y-axis: `[Total Sales]` and `[Total Profit]`
3. **Customer Segment Performance**:
   * Visual: **Donut Chart**
   * Legend: `dim_customers[segment]` (Consumer, Corporate, Home Office)
   * Values: `[Total Sales]`
4. **Top 10 Customers**:
   * Visual: **Table**
   * Columns: `dim_customers[customer_name]`, `dim_customers[segment]`, `[Total Sales]`, `[Total Profit]`, `[Total Orders]`.
   * Filters on visual: Top N $\rightarrow$ Top 10 by `[Total Sales]`.

---

## 💾 Save Your File
Save the file as:
`C:\Users\yslic\OneDrive\Desktop\Data Analytics Project 2\Sales_Performance_Dashboard.pbix`
