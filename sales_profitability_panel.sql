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
/*ეს არის კოდის პირველი ნაწილი, CTE რომელიც აერთიანებს ყველა იმ სვეტს, რომელიც გაყიდვების დეტალებისთვის გვჭირდებოდა, გამოყენებულია ორი ცხრილი, Sales.SalesOrderDetail
რომელშიც თავმოყრილი იყო ინფორმაცია გაყიდვების შესახებ და Sales.SalesOrderHeader რომელშიც მოცემული იყო ინფორმაცია თარიღების შესახებ, ანუ როდის შესრულდა ესათუის გაყიდვა, 
ამ ორი ცხრილის გადაბმით ჩვენ მივიღეთ ყველა ის ნედლი ინფორმაცია, რაც შემდგომ გვჭირდებოდა ამ პროექტისთვის*/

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
/*ეს არის კოდის მეორე ნაწილი, CTE რომელის ინფორმაციას გვაძლევს პროდუქტების თვითღირებულების შესახებ, სადაც გვაქვს ორი ცხრილი, ეს არის Production.ProductCostHistory
საიდანაც მოგვაქვს ინფორმაცია პროდუცტის თვითღირებულებაზე, იმაზე თუ როდის დაიწყო და შეწყვიტა კონკრეტულმა ფასმა მოქმედება, მეორე ცხრილი კი არის Production.Product,
მართალია ჩვენთვის საჭირო ყველა სვეტი Production.ProudctCostHistory დან მოგვაქვს მაგრამ ამ ცხრილზე გადაბმა საჭიროა იმაში დასარწმუნებლად, რომ ამ CTE ში მხოლოდ ისეთი
პროდუქტები მოხვდება რომლებიც რეალურად არის ჩვენს პროდუქტების სიაში*/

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
/*ეს კი არის კოდის მთავარი ნაწილი, იმ ორი CTE-ს გადაბმა რომელიც გაყიდვებისა და პროდუქტის თითღირებულების შესახებ გვაძლევდა მართალია საჭირო, მაგრამ მაინც ნედლ და
ბიზნესისთვის გამოუსადეგარ ინფორმაციას, ამ ნაწილში ჩვენ წლიურად, კვარტლურად და თვიურად ვითვლით შემოსავლების საერთო ჯამს, ფასდაკლებების საშუალოს, პროდუქტების
საერთო რაოდენობას და საერთო მოგებას SUM(sb.LineTotal - (cb.StandardCost * sb.OrderQty)) AS TotalMargin ამ ფორმულით, შემდეგ ამ ორ CTE-ს ვაბამთ ერთმანეთს 
ProductID-ით, ვაჯგუფებთ წლით, კვარტლით და თვით და ვიღებთ საბოლოო ცხრილს, რომელიც პროექტის ყველა შეკითხვას პასუხს სცემს, შესაბამისად აკმაყოფილებს
ბიზნესის მოთხოვნას*/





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