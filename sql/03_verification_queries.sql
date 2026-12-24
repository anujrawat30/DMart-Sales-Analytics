/* =========================================================
   DMART SALES ANALYTICS PROJECT
   FILE: 03_verification_queries.sql
   PURPOSE: Verify SQL objects, data loads and data quality
   ========================================================= */

USE DMartSalesDB;
GO

-- 1. Check database

SELECT DB_NAME() AS CurrentDatabase;
GO

-- 2. Check required tables and stored procedures

SELECT
    name,
    type_desc
FROM sys.objects
WHERE name IN
(
    'Sales',
    'SalesLoadControl',
    'sp_InsertSalesData',
    'sp_CompleteSalesLoad',
    'sp_GetSalesData',
    'sp_RegisterSalesLoad'
)
ORDER BY type_desc, name;
GO

-- 3. Check load history

SELECT
    LoadBatchID,
    FileName,
    RowsExpected,
    RowsInserted,
    LoadStatus,
    LoadStartTime,
    LoadEndTime,
    ErrorMessage
FROM dbo.SalesLoadControl
ORDER BY LoadBatchID DESC;
GO

-- 4. Compare expected rows with actual inserted rows

SELECT
    L.LoadBatchID,
    L.RowsExpected,
    L.RowsInserted,
    COUNT(S.SalesRowID) AS ActualSalesRows,
    L.LoadStatus
FROM dbo.SalesLoadControl AS L
LEFT JOIN dbo.Sales AS S
    ON L.LoadBatchID = S.LoadBatchID
GROUP BY
    L.LoadBatchID,
    L.RowsExpected,
    L.RowsInserted,
    L.LoadStatus
ORDER BY L.LoadBatchID DESC;
GO

-- 5. Overall sales summary

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT [Order ID]) AS UniqueOrders,
    COUNT(DISTINCT [Customer Name]) AS UniqueCustomers,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    SUM(Quantity) AS TotalQuantity,
    MIN([Order Date]) AS FirstOrderDate,
    MAX([Order Date]) AS LastOrderDate
FROM dbo.Sales;
GO

-- 6. Check missing values in important columns

SELECT
    SUM(CASE WHEN [Order ID] IS NULL THEN 1 ELSE 0 END)
        AS MissingOrderID,

    SUM(CASE WHEN [Order Date] IS NULL THEN 1 ELSE 0 END)
        AS MissingOrderDate,

    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END)
        AS MissingSales,

    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END)
        AS MissingProfit,

    SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END)
        AS MissingQuantity
FROM dbo.Sales;
GO

-- 7. Preview sales data

SELECT TOP 10 *
FROM dbo.Sales
ORDER BY SalesRowID;
GO

-- 8. Test Power BI retrieval procedure

EXEC dbo.sp_GetSalesData;
GO