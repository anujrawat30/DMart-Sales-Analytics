USE DMartSalesDB;
GO

/* =========================================================
   Q01 - Overall Business KPIs
   ========================================================= */

SELECT
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    SUM(Quantity) AS TotalQuantity,
    COUNT(DISTINCT [Order ID]) AS TotalTransactions,
    COUNT(DISTINCT [Customer Name]) AS UniqueCustomers,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPercentage
FROM dbo.Sales;


/* =========================================================
   Q02 - Average Order Value and Average Items per Order
   ========================================================= */

WITH OrderSummary AS
(
    SELECT
        [Order ID],
        SUM(Sales) AS OrderSales,
        SUM(Quantity) AS OrderQuantity
    FROM dbo.Sales
    GROUP BY [Order ID]
)
SELECT
    COUNT(*) AS TotalOrders,
    CAST(AVG(1.0 * OrderSales) AS DECIMAL(18,2))
        AS AverageOrderValue,
    CAST(AVG(1.0 * OrderQuantity) AS DECIMAL(18,2))
        AS AverageItemsPerOrder
FROM OrderSummary;


/* =========================================================
   Q03 - Month-on-Month and Year-on-Year Growth
   ========================================================= */

WITH MonthlySales AS
(
    SELECT
        YEAR([Order Date]) AS SalesYear,
        MONTH([Order Date]) AS SalesMonth,
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit
    FROM dbo.Sales
    GROUP BY
        YEAR([Order Date]),
        MONTH([Order Date])
),
Growth AS
(
    SELECT
        *,
        LAG(TotalSales, 1) OVER
        (
            ORDER BY SalesYear, SalesMonth
        ) AS PreviousMonthSales,

        LAG(TotalProfit, 1) OVER
        (
            ORDER BY SalesYear, SalesMonth
        ) AS PreviousMonthProfit,

        LAG(TotalSales, 12) OVER
        (
            ORDER BY SalesYear, SalesMonth
        ) AS PreviousYearSales,

        LAG(TotalProfit, 12) OVER
        (
            ORDER BY SalesYear, SalesMonth
        ) AS PreviousYearProfit
    FROM MonthlySales
)
SELECT
    SalesYear,
    SalesMonth,
    TotalSales,
    TotalProfit,

    CAST(
        100.0 * (TotalSales - PreviousMonthSales)
        / NULLIF(PreviousMonthSales, 0)
        AS DECIMAL(10,2)
    ) AS SalesMoMGrowthPct,

    CAST(
        100.0 * (TotalSales - PreviousYearSales)
        / NULLIF(PreviousYearSales, 0)
        AS DECIMAL(10,2)
    ) AS SalesYoYGrowthPct,

    CAST(
        100.0 * (TotalProfit - PreviousMonthProfit)
        / NULLIF(ABS(PreviousMonthProfit), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMoMChangePct,

    CAST(
        100.0 * (TotalProfit - PreviousYearProfit)
        / NULLIF(ABS(PreviousYearProfit), 0)
        AS DECIMAL(10,2)
    ) AS ProfitYoYChangePct

FROM Growth
ORDER BY SalesYear, SalesMonth;

/* =========================================================
   Q04 - Monthly and Quarterly Sales and Profit Trends
   ========================================================= */

SELECT
    YEAR([Order Date]) AS SalesYear,
    MONTH([Order Date]) AS MonthNumber,
    DATENAME(MONTH, MIN([Order Date])) AS MonthName,
    DATEPART(QUARTER, [Order Date]) AS QuarterNumber,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit
FROM dbo.Sales
GROUP BY
    YEAR([Order Date]),
    MONTH([Order Date]),
    DATEPART(QUARTER, [Order Date])
ORDER BY SalesYear, MonthNumber;


/* =========================================================
   Q05 - Peak and Weak Months / Quarters
   ========================================================= */

WITH MonthlyPerformance AS
(
    SELECT
        MONTH([Order Date]) AS MonthNumber,
        DATENAME(MONTH, MIN([Order Date])) AS MonthName,
        SUM(Sales) AS TotalSales
    FROM dbo.Sales
    GROUP BY MONTH([Order Date])
),
RankedMonths AS
(
    SELECT
        *,
        RANK() OVER (ORDER BY TotalSales DESC) AS PeakRank,
        RANK() OVER (ORDER BY TotalSales ASC) AS WeakRank
    FROM MonthlyPerformance
)
SELECT *
FROM RankedMonths
ORDER BY MonthNumber;


-- Quarterly performance

SELECT
    DATEPART(QUARTER, [Order Date]) AS QuarterNumber,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit
FROM dbo.Sales
GROUP BY DATEPART(QUARTER, [Order Date])
ORDER BY QuarterNumber;


/* =========================================================
   Q06 - Sales by Day of Week and Day of Month
   ========================================================= */

SELECT
    [Day of Week],
    DATEPART(WEEKDAY, [Order Date]) AS SQLWeekdayNumber,
    SUM(Sales) AS TotalSales,
    COUNT(DISTINCT [Order ID]) AS TotalOrders,
    SUM(Quantity) AS TotalQuantity
FROM dbo.Sales
GROUP BY
    [Day of Week],
    DATEPART(WEEKDAY, [Order Date])
ORDER BY TotalSales DESC;


-- Sales by day of month

SELECT
    DAY([Order Date]) AS DayOfMonth,
    SUM(Sales) AS TotalSales,
    COUNT(DISTINCT [Order ID]) AS TotalOrders
FROM dbo.Sales
GROUP BY DAY([Order Date])
ORDER BY DayOfMonth;


/* =========================================================
   Q07 - Periods Where Sales Rose but Profit Fell
   ========================================================= */

WITH MonthlyPerformance AS
(
    SELECT
        DATEFROMPARTS(
            YEAR([Order Date]),
            MONTH([Order Date]),
            1
        ) AS SalesMonth,
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit
    FROM dbo.Sales
    GROUP BY
        YEAR([Order Date]),
        MONTH([Order Date])
),
PreviousPerformance AS
(
    SELECT
        *,
        LAG(TotalSales) OVER
            (ORDER BY SalesMonth) AS PreviousSales,
        LAG(TotalProfit) OVER
            (ORDER BY SalesMonth) AS PreviousProfit
    FROM MonthlyPerformance
)
SELECT
    SalesMonth,
    PreviousSales,
    TotalSales,
    PreviousProfit,
    TotalProfit,
    TotalSales - PreviousSales AS SalesChange,
    TotalProfit - PreviousProfit AS ProfitChange
FROM PreviousPerformance
WHERE
    TotalSales > PreviousSales
    AND TotalProfit < PreviousProfit
ORDER BY SalesMonth;

/* =========================================================
   Q08 - Sales and Profit by Category and Sub-Category
   ========================================================= */

SELECT
    Category,
    [Sub-Category],
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    SUM(Quantity) AS TotalQuantity
FROM dbo.Sales
GROUP BY Category, [Sub-Category]
ORDER BY TotalSales DESC;


/* =========================================================
   Q09 - Products and Sub-Categories with Low or Negative Profit
   ========================================================= */

SELECT
    Category,
    [Sub-Category],
    [Product Name],
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct
FROM dbo.Sales
GROUP BY
    Category,
    [Sub-Category],
    [Product Name]
HAVING SUM(Sales) > 0
ORDER BY TotalProfit ASC;


/* =========================================================
   Q10 - Profit Margin by Category
   ========================================================= */

WITH CategoryMargin AS
(
    SELECT
        Category,
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit,
        CAST(
            100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
            AS DECIMAL(10,2)
        ) AS ProfitMarginPct
    FROM dbo.Sales
    GROUP BY Category
),
CompanyMargin AS
(
    SELECT
        CAST(
            100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
            AS DECIMAL(10,2)
        ) AS OverallProfitMarginPct
    FROM dbo.Sales
)
SELECT
    C.*,
    M.OverallProfitMarginPct,
    CASE
        WHEN C.ProfitMarginPct < M.OverallProfitMarginPct
            THEN 'Below Company Average'
        ELSE 'At or Above Company Average'
    END AS MarginComparison
FROM CategoryMargin AS C
CROSS JOIN CompanyMargin AS M
ORDER BY C.ProfitMarginPct DESC;


/* =========================================================
   Q11 - Top 10 and Bottom 10 Products by Sales and Profit
   ========================================================= */

WITH ProductPerformance AS
(
    SELECT
        [Product Name],
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit,
        SUM(Quantity) AS TotalQuantity
    FROM dbo.Sales
    GROUP BY [Product Name]
),
RankedProducts AS
(
    SELECT
        *,
        ROW_NUMBER() OVER
            (ORDER BY TotalSales DESC) AS SalesTopRank,
        ROW_NUMBER() OVER
            (ORDER BY TotalSales ASC) AS SalesBottomRank,
        ROW_NUMBER() OVER
            (ORDER BY TotalProfit DESC) AS ProfitTopRank,
        ROW_NUMBER() OVER
            (ORDER BY TotalProfit ASC) AS ProfitBottomRank
    FROM ProductPerformance
)
SELECT
    'Top 10 by Sales' AS RankingType,
    [Product Name],
    TotalSales,
    TotalProfit,
    TotalQuantity
FROM RankedProducts
WHERE SalesTopRank <= 10

UNION ALL

SELECT
    'Bottom 10 by Sales',
    [Product Name],
    TotalSales,
    TotalProfit,
    TotalQuantity
FROM RankedProducts
WHERE SalesBottomRank <= 10

UNION ALL

SELECT
    'Top 10 by Profit',
    [Product Name],
    TotalSales,
    TotalProfit,
    TotalQuantity
FROM RankedProducts
WHERE ProfitTopRank <= 10

UNION ALL

SELECT
    'Bottom 10 by Profit',
    [Product Name],
    TotalSales,
    TotalProfit,
    TotalQuantity
FROM RankedProducts
WHERE ProfitBottomRank <= 10

ORDER BY RankingType, TotalSales DESC;


/* =========================================================
   Q12 - Category Share of Sales and Change Over Time
   ========================================================= */

WITH CategoryMonthlySales AS
(
    SELECT
        Category,
        YEAR([Order Date]) AS SalesYear,
        MONTH([Order Date]) AS SalesMonth,
        SUM(Sales) AS CategorySales
    FROM dbo.Sales
    GROUP BY
        Category,
        YEAR([Order Date]),
        MONTH([Order Date])
),
MonthlyTotal AS
(
    SELECT
        SalesYear,
        SalesMonth,
        SUM(CategorySales) AS AllCategorySales
    FROM CategoryMonthlySales
    GROUP BY SalesYear, SalesMonth
)
SELECT
    C.Category,
    C.SalesYear,
    C.SalesMonth,
    C.CategorySales,
    T.AllCategorySales,
    CAST(
        100.0 * C.CategorySales
        / NULLIF(T.AllCategorySales, 0)
        AS DECIMAL(10,2)
    ) AS CategorySalesSharePct
FROM CategoryMonthlySales AS C
INNER JOIN MonthlyTotal AS T
    ON C.SalesYear = T.SalesYear
   AND C.SalesMonth = T.SalesMonth
ORDER BY C.SalesYear, C.SalesMonth, C.Category;

/* =========================================================
   Q13 - Sales and Profit by Country and Region
   ========================================================= */

SELECT
    Country,
    Region,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    SUM(Quantity) AS TotalQuantity,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct
FROM dbo.Sales
GROUP BY Country, Region
ORDER BY TotalSales DESC;


/* =========================================================
   Q14 - Regional and Country Growth Over Time
   ========================================================= */

WITH YearlyRegionSales AS
(
    SELECT
        Region,
        Country,
        YEAR([Order Date]) AS SalesYear,
        SUM(Sales) AS TotalSales
    FROM dbo.Sales
    GROUP BY
        Region,
        Country,
        YEAR([Order Date])
),
Growth AS
(
    SELECT
        *,
        LAG(TotalSales) OVER
        (
            PARTITION BY Region, Country
            ORDER BY SalesYear
        ) AS PreviousYearSales
    FROM YearlyRegionSales
)
SELECT
    Region,
    Country,
    SalesYear,
    TotalSales,
    PreviousYearSales,
    TotalSales - PreviousYearSales AS SalesChange,
    CAST(
        100.0 * (TotalSales - PreviousYearSales)
        / NULLIF(PreviousYearSales, 0)
        AS DECIMAL(10,2)
    ) AS SalesGrowthPct
FROM Growth
ORDER BY SalesGrowthPct DESC;


/* =========================================================
   Q15 - High Sales but Low or Negative Profit Regions
   ========================================================= */

SELECT
    Region,
    Country,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct
FROM dbo.Sales
GROUP BY Region, Country
HAVING SUM(Sales) > 0
ORDER BY ProfitMarginPct ASC;


/* =========================================================
   Q16 - Regional Share of Total Sales
   ========================================================= */

WITH RegionSales AS
(
    SELECT
        Region,
        SUM(Sales) AS TotalSales
    FROM dbo.Sales
    GROUP BY Region
)
SELECT
    Region,
    TotalSales,
    CAST(
        100.0 * TotalSales
        / NULLIF(SUM(TotalSales) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS RegionalSalesSharePct
FROM RegionSales
ORDER BY TotalSales DESC;


/* =========================================================
   Q17 - Region and Category Performance
   ========================================================= */

SELECT
    Region,
    Category,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct
FROM dbo.Sales
GROUP BY Region, Category
ORDER BY Region, TotalProfit DESC;

/* =========================================================
   Q18 - Sales and Profit by Customer Segment
   ========================================================= */

SELECT
    Segment,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    SUM(Quantity) AS TotalQuantity,
    COUNT(DISTINCT [Order ID]) AS TotalOrders,
    COUNT(DISTINCT [Customer Name]) AS UniqueCustomers
FROM dbo.Sales
GROUP BY Segment
ORDER BY TotalSales DESC;


/* =========================================================
   Q19 - Top 10 Customers by Sales and Profit
   ========================================================= */

WITH CustomerPerformance AS
(
    SELECT
        [Customer Name],
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit
    FROM dbo.Sales
    GROUP BY [Customer Name]
),
RankedCustomers AS
(
    SELECT
        *,
        ROW_NUMBER() OVER
            (ORDER BY TotalSales DESC) AS SalesRank,
        ROW_NUMBER() OVER
            (ORDER BY TotalProfit DESC) AS ProfitRank
    FROM CustomerPerformance
),
CompanySales AS
(
    SELECT SUM(Sales) AS AllSales
    FROM dbo.Sales
)
SELECT
    'Top 10 by Sales' AS RankingType,
    R.[Customer Name],
    R.TotalSales,
    R.TotalProfit,
    CAST(
        100.0 * R.TotalSales / NULLIF(C.AllSales, 0)
        AS DECIMAL(10,2)
    ) AS RevenueSharePct
FROM RankedCustomers AS R
CROSS JOIN CompanySales AS C
WHERE R.SalesRank <= 10

UNION ALL

SELECT
    'Top 10 by Profit',
    R.[Customer Name],
    R.TotalSales,
    R.TotalProfit,
    CAST(
        100.0 * R.TotalSales / NULLIF(C.AllSales, 0)
        AS DECIMAL(10,2)
    )
FROM RankedCustomers AS R
CROSS JOIN CompanySales AS C
WHERE R.ProfitRank <= 10

ORDER BY RankingType, TotalSales DESC;


/* =========================================================
   Q20 - Monthly Unique, New and Repeat Customers
   ========================================================= */

WITH CustomerFirstPurchase AS
(
    SELECT
        [Customer Name],
        MIN(DATEFROMPARTS(
            YEAR([Order Date]),
            MONTH([Order Date]),
            1
        )) AS FirstPurchaseMonth
    FROM dbo.Sales
    GROUP BY [Customer Name]
),
CustomerMonthlyActivity AS
(
    SELECT DISTINCT
        [Customer Name],
        DATEFROMPARTS(
            YEAR([Order Date]),
            MONTH([Order Date]),
            1
        ) AS PurchaseMonth
    FROM dbo.Sales
)
SELECT
    A.PurchaseMonth,
    COUNT(*) AS ActiveCustomers,
    SUM(
        CASE
            WHEN A.PurchaseMonth = F.FirstPurchaseMonth
                THEN 1 ELSE 0
        END
    ) AS NewCustomers,
    SUM(
        CASE
            WHEN A.PurchaseMonth > F.FirstPurchaseMonth
                THEN 1 ELSE 0
        END
    ) AS RepeatCustomers
FROM CustomerMonthlyActivity AS A
INNER JOIN CustomerFirstPurchase AS F
    ON A.[Customer Name] = F.[Customer Name]
GROUP BY A.PurchaseMonth
ORDER BY A.PurchaseMonth;


/* =========================================================
   Q21 - Average Sales per Customer and Purchase Frequency
   ========================================================= */

WITH CustomerSummary AS
(
    SELECT
        Segment,
        [Customer Name],
        SUM(Sales) AS CustomerSales,
        COUNT(DISTINCT [Order ID]) AS CustomerOrders
    FROM dbo.Sales
    GROUP BY Segment, [Customer Name]
)
SELECT
    Segment,
    COUNT(*) AS CustomerCount,
    CAST(
        AVG(1.0 * CustomerSales)
        AS DECIMAL(18,2)
    ) AS AverageSalesPerCustomer,
    CAST(
        AVG(1.0 * CustomerOrders)
        AS DECIMAL(18,2)
    ) AS AverageOrdersPerCustomer
FROM CustomerSummary
GROUP BY Segment
ORDER BY AverageSalesPerCustomer DESC;


/* =========================================================
   Q22 - Low-Value or Loss-Making Customers
   ========================================================= */

WITH CustomerSummary AS
(
    SELECT
        [Customer Name],
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit,
        COUNT(DISTINCT [Order ID]) AS TotalOrders
    FROM dbo.Sales
    GROUP BY [Customer Name]
),
CustomerAverage AS
(
    SELECT AVG(1.0 * TotalSales) AS AverageCustomerSales
    FROM CustomerSummary
)
SELECT
    C.[Customer Name],
    C.TotalSales,
    C.TotalProfit,
    C.TotalOrders,
    A.AverageCustomerSales,
    CASE
        WHEN C.TotalProfit < 0
            THEN 'Loss-Making Customer'
        WHEN C.TotalSales < A.AverageCustomerSales
            THEN 'Below Average Sales'
        ELSE 'Other'
    END AS CustomerClassification
FROM CustomerSummary AS C
CROSS JOIN CustomerAverage AS A
WHERE
    C.TotalProfit < 0
    OR C.TotalSales < A.AverageCustomerSales
ORDER BY C.TotalProfit ASC, C.TotalSales ASC;

/* =========================================================
   Q23 - Discount Impact on Sales, Quantity and Profit
   ========================================================= */

SELECT
    CASE
        WHEN Discount = 0 THEN '0%'
        WHEN Discount <= 0.10 THEN '0.01% - 10%'
        WHEN Discount <= 0.20 THEN '10.01% - 20%'
        WHEN Discount <= 0.30 THEN '20.01% - 30%'
        WHEN Discount <= 0.40 THEN '30.01% - 40%'
        ELSE 'Above 40%'
    END AS DiscountBand,
    COUNT(*) AS SalesLines,
    COUNT(DISTINCT [Order ID]) AS TotalOrders,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    SUM(Quantity) AS TotalQuantity,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct
FROM dbo.Sales
GROUP BY
    CASE
        WHEN Discount = 0 THEN '0%'
        WHEN Discount <= 0.10 THEN '0.01% - 10%'
        WHEN Discount <= 0.20 THEN '10.01% - 20%'
        WHEN Discount <= 0.30 THEN '20.01% - 30%'
        WHEN Discount <= 0.40 THEN '30.01% - 40%'
        ELSE 'Above 40%'
    END
ORDER BY MIN(Discount);


/* =========================================================
   Q24 - Order Distribution and Profitability by Ship Mode
   ========================================================= */

SELECT
    [Ship Mode],
    COUNT(DISTINCT [Order ID]) AS TotalOrders,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    SUM(Quantity) AS TotalQuantity,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct
FROM dbo.Sales
GROUP BY [Ship Mode]
ORDER BY TotalOrders DESC;


   /* =========================================================
   Q25 - SQL Data Quality Checks
   ========================================================= */

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE WHEN [Order ID] IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderID,

    SUM(CASE WHEN [Order Date] IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderDate,

    SUM(CASE WHEN [Customer Name] IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomer,

    SUM(CASE WHEN Sales IS NULL
        THEN 1 ELSE 0 END) AS MissingSales,

    SUM(CASE WHEN Profit IS NULL
        THEN 1 ELSE 0 END) AS MissingProfit,

    SUM(CASE WHEN Quantity IS NULL
        THEN 1 ELSE 0 END) AS MissingQuantity,

    SUM(CASE WHEN Discount < 0 OR Discount > 1
        THEN 1 ELSE 0 END) AS InvalidDiscount,

    SUM(CASE WHEN Quantity <= 0
        THEN 1 ELSE 0 END) AS InvalidQuantity

FROM dbo.Sales;


/* =========================================================
   Q25 - Exact Duplicate Business Records
   ========================================================= */

SELECT
    [Order ID],
    [Order Date],
    [Customer Name],
    [Product Name],
    Sales,
    Profit,
    Quantity,
    COUNT(*) AS DuplicateCount
FROM dbo.Sales
GROUP BY
    [Order ID],
    [Order Date],
    [Customer Name],
    [Product Name],
    Sales,
    Profit,
    Quantity
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;


/* =========================================================
   Q26 - Duplicate File Load Prevention
   ========================================================= */

SELECT
    FileHash,
    COUNT(*) AS NumberOfRegistrations,
    MIN(LoadStartTime) AS FirstLoadTime,
    MAX(LoadStartTime) AS LatestLoadTime
FROM dbo.SalesLoadControl
GROUP BY FileHash
HAVING COUNT(*) > 1;


/* Review the file registration history */

SELECT
    LoadBatchID,
    FileName,
    FileHash,
    RowsExpected,
    RowsInserted,
    LoadStatus,
    LoadStartTime,
    LoadEndTime
FROM dbo.SalesLoadControl
ORDER BY LoadStartTime DESC;


/* =========================================================
   Q27 - Daily Load Monitoring
   ========================================================= */

SELECT
    CAST(LoadStartTime AS DATE) AS LoadDate,
    COUNT(*) AS TotalLoadAttempts,
    SUM(CASE WHEN LoadStatus = 'SUCCESS'
        THEN 1 ELSE 0 END) AS SuccessfulLoads,
    SUM(CASE WHEN LoadStatus = 'FAILED'
        THEN 1 ELSE 0 END) AS FailedLoads,
    SUM(CASE WHEN LoadStatus = 'PROCESSING'
        THEN 1 ELSE 0 END) AS ProcessingLoads,
    SUM(RowsInserted) AS TotalRowsInserted,
    SUM(RowsExpected) AS TotalRowsExpected
FROM dbo.SalesLoadControl
GROUP BY CAST(LoadStartTime AS DATE)
ORDER BY LoadDate DESC;

/* =========================================================
   Q28 - Three Areas for Potential Profit Improvement
   ========================================================= */

-- Product opportunities

SELECT TOP 10
    'Product' AS AnalysisLevel,
    [Product Name] AS ItemName,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct
FROM dbo.Sales
GROUP BY [Product Name]
HAVING SUM(Sales) > 0
ORDER BY TotalProfit ASC;


-- Region opportunities

SELECT TOP 10
    'Region' AS AnalysisLevel,
    Region AS ItemName,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct
FROM dbo.Sales
GROUP BY Region
HAVING SUM(Sales) > 0
ORDER BY TotalProfit ASC;


-- Discount opportunities

SELECT
    Discount,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    SUM(Quantity) AS TotalQuantity,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct
FROM dbo.Sales
GROUP BY Discount
ORDER BY Discount;


/* =========================================================
   Q29 - Where to Invest More or Cut Back
   ========================================================= */

SELECT
    Category,
    Region,
    Segment,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct,
    CASE
        WHEN SUM(Sales) > 0 AND SUM(Profit) > 0
            THEN 'Positive Profit'
        WHEN SUM(Sales) > 0 AND SUM(Profit) <= 0
            THEN 'Review / Improve'
        ELSE 'Insufficient Sales'
    END AS InvestmentSignal
FROM dbo.Sales
GROUP BY Category, Region, Segment
ORDER BY TotalProfit DESC;


/* =========================================================
   Q30 - Hypothetical Profit Recovery from Loss-Making Products
   ========================================================= */

-- Scenario: What if negative product-level profit
-- were brought up to zero, with sales unchanged?
-- This is a hypothetical ceiling, not a forecast.

WITH ProductProfit AS
(
    SELECT
        [Product Name],
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS CurrentProfit
    FROM dbo.Sales
    GROUP BY [Product Name]
)
SELECT
    [Product Name],
    TotalSales,
    CurrentProfit,
    CASE
        WHEN CurrentProfit < 0 THEN ABS(CurrentProfit)
        ELSE 0
    END AS HypotheticalProfitRecovery,
    CASE
        WHEN CurrentProfit < 0 THEN 0
        ELSE CurrentProfit
    END AS ScenarioProfit
FROM ProductProfit
ORDER BY HypotheticalProfitRecovery DESC;


-- Scenario by region

WITH RegionProfit AS
(
    SELECT
        Region,
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS CurrentProfit
    FROM dbo.Sales
    GROUP BY Region
)
SELECT
    Region,
    TotalSales,
    CurrentProfit,
    CASE
        WHEN CurrentProfit < 0 THEN ABS(CurrentProfit)
        ELSE 0
    END AS HypotheticalProfitRecovery,
    CASE
        WHEN CurrentProfit < 0 THEN 0
        ELSE CurrentProfit
    END AS ScenarioProfit
FROM RegionProfit
ORDER BY HypotheticalProfitRecovery DESC;