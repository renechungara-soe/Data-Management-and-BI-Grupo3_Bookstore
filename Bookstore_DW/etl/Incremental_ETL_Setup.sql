USE Bookstore_DW;
GO
SET XACT_ABORT ON;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName='DimAddress') INSERT dbo.ETLWatermark(PipelineName,LastRowVersion) VALUES('DimAddress',0);
GO
IF OBJECT_ID('dbo.StageDimAddress','U') IS NOT NULL
BEGIN
 IF EXISTS (SELECT 1 FROM dbo.[StageDimAddress]) THROW 51030,'Stage StageDimAddress contiene datos; revise antes de reemplazar.',1;
 DROP TABLE dbo.[StageDimAddress];
END;
CREATE TABLE dbo.[StageDimAddress] (
  [AddressSK] int NULL,
  [StreetNumber] varchar(10) NULL,
  [StreetName] varchar(200) NULL,
  [City] varchar(100) NULL,
  [CountryName] varchar(200) NULL
);
GO
CREATE OR ALTER PROCEDURE dbo.SyncStageDimAddress
AS
BEGIN
 SET NOCOUNT ON;
 UPDATE d SET d.[StreetNumber]=s.[StreetNumber],d.[StreetName]=s.[StreetName],d.[City]=s.[City],d.[CountryName]=s.[CountryName]
 FROM dbo.[DimAddress] d JOIN dbo.[StageDimAddress] s ON d.[AddressSK]=s.[AddressSK];
END;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName='DimBook') INSERT dbo.ETLWatermark(PipelineName,LastRowVersion) VALUES('DimBook',0);
GO
IF OBJECT_ID('dbo.StageDimBook','U') IS NOT NULL
BEGIN
 IF EXISTS (SELECT 1 FROM dbo.[StageDimBook]) THROW 51030,'Stage StageDimBook contiene datos; revise antes de reemplazar.',1;
 DROP TABLE dbo.[StageDimBook];
END;
CREATE TABLE dbo.[StageDimBook] (
  [BookSK] int NULL,
  [Title] varchar(400) NULL,
  [ISBN13] varchar(13) NULL,
  [LanguageCode] varchar(8) NULL,
  [LanguageName] varchar(50) NULL,
  [NumberOfPages] int NULL,
  [PublicationDate] date NULL,
  [PublisherName] varchar(400) NULL
);
GO
CREATE OR ALTER PROCEDURE dbo.SyncStageDimBook
AS
BEGIN
 SET NOCOUNT ON;
 UPDATE d SET d.[Title]=s.[Title],d.[ISBN13]=s.[ISBN13],d.[LanguageCode]=s.[LanguageCode],d.[LanguageName]=s.[LanguageName],d.[NumberOfPages]=s.[NumberOfPages],d.[PublicationDate]=s.[PublicationDate],d.[PublisherName]=s.[PublisherName]
 FROM dbo.[DimBook] d JOIN dbo.[StageDimBook] s ON d.[BookSK]=s.[BookSK];
END;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName='DimShippingMethod') INSERT dbo.ETLWatermark(PipelineName,LastRowVersion) VALUES('DimShippingMethod',0);
GO
IF OBJECT_ID('dbo.StageDimShippingMethod','U') IS NOT NULL
BEGIN
 IF EXISTS (SELECT 1 FROM dbo.[StageDimShippingMethod]) THROW 51030,'Stage StageDimShippingMethod contiene datos; revise antes de reemplazar.',1;
 DROP TABLE dbo.[StageDimShippingMethod];
END;
CREATE TABLE dbo.[StageDimShippingMethod] (
  [ShippingMethodSK] int NULL,
  [MethodName] varchar(100) NULL,
  [CurrentCost] decimal(6,2) NULL
);
GO
CREATE OR ALTER PROCEDURE dbo.SyncStageDimShippingMethod
AS
BEGIN
 SET NOCOUNT ON;
 UPDATE d SET d.[MethodName]=s.[MethodName],d.[CurrentCost]=s.[CurrentCost]
 FROM dbo.[DimShippingMethod] d JOIN dbo.[StageDimShippingMethod] s ON d.[ShippingMethodSK]=s.[ShippingMethodSK];
END;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName='DimDate') INSERT dbo.ETLWatermark(PipelineName,LastRowVersion) VALUES('DimDate',0);
GO
IF OBJECT_ID('dbo.StageDimDate','U') IS NOT NULL
BEGIN
 IF EXISTS (SELECT 1 FROM dbo.[StageDimDate]) THROW 51030,'Stage StageDimDate contiene datos; revise antes de reemplazar.',1;
 DROP TABLE dbo.[StageDimDate];
END;
CREATE TABLE dbo.[StageDimDate] (
  [ExistingDateKey] int NULL,
  [FullDate] date NULL,
  [CalendarYear] smallint NULL,
  [CalendarQuarter] tinyint NULL,
  [MonthNumber] tinyint NULL,
  [MonthName] varchar(20) NULL,
  [DayOfMonth] tinyint NULL,
  [DayName] varchar(20) NULL
);
GO
CREATE OR ALTER PROCEDURE dbo.SyncStageDimDate
AS
BEGIN
 SET NOCOUNT ON;
 UPDATE d SET d.[FullDate]=s.[FullDate],d.[CalendarYear]=s.[CalendarYear],d.[CalendarQuarter]=s.[CalendarQuarter],d.[MonthNumber]=s.[MonthNumber],d.[MonthName]=s.[MonthName],d.[DayOfMonth]=s.[DayOfMonth],d.[DayName]=s.[DayName]
 FROM dbo.[DimDate] d JOIN dbo.[StageDimDate] s ON d.[DateKey]=s.[ExistingDateKey];
