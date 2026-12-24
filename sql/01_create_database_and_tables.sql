/* =========================================================
   DMART SALES ANALYTICS PROJECT
   FILE: 01_create_database_and_tables.sql
   PURPOSE: Create database and required tables
   ========================================================= */

-- 1. Create database if it does not already exist

IF DB_ID('DMartSalesDB') IS NULL
BEGIN
    CREATE DATABASE DMartSalesDB;
END;
GO

USE DMartSalesDB;
GO

-- 2. Create load-control table

IF OBJECT_ID('dbo.SalesLoadControl', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.SalesLoadControl
    (
        LoadBatchID INT IDENTITY(1,1) PRIMARY KEY,

        FileName NVARCHAR(260) NOT NULL,

        FileHash CHAR(64) NOT NULL UNIQUE,

        LoadStartTime DATETIME2 NOT NULL
            DEFAULT SYSDATETIME(),

        LoadEndTime DATETIME2 NULL,

        RowsExpected INT NOT NULL,

        RowsInserted INT NOT NULL DEFAULT 0,

        LoadStatus NVARCHAR(20) NOT NULL
            DEFAULT 'PROCESSING',

        ErrorMessage NVARCHAR(2000) NULL,

        CONSTRAINT CK_SalesLoadControl_Status
            CHECK (LoadStatus IN
            ('PROCESSING', 'SUCCESS', 'FAILED')),

        CONSTRAINT CK_SalesLoadControl_Rows
            CHECK (RowsExpected >= 0 AND RowsInserted >= 0)
    );
END;
GO

-- 3. Create sales table

IF OBJECT_ID('dbo.Sales', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Sales
    (
        SalesRowID BIGINT IDENTITY(1,1) PRIMARY KEY,

        LoadBatchID INT NOT NULL,

        [Order ID] NVARCHAR(50) NOT NULL,

        [Order Date] DATE NOT NULL,

        [Customer Name] NVARCHAR(150),

        Country NVARCHAR(100),

        State NVARCHAR(100),

        City NVARCHAR(100),

        Region NVARCHAR(50),

        Segment NVARCHAR(50),

        [Ship Mode] NVARCHAR(50),

        Category NVARCHAR(100),

        [Sub-Category] NVARCHAR(100),

        [Product Name] NVARCHAR(500),

        Discount DECIMAL(9,4),

        Sales BIGINT,

        Profit BIGINT,

        Quantity INT,

        [Feedback?] BIT,

        Year SMALLINT,

        [Month Number] TINYINT,

        [Month Name] NVARCHAR(20),

        Quarter NVARCHAR(2),

        [Day of Week] NVARCHAR(20),

        [Profit Margin %] DECIMAL(18,6) NULL,

        [Revenue per Unit] DECIMAL(18,6) NULL,

        CONSTRAINT FK_Sales_LoadBatch
            FOREIGN KEY (LoadBatchID)
            REFERENCES dbo.SalesLoadControl(LoadBatchID),

        CONSTRAINT CK_Sales_Discount
            CHECK (Discount >= 0 AND Discount <= 1),

        CONSTRAINT CK_Sales_Quantity
            CHECK (Quantity > 0),

        CONSTRAINT CK_Sales_Month
            CHECK ([Month Number] BETWEEN 1 AND 12)
    );
END;
GO

-- 4. Confirm database and tables

SELECT DB_NAME() AS CurrentDatabase;
GO

SELECT name, type_desc
FROM sys.objects
WHERE name IN ('Sales', 'SalesLoadControl');
GO