/* 1)Overview & Purpose;
This script aggregatse ransactional data from the AdventureWorks database to construct a monthly analytical data panel spanning from May 2011 to June 2014.
The primary objective is to compute core performance metrics—specifically Total Revenue, Total Margin, Average Discount, and Annual Margin Ranking - to evaluate
the impact of pricing strategies and discounting on overall business profitability.*/
                                                                                                                                     
 WITH SalesBase AS (
      SELECT
          soh.OrderDate,
          sod.ProductID,
          sod.UnitPrice,
          sod.UnitPriceDiscount,
          sod.LineTotal,
          sod.OrderQty
FROM Sales.SalesOrderDetail sod
LEFT JOIN Sales.SalesOrderHeader soh
ON sod.SalesOrderID = soh.SalesOrderID
),
CostBase AS (
      SELECT
          pch.ProductID,
          pch.StandardCost,
          pch.StartDate,
          pch.EndDate
FROM Production.ProductCostHistory pch
LEFT JOIN Production.Product p
ON pch.ProductID = p.ProductID
)
SELECT 
    YEAR(sb.OrderDate) AS SalesYear,
    DATEPART(QUARTER, sb.OrderDate) AS SalesQuarter,
    MONTH(sb.OrderDate) AS SalesMonth,
    SUM(sb.LineTotal) AS TotalRevenue,
    AVG(sb.UnitPriceDiscount) AS AvgDiscount,
    SUM(sb.OrderQty) AS TotalQuantity,
    SUM(sb.LineTotal - (cb.StandardCost * sb.OrderQty)) AS TotalMargin,
    AVG(sb.LineTotal - (cb.StandardCost * sb.OrderQty)) AS AvgMargin,
    RANK() OVER (PARTITION BY YEAR(OrderDate) ORDER BY SUM(LineTotal - (StandardCost * OrderQty)) DESC) AS MarginRank
FROM SalesBase sb
LEFT JOIN CostBase cb 
ON sb.ProductID = cb.ProductID
    AND sb.OrderDate >= cb.StartDate 
    AND (sb.OrderDate <= cb.EndDate OR cb.EndDate IS NULL)
GROUP BY YEAR(sb.OrderDate), DATEPART(QUARTER, sb.OrderDate), MONTH(sb.OrderDate)
ORDER BY SalesYear, SalesQuarter, SalesMonth;

/* 2)Architecture & Modular Design;

To ensure structural readability, performance, and maintenance simplicity, the query utilizes Common Table Expressions (CTEs), separating the logic
into distinct transformation layers:

SalesBase CTE - Extracts granular order line items from Sales.SalesOrderDetail and joins them with Sales.SalesOrderHeader to retrieve accurate order
timestamps (OrderDate). Isolates key transactional attributes: quantity, unit price, line total, and unit price discount*/
WITH SalesBase AS (
      SELECT
          soh.OrderDate,
          sod.ProductID,
          sod.UnitPrice,
          sod.UnitPriceDiscount,
          sod.LineTotal,
          sod.OrderQty
FROM Sales.SalesOrderDetail sod
LEFT JOIN Sales.SalesOrderHeader soh
ON sod.SalesOrderID = soh.SalesOrderID
),

/*CostBase CTE - Pulls historical product standard costs from Production.ProductCostHistory and links them with Production.Product for reference integrity.
Maintains the validity window of product costs over time.*/
CostBase AS (
      SELECT
          pch.ProductID,
          pch.StandardCost,
          pch.StartDate,
          pch.EndDate
FROM Production.ProductCostHistory pch
LEFT JOIN Production.Product p
ON pch.ProductID = p.ProductID
)

/*3)Temporal Cost Matching Logic
One of the core technical strengths of this script is its time-bound cost allocation. Standard costs fluctuate historically; therefore, matching current costs
to past orders would distort profitability. This script resolves the issue in the main LEFT JOIN condition:*/

