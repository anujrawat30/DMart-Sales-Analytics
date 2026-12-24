/* =========================================================
   DMART SALES ANALYTICS PROJECT
   FILE: 02_create_stored_procedures.sql
   PURPOSE: Stored procedures for data loading and retrieval
   ========================================================= */

USE DMartSalesDB;
GO

-- PROCEDURE 1: Insert one sales record

CREATE OR ALTER PROCEDURE dbo.sp_InsertSalesData
    @LoadBatchID INT,
    @OrderID NVARCHAR(50),
    @OrderDate DATE,
    @CustomerName NVARCHAR(150),
    @Country NVARCHAR(100),
    @State NVARCHAR(100),
    @City NVARCHAR(100),
    @Region NVARCHAR(50),
    @Segment NVARCHAR(50),
    @ShipMode NVARCHAR(50),
    @Category NVARCHAR(100),
    @SubCategory NVARCHAR(100),
    @ProductName NVARCHAR(500),
    @Discount DECIMAL(9,4),
    @Sales BIGINT,
    @Profit BIGINT,
    @Quantity INT,
    @Feedback BIT,
    @Year SMALLINT,
    @MonthNumber TINYINT,
    @MonthName NVARCHAR(20),
    @Quarter NVARCHAR(2),
    @DayOfWeek NVARCHAR(20),
    @ProfitMargin DECIMAL(18,6),
    @RevenuePerUnit DECIMAL(18,6)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.SalesLoadControl
        WHERE LoadBatchID = @LoadBatchID
          AND LoadStatus = 'PROCESSING'
    )
    BEGIN
        THROW 50001,
        'Invalid or inactive LoadBatchID.', 1;
    END;

    INSERT INTO dbo.Sales
    (
        LoadBatchID,
        [Order ID],
        [Order Date],
        [Customer Name],
        Country,
        State,
        City,
        Region,
        Segment,
        [Ship Mode],
        Category,
        [Sub-Category],
        [Product Name],
        Discount,
        Sales,
        Profit,
        Quantity,
        [Feedback?],
        Year,
        [Month Number],
        [Month Name],
        Quarter,
        [Day of Week],
        [Profit Margin %],
        [Revenue per Unit]
    )
    VALUES
    (
        @LoadBatchID,
        @OrderID,
        @OrderDate,
        @CustomerName,
        @Country,
        @State,
        @City,
        @Region,
        @Segment,
        @ShipMode,
        @Category,
        @SubCategory,
        @ProductName,
        @Discount,
        @Sales,
        @Profit,
        @Quantity,
        @Feedback,
        @Year,
        @MonthNumber,
        @MonthName,
        @Quarter,
        @DayOfWeek,
        @ProfitMargin,
        @RevenuePerUnit
    );
END;
GO


-- PROCEDURE 2: Complete or fail a data load

CREATE OR ALTER PROCEDURE dbo.sp_CompleteSalesLoad
    @LoadBatchID INT,
    @RowsInserted INT,
    @LoadStatus NVARCHAR(20),
    @ErrorMessage NVARCHAR(2000) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @LoadStatus NOT IN ('SUCCESS', 'FAILED')
    BEGIN
        THROW 50002, 'Invalid load status.', 1;
    END;

    UPDATE dbo.SalesLoadControl
    SET
        RowsInserted = @RowsInserted,
        LoadStatus = @LoadStatus,
        ErrorMessage = @ErrorMessage,
        LoadEndTime = SYSDATETIME()
    WHERE LoadBatchID = @LoadBatchID;

    IF @@ROWCOUNT = 0
    BEGIN
        THROW 50003, 'LoadBatchID not found.', 1;
    END;
END;
GO

-- PROCEDURE 3: Retrieve sales data for Power BI

CREATE OR ALTER PROCEDURE dbo.sp_GetSalesData
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        SalesRowID,
        [Order ID],
        [Order Date],
        [Customer Name],
        Country,
        State,
        City,
        Region,
        Segment,
        [Ship Mode],
        Category,
        [Sub-Category],
        [Product Name],
        Discount,
        Sales,
        Profit,
        Quantity,
        [Feedback?],
        Year,
        [Month Number],
        [Month Name],
        Quarter,
        [Day of Week],
        [Profit Margin %],
        [Revenue per Unit]
    FROM dbo.Sales;
END;
GO