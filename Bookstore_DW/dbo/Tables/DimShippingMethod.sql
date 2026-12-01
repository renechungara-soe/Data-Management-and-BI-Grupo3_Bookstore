CREATE TABLE [dbo].[DimShippingMethod] (
    [ShippingMethodSK] INT           IDENTITY(1,1) NOT NULL,
    [MethodID]         INT           NOT NULL,
    [MethodName]       VARCHAR(100)  NULL,
    [CurrentCost]      DECIMAL(6,2) NULL,
    CONSTRAINT [PK_DimShippingMethod] PRIMARY KEY CLUSTERED ([ShippingMethodSK]),
    CONSTRAINT [UQ_DimShippingMethod_MethodID] UNIQUE ([MethodID])
);
