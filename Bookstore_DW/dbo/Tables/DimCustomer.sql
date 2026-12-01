CREATE TABLE [dbo].[DimCustomer] (
    [CustomerSK] INT            IDENTITY(1,1) NOT NULL,
    [CustomerID] INT            NOT NULL,
    [FirstName]  VARCHAR(200)   NULL,
    [LastName]   VARCHAR(200)   NULL,
    [Email]      VARCHAR(350)   NULL,
    CONSTRAINT [PK_DimCustomer] PRIMARY KEY CLUSTERED ([CustomerSK]),
    CONSTRAINT [UQ_DimCustomer_CustomerID] UNIQUE ([CustomerID])
);
