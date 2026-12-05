--sql პროექტი--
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
/* First part of the query: a CTE combining sales detail columns from Sales.SalesOrderDetail
   with order date information from Sales.SalesOrderHeader to build a clean base dataset
   for the rest of the analysis. */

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
/* Second part of the query: CostBase CTE retrieving product standard cost and effective
   date ranges (StartDate, EndDate) from Production.ProductCostHistory, joined with
   Production.Product to ensure product IDs align with the core product catalog. */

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
/* Main query: joins SalesBase and CostBase by ProductID and active cost date range,
   then aggregates revenue, average discount, quantity, and margin by year, quarter,
   and month to deliver the final business reporting table. */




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