END;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName='FactOrderLine') INSERT dbo.ETLWatermark(PipelineName,LastRowVersion) VALUES('FactOrderLine',0);
GO
IF OBJECT_ID('dbo.StageFactOrderLineNew','U') IS NOT NULL
BEGIN
 IF EXISTS (SELECT 1 FROM dbo.[StageFactOrderLineNew]) THROW 51030,'Stage StageFactOrderLineNew contiene datos; revise antes de reemplazar.',1;
 DROP TABLE dbo.[StageFactOrderLineNew];
END;
CREATE TABLE dbo.[StageFactOrderLineNew] (
  [SourceLineID] int NULL,
  [SourceOrderID] int NULL,
  [OrderDateKey] int NULL,
  [BookID] int NULL,
  [CustomerID] int NULL,
  [AddressID] int NULL,
  [MethodID] int NULL,
  [LineAmount] decimal(5,2) NULL
);
GO
IF OBJECT_ID('dbo.StageFactOrderLine','U') IS NOT NULL
BEGIN
 IF EXISTS (SELECT 1 FROM dbo.[StageFactOrderLine]) THROW 51030,'Stage StageFactOrderLine contiene datos; revise antes de reemplazar.',1;
 DROP TABLE dbo.[StageFactOrderLine];
END;
CREATE TABLE dbo.[StageFactOrderLine] (
  [SourceLineID] int NULL,
  [SourceOrderID] int NULL,
  [OrderDateKey] int NULL,
  [BookID] int NULL,
  [CustomerID] int NULL,
  [AddressID] int NULL,
  [MethodID] int NULL,
  [LineAmount] decimal(5,2) NULL
);
GO
CREATE OR ALTER PROCEDURE dbo.SyncStageFactOrderLine
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS (SELECT 1 FROM (SELECT * FROM dbo.StageFactOrderLineNew UNION ALL SELECT * FROM dbo.StageFactOrderLine) s
 LEFT JOIN dbo.DimDate dt ON dt.DateKey=s.OrderDateKey
 LEFT JOIN dbo.DimBook b ON b.BookID=s.BookID
 WHERE dt.DateKey IS NULL OR b.BookSK IS NULL)
 THROW 51020,'Cargue DimDate y DimBook antes de FactOrderLine.',1;
 UPDATE f SET SourceOrderID=x.SourceOrderID,OrderDateKey=x.OrderDateKey,BookSK=x.BookSK,
 CustomerSK=x.CustomerSK,AddressSK=x.AddressSK,ShippingMethodSK=x.ShippingMethodSK,LineAmount=x.LineAmount
 FROM dbo.FactOrderLine f JOIN (SELECT s.SourceLineID,s.SourceOrderID,s.OrderDateKey,b.BookSK,c.CustomerSK,a.AddressSK,sm.ShippingMethodSK,s.LineAmount FROM (SELECT * FROM dbo.StageFactOrderLineNew UNION ALL SELECT * FROM dbo.StageFactOrderLine) s
 JOIN dbo.DimDate dt ON dt.DateKey=s.OrderDateKey
 JOIN dbo.DimBook b ON b.BookID=s.BookID
 LEFT JOIN dbo.DimCustomer c ON c.CustomerID=s.CustomerID
 LEFT JOIN dbo.DimAddress a ON a.AddressID=s.AddressID
 LEFT JOIN dbo.DimShippingMethod sm ON sm.MethodID=s.MethodID) x ON x.SourceLineID=f.SourceLineID;
 INSERT dbo.FactOrderLine(SourceLineID,SourceOrderID,OrderDateKey,BookSK,CustomerSK,AddressSK,ShippingMethodSK,LineAmount)
 SELECT x.SourceLineID,x.SourceOrderID,x.OrderDateKey,x.BookSK,x.CustomerSK,x.AddressSK,x.ShippingMethodSK,x.LineAmount
 FROM (SELECT s.SourceLineID,s.SourceOrderID,s.OrderDateKey,b.BookSK,c.CustomerSK,a.AddressSK,sm.ShippingMethodSK,s.LineAmount FROM (SELECT * FROM dbo.StageFactOrderLineNew UNION ALL SELECT * FROM dbo.StageFactOrderLine) s
 JOIN dbo.DimDate dt ON dt.DateKey=s.OrderDateKey
 JOIN dbo.DimBook b ON b.BookID=s.BookID
 LEFT JOIN dbo.DimCustomer c ON c.CustomerID=s.CustomerID
 LEFT JOIN dbo.DimAddress a ON a.AddressID=s.AddressID
 LEFT JOIN dbo.DimShippingMethod sm ON sm.MethodID=s.MethodID) x
 WHERE NOT EXISTS (SELECT 1 FROM dbo.FactOrderLine f WHERE f.SourceLineID=x.SourceLineID);
END;
GO