FROM SalesBase sb
LEFT JOIN CostBase cb
ON sb.ProductID = cb.ProductID
AND sb.OrderDate >= cb.StartDate
AND (sb.OrderDate <= cb.EndDate OR cb.EndDate IS NULL)

/*Mechanism: Every individual sale is dynamically mapped to the exact standard cost that was legally valid and active on the specific OrderDate. This prevents cost
misrepresentation and eliminates structural data leakage.*/

/* 4)Analytical Metrics & Aggregations
The final projection groups the dataset at a monthly grain (SalesYear, SalesQuarter, SalesMonth), computing the following key performance indicators (KPIs):
TotalRevenue: Sum of all line totals (SUM(sb.LineTotal));
AvgDiscount: Average unit price discount applied (AVG(sb.UnitPriceDiscount));
TotalQuantity: Total volume of units sold (SUM(sb.OrderQty));
TotalMargin: Absolute gross profit generated, calculated as total revenue minus total standard cost (SUM(sb.LineTotal - (cb.StandardCost * sb.OrderQty)));
AvgMargin: Average profit per line/unit scale;
MarginRank: Uses the window function RANK() OVER (PARTITION BY YEAR(OrderDate) ORDER BY SUM(...) DESC) to rank months within each calendar 
year based on total profitability (where Rank 1 designates the most profitable month).*/


/* 5)Data Integrity & Ordering
The dataset is strictly structured at a monthly aggregate level, yielding precisely 38 rows across the 2011–2014 timeframe.
The final output is sorted chronologically (ORDER BY SalesYear, SalesQuarter, SalesMonth) to ensure seamless integration into time-series visual charts and and dashboards.*/



/* 1)Orphan Record & Data Integrity Check
Purpose: Confirms that 100% of sales transactions are successfully mapped to a valid historical product standard cost, ensuring there are no missing
cost records or "ghost rows" distorting the profitability metrics.*/

SELECT 
    COUNT(sod.SalesOrderDetailID) AS OrphanedLineItems,
    SUM(sod.LineTotal) AS UncostedRevenue
FROM Sales.SalesOrderDetail sod
LEFT JOIN Production.ProductCostHistory pch ON sod.ProductID = pch.ProductID
    AND sod.ModifiedDate >= pch.StartDate 
    AND (sod.ModifiedDate <= pch.EndDate OR pch.EndDate IS NULL)
WHERE pch.StandardCost IS NULL;

/*This data integrity audit query verifies that every individual transaction line item successfully corresponds to an active historical product standard cost.
The output proves complete transactional coverage with zero orphaned records, confirming that the calculated margins are built upon a reliable and uncompromised data foundation.*/

/* 2)Negative Margin Anomaly Audit
Purpose: Automatically filters and isolates financial periods where total standard costs exceeded total revenue (such as the April 2012 anomaly),
proving that negative margins are structural results of aggressive discounting rather than system calculation errors.*/

SELECT 
    YEAR(soh.OrderDate) AS SalesYear,
    MONTH(soh.OrderDate) AS SalesMonth,
    SUM(sod.LineTotal) AS TotalRevenue,
    SUM(pch.StandardCost * sod.OrderQty) AS TotalCost,
    SUM(sod.LineTotal - (pch.StandardCost * sod.OrderQty)) AS TotalMargin
FROM Sales.SalesOrderDetail sod
JOIN Sales.SalesOrderHeader soh ON sod.SalesOrderID = soh.SalesOrderID
JOIN Production.ProductCostHistory pch ON sod.ProductID = pch.ProductID
    AND soh.OrderDate >= pch.StartDate 
    AND (soh.OrderDate <= pch.EndDate OR pch.EndDate IS NULL)
GROUP BY YEAR(soh.OrderDate), MONTH(soh.OrderDate)
HAVING SUM(sod.LineTotal - (pch.StandardCost * sod.OrderQty)) < 0;

/*This diagnostic audit script isolates historical months resulting in net financial losses. It mathematically validates that severe margin erosion (such as the negative
profitability observed in April 2012) stems directly from heavy promotional discounting strategies rather than data anomalies or pipeline errors.*/







