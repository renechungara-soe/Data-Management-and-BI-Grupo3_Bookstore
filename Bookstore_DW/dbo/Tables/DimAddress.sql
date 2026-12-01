CREATE TABLE [dbo].[DimAddress] (
    [AddressSK]   INT           IDENTITY(1,1) NOT NULL,
    [AddressID]   INT           NOT NULL,
    [StreetNumber] VARCHAR(10)  NULL,
    [StreetName] VARCHAR(200)  NULL,
    [City]       VARCHAR(100)  NULL,
    [CountryName] VARCHAR(200) NULL,
    CONSTRAINT [PK_DimAddress] PRIMARY KEY CLUSTERED ([AddressSK]),
    CONSTRAINT [UQ_DimAddress_AddressID] UNIQUE ([AddressID])
);
