CREATE TABLE [dbo].[DimDate] (
    [DateKey]         INT          NOT NULL,
    [FullDate]        DATE         NOT NULL,
    [CalendarYear]    SMALLINT     NOT NULL,
    [CalendarQuarter] TINYINT      NOT NULL,
    [MonthNumber]     TINYINT      NOT NULL,
    [MonthName]       VARCHAR(20)  NOT NULL,
    [DayOfMonth]      TINYINT      NOT NULL,
    [DayName]         VARCHAR(20)  NOT NULL,
    CONSTRAINT [PK_DimDate] PRIMARY KEY CLUSTERED ([DateKey]),
    CONSTRAINT [UQ_DimDate_FullDate] UNIQUE ([FullDate]),
    CONSTRAINT [CK_DimDate_Quarter] CHECK ([CalendarQuarter] BETWEEN 1 AND 4),
    CONSTRAINT [CK_DimDate_Month] CHECK ([MonthNumber] BETWEEN 1 AND 12),
    CONSTRAINT [CK_DimDate_Day] CHECK ([DayOfMonth] BETWEEN 1 AND 31)
);
