USE Bookstore_DW;
GO
IF OBJECT_ID('dbo.StageDimCustomer','U') IS NULL
BEGIN
  CREATE TABLE dbo.StageDimCustomer (
    CustomerSK int NOT NULL PRIMARY KEY,
    FirstName varchar(200) NULL,
    LastName varchar(200) NULL,
    Email varchar(350) NULL
  );
END;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ETLWatermark WHERE PipelineName='DimCustomer')
  INSERT dbo.ETLWatermark(PipelineName,LastRowVersion) VALUES ('DimCustomer',0);
GO
CREATE OR ALTER PROCEDURE dbo.SyncStageDimCustomer
AS
BEGIN
  SET NOCOUNT ON;
  UPDATE d SET FirstName=s.FirstName,LastName=s.LastName,Email=s.Email
  FROM dbo.DimCustomer d JOIN dbo.StageDimCustomer s ON s.CustomerSK=d.CustomerSK
  WHERE EXISTS (SELECT d.FirstName,d.LastName,d.Email EXCEPT SELECT s.FirstName,s.LastName,s.Email);
END;
GO
