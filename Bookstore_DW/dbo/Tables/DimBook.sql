CREATE TABLE [dbo].[DimBook] (
    [BookSK]           INT           IDENTITY(1,1) NOT NULL,
    [BookID]           INT           NOT NULL,
    [Title]            VARCHAR(400)  NULL,
    [ISBN13]           VARCHAR(13)   NULL,
    [LanguageCode]     VARCHAR(8)    NULL,
    [LanguageName]     VARCHAR(50)   NULL,
    [NumberOfPages]    INT           NULL,
    [PublicationDate]  DATE          NULL,
    [PublisherName]    VARCHAR(400)  NULL,
    CONSTRAINT [PK_DimBook] PRIMARY KEY CLUSTERED ([BookSK]),
    CONSTRAINT [UQ_DimBook_BookID] UNIQUE ([BookID])
);
