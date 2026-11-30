# AdventureWorks Cycles — Sales & Profitability Analysis (SQL)

## 📌 Business Goal
Evaluate revenue and margin seasonality, multi-year growth trends (May 2011 – June 2014), and the impact of discounting on profitability across **AdventureWorks Cycles** ($109.8M total revenue analysed across 38 monthly periods).

## 🛠️ Tech Stack & Data Sources
- **Database & Tool:** Microsoft SQL Server (`AdventureWorks`)
- **Tables Used:** `Sales.SalesOrderDetail`, `Sales.SalesOrderHeader`, `Production.ProductCostHistory`, `Production.Product`
- **SQL Techniques:** CTEs (`SalesBase`, `CostBase`), date-bounded `LEFT JOIN` (`StartDate` / `EndDate` validity window), aggregations, `RANK() OVER (PARTITION BY ...)`

## 🔍 Key Findings
- **Growth Trend:** Revenue grew +30.1% YoY from 2012 ($33.5M) to 2013 ($43.6M), and Jan–May 2014 reached $20.0M vs. $13.6M in Jan–May 2013 (+47.2%). Margin rate expanded from 9.0% (2012) and 9.6% (2013) to 17.2% in H1 2014.
- **Seasonality:** Revenue is mildly seasonal (H2/Q3 leading), whereas profitability has strong seasonality with **Q2 as the margin trough** (-69% to -73% vs. peak quarters) and Q4/year-end leading.
- **Profit Lever (Discounting):** Heavy discounting erodes margin even on high-revenue months — e.g., **April 2012** (4.71% avg discount) produced a -$349K margin loss, and **June 2013** ($5.08M revenue, 0.89% avg discount) yielded only $0.10M margin (2.0%), whereas **May 2014** ($5.37M revenue, 0.40% avg discount) delivered $0.79M margin (14.8% — ~8x higher).

## 💡 Key Recommendations
1. **Discount Governance:** Cap standard line discounts, require approval above ~2%, and model margin impact before launching promotions.
2. **Q2 / Spring Margin Protection:** Replace broad spring price cuts with targeted or bundled offers.
3. **Margin-First KPI Tracking:** Track monthly margin rate and margin rank alongside revenue, and evaluate campaigns on margin contribution rather than top-line sales alone.

## 📂 Repository Contents
- `sales_profitability_panel.sql` — Main analytical panel query
- `technical_documentation_and_audits.sql` — Technical documentation and data quality / negative margin audit queries
- `AdventureWorks_Sales_Profitability_Analysis.pdf` — Management presentation deck
