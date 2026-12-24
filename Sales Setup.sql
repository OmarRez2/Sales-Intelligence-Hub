/*
Sales Setup.sql
Creates the table and the four views that "Sales Analysis.sql" reads.
Run this first. Needs SQL Server 2016 SP1 or later. It never drops anything.

Load the data, after running this file once:
  1. In SSMS, right-click the SalesIntelligence database, then Tasks > Import Data.
     Import the sheet "Clean Data" from "Clean Sales data.xlsx" into a new table
     named dbo.SalesImport.
  2. Run the INSERT below once. Columns are renamed to match the table.
     Postal Code is a number in Excel, so leading zeros are added back.
     SalesRowID, EffectiveUnitSellingPrice, ProfitMarginRatio and ProductKey
     are filled by SQL Server.

INSERT INTO dbo.SalesData
(
    OrderID, SourceYear, SourceMonth, OrderDate, ShipDate, ShipMode,
    CustomerID, CustomerName, ClientSegment, CountryName, StateName,
    PostalCode, RegionName, ProductID, ProductCategory, SubCategory,
    ProductName, SourceSalesPrice, Quantity, SourceDiscount,
    TotalSalesAmount, UnitPurchasingPrice, TotalPurchasingAmount,
    NetProfit, SourceProfitMarginPct, ShipDurationDays,
    SalesPerformanceCategory
)
SELECT
    [Order ID], [Year], [Month], [Order Date], [Ship Date], [Ship Mode],
    [Customer ID], [Customer Name], [Client Segment], [Country], [State],
    RIGHT('00000' + CONVERT(varchar(10), CONVERT(int, [Postal Code])), 5),
    [Region], [Product ID], [Product Category], [Sub-Category],
    [Product Name], [Sales Price], [Quantity], [Discount],
    [Total Sales Amount], [Purchasing Price], [Total Purchasing Amounts],
    [Net Profit], [Profit Margin (%)], [Ship Duration (Days)],
    [Sales Performance Category]
FROM dbo.SalesImport;
*/

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF DB_ID(N'SalesIntelligence') IS NULL
    CREATE DATABASE SalesIntelligence;
GO

USE SalesIntelligence;
GO

