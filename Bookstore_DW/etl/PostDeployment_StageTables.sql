/*
  Tablas auxiliares requeridas por Bookstore_ETL.
  Se mantienen en dbo para conservar la arquitectura actual.
  Este archivo se ejecuta como post-implementación del proyecto DW.
*/

IF OBJECT_ID(N'dbo.ETLWatermark', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ETLWatermark
    (
        PipelineName  varchar(100) NOT NULL,
        LastRowVersion bigint       NOT NULL CONSTRAINT DF_ETLWatermark_LastRowVersion DEFAULT (0),
        LastSuccessAt  datetime2(7) NULL,
        CONSTRAINT PK_ETLWatermark PRIMARY KEY (PipelineName)
    );
END;
GO

/* Compatibilidad con una ETLWatermark creada por una versión anterior */
IF COL_LENGTH(N'dbo.ETLWatermark', N'LastSuccessAt') IS NULL
    ALTER TABLE dbo.ETLWatermark ADD LastSuccessAt datetime2(7) NULL;
GO

IF OBJECT_ID(N'dbo.StageDimAddress', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StageDimAddress
    (
        AddressSK    int          NULL,
        StreetNumber varchar(10)  NULL,
        StreetName   varchar(200) NULL,
        City         varchar(100) NULL,
        CountryName  varchar(200) NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.StageDimBook', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StageDimBook
    (
        BookSK          int          NULL,
        Title           varchar(400) NULL,
        ISBN13          varchar(13)  NULL,
        LanguageCode    varchar(8)   NULL,
        LanguageName    varchar(50)  NULL,
        NumberOfPages   int          NULL,
        PublicationDate date         NULL,
        PublisherName   varchar(400) NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.StageDimCustomer', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StageDimCustomer
    (
        CustomerSK int          NOT NULL,
        FirstName  varchar(200) NULL,
        LastName   varchar(200) NULL,
        Email      varchar(350) NULL,
        CONSTRAINT PK_StageDimCustomer PRIMARY KEY (CustomerSK)
    );
END;
GO

IF OBJECT_ID(N'dbo.StageDimDate', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StageDimDate
    (
        ExistingDateKey int         NULL,
        FullDate        date        NULL,
        CalendarYear    smallint    NULL,
        CalendarQuarter tinyint     NULL,
        MonthNumber     tinyint     NULL,
        MonthName       varchar(20) NULL,
        DayOfMonth      tinyint     NULL,
        DayName         varchar(20) NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.StageDimShippingMethod', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StageDimShippingMethod
    (
        ShippingMethodSK int          NULL,
        MethodName       varchar(100) NULL,
        CurrentCost      decimal(6,2) NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.StageFactOrderLine', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StageFactOrderLine
    (
        SourceLineID  int          NULL,
        SourceOrderID int          NULL,
        OrderDateKey  int          NULL,
        BookID        int          NULL,
        CustomerID    int          NULL,
        AddressID     int          NULL,
        MethodID      int          NULL,
        LineAmount    decimal(5,2) NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.StageFactOrderLineNew', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StageFactOrderLineNew
    (
        SourceLineID  int          NULL,
        SourceOrderID int          NULL,
        OrderDateKey  int          NULL,
        BookID        int          NULL,
        CustomerID    int          NULL,
        AddressID     int          NULL,
        MethodID      int          NULL,
        LineAmount    decimal(5,2) NULL
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName = 'DimAddress')
    INSERT dbo.ETLWatermark(PipelineName, LastRowVersion) VALUES ('DimAddress', 0);
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName = 'DimBook')
    INSERT dbo.ETLWatermark(PipelineName, LastRowVersion) VALUES ('DimBook', 0);
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName = 'DimCustomer')
    INSERT dbo.ETLWatermark(PipelineName, LastRowVersion) VALUES ('DimCustomer', 0);
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName = 'DimDate')
    INSERT dbo.ETLWatermark(PipelineName, LastRowVersion) VALUES ('DimDate', 0);
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName = 'DimShippingMethod')
    INSERT dbo.ETLWatermark(PipelineName, LastRowVersion) VALUES ('DimShippingMethod', 0);
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName = 'FactOrderLine')
    INSERT dbo.ETLWatermark(PipelineName, LastRowVersion) VALUES ('FactOrderLine', 0);
GO

/* Procedimientos de sincronización llamados por los paquetes SSIS */
CREATE OR ALTER PROCEDURE dbo.SyncStageDimAddress
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE d
       SET d.StreetNumber = s.StreetNumber,
           d.StreetName   = s.StreetName,
           d.City         = s.City,
           d.CountryName  = s.CountryName
    FROM dbo.DimAddress d
    INNER JOIN dbo.StageDimAddress s ON s.AddressSK = d.AddressSK;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SyncStageDimBook
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE d
       SET d.Title           = s.Title,
           d.ISBN13          = s.ISBN13,
           d.LanguageCode    = s.LanguageCode,
           d.LanguageName    = s.LanguageName,
           d.NumberOfPages   = s.NumberOfPages,
           d.PublicationDate = s.PublicationDate,
           d.PublisherName   = s.PublisherName
    FROM dbo.DimBook d
    INNER JOIN dbo.StageDimBook s ON s.BookSK = d.BookSK;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SyncStageDimCustomer
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE d
       SET d.FirstName = s.FirstName,
           d.LastName  = s.LastName,
           d.Email     = s.Email
    FROM dbo.DimCustomer d
    INNER JOIN dbo.StageDimCustomer s ON s.CustomerSK = d.CustomerSK
    WHERE EXISTS
    (
        SELECT d.FirstName, d.LastName, d.Email
        EXCEPT
        SELECT s.FirstName, s.LastName, s.Email
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.SyncStageDimDate
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE d
       SET d.FullDate        = s.FullDate,
           d.CalendarYear    = s.CalendarYear,
           d.CalendarQuarter = s.CalendarQuarter,
           d.MonthNumber     = s.MonthNumber,
           d.MonthName       = s.MonthName,
           d.DayOfMonth      = s.DayOfMonth,
           d.DayName         = s.DayName
    FROM dbo.DimDate d
    INNER JOIN dbo.StageDimDate s ON s.ExistingDateKey = d.DateKey;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SyncStageDimShippingMethod
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE d
       SET d.MethodName  = s.MethodName,
           d.CurrentCost = s.CurrentCost
    FROM dbo.DimShippingMethod d
    INNER JOIN dbo.StageDimShippingMethod s
        ON s.ShippingMethodSK = d.ShippingMethodSK;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SyncStageFactOrderLine
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM
        (
            SELECT * FROM dbo.StageFactOrderLineNew
            UNION ALL
            SELECT * FROM dbo.StageFactOrderLine
        ) s
        LEFT JOIN dbo.DimDate dt ON dt.DateKey = s.OrderDateKey
        LEFT JOIN dbo.DimBook b ON b.BookID = s.BookID
        WHERE dt.DateKey IS NULL OR b.BookSK IS NULL
    )
        THROW 51020, 'Cargue DimDate y DimBook antes de FactOrderLine.', 1;

    UPDATE f
       SET f.SourceOrderID      = x.SourceOrderID,
           f.OrderDateKey       = x.OrderDateKey,
           f.BookSK             = x.BookSK,
           f.CustomerSK         = x.CustomerSK,
           f.AddressSK          = x.AddressSK,
           f.ShippingMethodSK   = x.ShippingMethodSK,
           f.LineAmount         = x.LineAmount
    FROM dbo.FactOrderLine f
    INNER JOIN
    (
        SELECT s.SourceLineID, s.SourceOrderID, s.OrderDateKey,
               b.BookSK, c.CustomerSK, a.AddressSK, sm.ShippingMethodSK,
               s.LineAmount
        FROM
        (
            SELECT * FROM dbo.StageFactOrderLineNew
            UNION ALL
            SELECT * FROM dbo.StageFactOrderLine
        ) s
        INNER JOIN dbo.DimDate dt ON dt.DateKey = s.OrderDateKey
        INNER JOIN dbo.DimBook b ON b.BookID = s.BookID
        LEFT JOIN dbo.DimCustomer c ON c.CustomerID = s.CustomerID
        LEFT JOIN dbo.DimAddress a ON a.AddressID = s.AddressID
        LEFT JOIN dbo.DimShippingMethod sm ON sm.MethodID = s.MethodID
    ) x ON x.SourceLineID = f.SourceLineID;

    INSERT dbo.FactOrderLine
    (
        SourceLineID, SourceOrderID, OrderDateKey, BookSK,
        CustomerSK, AddressSK, ShippingMethodSK, LineAmount
    )
    SELECT x.SourceLineID, x.SourceOrderID, x.OrderDateKey, x.BookSK,
           x.CustomerSK, x.AddressSK, x.ShippingMethodSK, x.LineAmount
    FROM
    (
        SELECT s.SourceLineID, s.SourceOrderID, s.OrderDateKey,
               b.BookSK, c.CustomerSK, a.AddressSK, sm.ShippingMethodSK,
               s.LineAmount
        FROM
        (
            SELECT * FROM dbo.StageFactOrderLineNew
            UNION ALL
            SELECT * FROM dbo.StageFactOrderLine
        ) s
        INNER JOIN dbo.DimDate dt ON dt.DateKey = s.OrderDateKey
        INNER JOIN dbo.DimBook b ON b.BookID = s.BookID
        LEFT JOIN dbo.DimCustomer c ON c.CustomerID = s.CustomerID
        LEFT JOIN dbo.DimAddress a ON a.AddressID = s.AddressID
        LEFT JOIN dbo.DimShippingMethod sm ON sm.MethodID = s.MethodID
    ) x
    WHERE NOT EXISTS
    (
        SELECT 1 FROM dbo.FactOrderLine f
        WHERE f.SourceLineID = x.SourceLineID
    );
END;
GO
