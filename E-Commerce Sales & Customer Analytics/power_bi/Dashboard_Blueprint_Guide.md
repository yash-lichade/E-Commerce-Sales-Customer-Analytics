# Power BI Dashboard Blueprint & UI Style Guide

## 1. Visual Design Philosophy & Palette
* **Theme**: Modern Executive Dark/Light Corporate
* **Primary Background**: Light Gray (`#F8FAFC`) / Card Background: Pure White (`#FFFFFF`)
* **Primary Accent (Navy)**: `#0F172A` (Headers, Navigation, Structure)
* **Secondary Brand (Royal Blue)**: `#2563EB` (Sales & Volume metrics)
* **Success Indicator (Emerald Green)**: `#10B981` (Profit, Positive Growth)
* **Warning Indicator (Amber)**: `#F59E0B` (Low margins, Moderate discounts)
* **Critical / Loss Indicator (Crimson Red)**: `#EF4444` (Loss-making items, Unprofitable states)
* **Typography**: Segoe UI / Segoe UI Semibold

---

## 2. Multi-Page Architecture

```
┌────────────────────────────────────────────────────────────────────────┐
│ PAGE 1: Executive KPI Overview (Macro Health, Trends & Seasonality)    │
├────────────────────────────────────────────────────────────────────────┤
│ PAGE 2: Product & Profitability Deep Dive (The Discount Cliff & Leakage)│
├────────────────────────────────────────────────────────────────────────┤
│ PAGE 3: Regional & Customer Intelligence (Territory & RFM Breakdown)   │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Page 1: Executive Overview
**Target Audience**: C-Suite, VP of Sales, Finance Directors  
**Goal**: Immediate pulse check on company revenue, net margin, and annual trajectory.

### Header & Global Slicers:
* **Top Navigation Bar**: Project Title, Company Logo placeholder, Last Refresh Timestamp.
* **Global Slicers**: Year Slicer (`2014`, `2015`, `2016`, `2017`), Region Dropdown (`All`, `Central`, `East`, `South`, `West`), Segment Filter buttons (`Consumer`, `Corporate`, `Home Office`).

### Row 1: High-Impact KPI Cards (New Card Visual)
1. **Total Sales**: `$2.30M` | Subtitle: `+20.4% YoY` (Green arrow)
2. **Total Profit**: `$286.4K` | Subtitle: `+14.2% YoY`
3. **Net Profit Margin**: `12.47%` | Sparkline: Trend across months
4. **Total Orders**: `5,009` | Average Order Value: `$458.61`
5. **Avg Lead Time**: `4.0 Days` | Benchmark: Standard Delivery SLA

### Row 2: Core Visuals
* **Left (60% width)**: **Monthly Sales vs Profit Combo Chart**
  * X-axis: Month-Year (continuous timeline)
  * Column: Total Sales (Soft Blue `#60A5FA`)
  * Line: Total Profit (Dark Slate `#1E293B`)
  * Secondary Line: Profit Margin %
* **Right (40% width)**: **Category Contribution Donut & Bar Chart**
  * Revenue breakdown: Technology (36.4%), Furniture (32.3%), Office Supplies (31.3%)
  * Profit contribution: Notice Technology & Office Supplies generate 93.6% of profits!

---

## 4. Page 2: Product & Profitability Deep Dive
**Target Audience**: Product Managers, Merchandising, Pricing Strategy Leads  
**Goal**: Uncover margin leakage, isolate loss-making product sub-categories, and expose the destructive impact of excessive discounts.

### Key Visuals:
1. **Scatter Plot: Sales vs Profit (with Discount as Bubble Size)**
   * X-axis: Total Sales
   * Y-axis: Total Profit (with a clear Zero Line dividing profit & loss)
   * Legend: Category
   * Tooltip: Sub-category, Avg Discount %, Quantity
   * *Highlight*: Tables and Bookcases plunging deep below zero.
2. **Sub-Category Profitability Diverging Bar Chart**
   * Green bars to the right (Copiers: +$55.6K, Phones: +$44.5K, Accessories: +$41.9K)
   * Red bars to the left (Tables: -$17.7K, Bookcases: -$3.5K, Supplies: -$1.2K)
3. **The "Discount Cliff" Matrix Table**
   * Rows: Discount Bins (`0%`, `1-20%`, `21-40%`, `41-60%`, `>60%`)
   * Columns: Orders, Revenue, Net Profit, Profit Margin %
   * Conditional formatting: Background color scale highlighting the collapse from +29.5% margin at 0% discount down to -122.6% at >60% discount.

---

## 5. Page 3: Regional & Customer Intelligence
**Target Audience**: Regional Sales Directors, Account Executives, Logistics  
**Goal**: Map territory profitability, pinpoint bleeding states, and analyze customer segment health.

### Key Visuals:
1. **Choropleth Filled Map of USA (or Shape Map)**
   * Fill color: Diverging Red-Yellow-Green based on `[Profit Margin %]`.
   * Clear visual impact: California (`+$76.4K`) and New York (`+$74.0K`) bright green; Texas (`-$25.7K`), Ohio (`-$17.0K`), Pennsylvania (`-$15.6K`) glowing red.
2. **Regional Decomposition Tree (AI Visual)**
   * Root: Total Profit ($286.4K) $\rightarrow$ Explain by Region $\rightarrow$ State $\rightarrow$ Sub-Category $\rightarrow$ Discount Tier.
3. **Customer Segment Performance Matrix**
   * Consumer vs Corporate vs Home Office spend, order frequency, and retention rate.
4. **Top 10 High-LTV Customers Table**
   * Customer Name, Segment, Orders, Lifetime Spend, Lifetime Profit, Loyalty Score.