IF OBJECT_ID(N'dbo.SalesData', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.SalesData
    (
        SalesRowID                int IDENTITY(1,1) NOT NULL,
        OrderID                   nvarchar(20)   NOT NULL,
        SourceYear                smallint       NOT NULL,
        SourceMonth               nvarchar(12)   NOT NULL,
        OrderDate                 date           NOT NULL,
        ShipDate                  date           NOT NULL,
        ShipMode                  nvarchar(30)   NOT NULL,
        CustomerID                nvarchar(20)   NOT NULL,
        CustomerName              nvarchar(150)  NOT NULL,
        ClientSegment             nvarchar(50)   NOT NULL,
        CountryName               nvarchar(100)  NOT NULL,
        StateName                 nvarchar(100)  NOT NULL,
        PostalCode                char(5)        NOT NULL,
        RegionName                nvarchar(20)   NOT NULL,
        ProductID                 nvarchar(30)   NOT NULL,
        ProductCategory           nvarchar(50)   NOT NULL,
        SubCategory               nvarchar(50)   NOT NULL,
        ProductName               nvarchar(500)  NOT NULL,
        SourceSalesPrice          decimal(19,6)  NOT NULL,
        Quantity                  smallint       NOT NULL,
        SourceDiscount            decimal(9,4)   NOT NULL,
        TotalSalesAmount          decimal(19,6)  NOT NULL,
        UnitPurchasingPrice       decimal(19,6)  NOT NULL,
        TotalPurchasingAmount     decimal(19,6)  NOT NULL,
        NetProfit                 decimal(19,6)  NOT NULL,
        SourceProfitMarginPct     decimal(19,10) NOT NULL,
        ShipDurationDays          smallint       NOT NULL,
        SalesPerformanceCategory  nvarchar(50)   NOT NULL,
        EffectiveUnitSellingPrice AS (CONVERT(decimal(19,6), TotalSalesAmount / NULLIF(Quantity, 0))) PERSISTED,
        ProfitMarginRatio         AS (CONVERT(decimal(19,10), NetProfit / NULLIF(TotalSalesAmount, 0))) PERSISTED,
        ProductKey                AS (CONVERT(nvarchar(535), (ProductID + N' | ') + ProductName)) PERSISTED,
        CONSTRAINT PK_SalesData PRIMARY KEY CLUSTERED (SalesRowID),
        CONSTRAINT CK_SalesData_Quantity CHECK (Quantity > 0),
        CONSTRAINT CK_SalesData_ShipDates CHECK (ShipDate >= OrderDate),
        CONSTRAINT CK_SalesData_Amounts CHECK (TotalSalesAmount >= 0 AND TotalPurchasingAmount >= 0)
    );

    CREATE INDEX IX_SalesData_OrderDate  ON dbo.SalesData (OrderDate);
    CREATE INDEX IX_SalesData_CustomerID ON dbo.SalesData (CustomerID);
    CREATE INDEX IX_SalesData_ProductID  ON dbo.SalesData (ProductID);
    CREATE INDEX IX_SalesData_RegionName ON dbo.SalesData (RegionName);
END;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_Summary
AS
WITH OrderShipping AS
(
    SELECT OrderID, MAX(ShipDurationDays) AS ShippingDays
    FROM dbo.SalesData
    GROUP BY OrderID
),
ShippingKPI AS
(
    SELECT
        CAST(AVG(CAST(ShippingDays AS decimal(19,6))) AS decimal(19,6))
            AS OrderWeightedAvgShipDays
    FROM OrderShipping
)
SELECT
    COUNT_BIG(*) AS LineRows,
    COUNT(DISTINCT s.OrderID) AS TotalOrders,
    COUNT(DISTINCT s.CustomerID) AS TotalCustomers,
    COUNT(DISTINCT s.ProductID) AS ProductIDs,
    COUNT(DISTINCT s.ProductKey) AS ProductEntities,
    COUNT(DISTINCT s.StateName) AS StatesCovered,
    SUM(s.Quantity) AS TotalUnits,
    CAST(SUM(s.TotalSalesAmount) AS decimal(19,6)) AS TotalSales,
    CAST(SUM(s.NetProfit) AS decimal(19,6)) AS NetProfit,
    CAST(
        CAST(SUM(s.NetProfit) AS float)
        / NULLIF(CAST(SUM(s.TotalSalesAmount) AS float), 0.0)
        AS decimal(19,10)
    ) AS ProfitMarginRatio,
    CAST(
        CAST(SUM(s.TotalSalesAmount) AS float)
        / NULLIF(COUNT(DISTINCT s.OrderID), 0)
        AS decimal(19,6)
    ) AS AverageOrderValue,
    CAST(
        CAST(SUM(s.TotalSalesAmount) AS float)
        / NULLIF(SUM(s.Quantity), 0)
        AS decimal(19,6)
    ) AS WeightedUnitSellingPrice,
    MAX(k.OrderWeightedAvgShipDays) AS OrderWeightedAvgShipDays,
    MIN(s.OrderDate) AS MinOrderDate,
    MAX(s.OrderDate) AS MaxOrderDate
FROM dbo.SalesData AS s
CROSS JOIN ShippingKPI AS k;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_Annual
AS
WITH Annual AS
(
    SELECT
        YEAR(OrderDate) AS OrderYear,
        COUNT(DISTINCT OrderID) AS Orders,
        SUM(TotalSalesAmount) AS Sales,
        SUM(NetProfit) AS Profit
    FROM dbo.SalesData
    GROUP BY YEAR(OrderDate)
),
AnnualWithPriorYear AS
(
    SELECT
        OrderYear,
        Orders,
        Sales,
        Profit,
        LAG(Sales) OVER (ORDER BY OrderYear) AS SalesLY,
        LAG(Profit) OVER (ORDER BY OrderYear) AS ProfitLY
    FROM Annual
)
SELECT
    OrderYear,
    Orders,
    CAST(Sales AS decimal(19,6)) AS Sales,
    CAST(Profit AS decimal(19,6)) AS Profit,
    CAST(CAST(Profit AS float) / NULLIF(CAST(Sales AS float), 0.0) AS decimal(19,10)) AS ProfitMarginRatio,
    CAST(CAST(Sales AS float) / NULLIF(Orders, 0) AS decimal(19,6)) AS AverageOrderValue,
    CAST(SalesLY AS decimal(19,6)) AS SalesLY,
    CAST((Sales - SalesLY) AS decimal(19,6)) AS SalesYoY,
    CAST(
        CAST(Sales - SalesLY AS float)
        / NULLIF(CAST(SalesLY AS float), 0.0)
        AS decimal(19,10)
    ) AS SalesYoYPct,
    CAST(ProfitLY AS decimal(19,6)) AS ProfitLY,
    CAST((Profit - ProfitLY) AS decimal(19,6)) AS ProfitYoY,
    CAST(
        CAST(Profit - ProfitLY AS float)
        / NULLIF(CAST(ProfitLY AS float), 0.0)
        AS decimal(19,10)
    ) AS ProfitYoYPct
FROM AnnualWithPriorYear;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_Category
AS
SELECT
    ProductCategory,
    COUNT(DISTINCT OrderID) AS Orders,
    SUM(Quantity) AS Units,
    CAST(SUM(TotalSalesAmount) AS decimal(19,6)) AS Sales,
    CAST(SUM(NetProfit) AS decimal(19,6)) AS Profit,
    CAST(
        CAST(SUM(NetProfit) AS float)
        / NULLIF(CAST(SUM(TotalSalesAmount) AS float), 0.0)
        AS decimal(19,10)
    ) AS ProfitMarginRatio,
    CAST(
        CAST(SUM(TotalSalesAmount) AS float)
        / NULLIF(CAST(SUM(SUM(TotalSalesAmount)) OVER () AS float), 0.0)
        AS decimal(19,10)
    ) AS SalesShareRatio
FROM dbo.SalesData
GROUP BY ProductCategory;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_Region
AS
SELECT
    RegionName,
    COUNT(DISTINCT OrderID) AS Orders,
    COUNT(DISTINCT StateName) AS States,
    CAST(SUM(TotalSalesAmount) AS decimal(19,6)) AS Sales,
    CAST(SUM(NetProfit) AS decimal(19,6)) AS Profit,
    CAST(
        CAST(SUM(NetProfit) AS float)
        / NULLIF(CAST(SUM(TotalSalesAmount) AS float), 0.0)
        AS decimal(19,10)
    ) AS ProfitMarginRatio,
    CAST(
        CAST(SUM(TotalSalesAmount) AS float)
        / NULLIF(CAST(SUM(SUM(TotalSalesAmount)) OVER () AS float), 0.0)
        AS decimal(19,10)
    ) AS SalesShareRatio
FROM dbo.SalesData
GROUP BY RegionName;
GO
