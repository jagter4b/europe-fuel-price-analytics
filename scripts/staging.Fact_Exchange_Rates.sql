-- -------------------------------------------------- --
-- Staging - Fact: Exchange Rates (2026 Expanded Data) --
-- -------------------------------------------------- --

USE EuroFuelAnalytics_DW;
GO

DROP TABLE IF EXISTS staging.Fact_Exchange_Rates;
GO

CREATE TABLE staging.Fact_Exchange_Rates (
    CalendarDate  DATE NULL,
    -- Core European & Expanded Currencies inside your scope
    [EUR] NVARCHAR(10) NULL, -- Target reference baseline
    [BGN] NVARCHAR(10) NULL, -- Bulgarian Lev
    [CZK] NVARCHAR(10) NULL, -- Czech Koruna
    [DKK] NVARCHAR(10) NULL, -- Danish Krone
    [HRK] NVARCHAR(10) NULL, -- Croatian Kuna
    [HUF] NVARCHAR(10) NULL, -- Hungarian Forint
    [LTL] NVARCHAR(10) NULL, -- Lithuanian Litas (Historical data block)
    [LVL] NVARCHAR(10) NULL, -- Latvian Lats (Historical data block)
    [PLN] NVARCHAR(10) NULL, -- Polish Złoty
    [RON] NVARCHAR(10) NULL, -- Romanian Leu
    [SEK] NVARCHAR(10) NULL, -- Swedish Krona
    
    -- Other European/Neighboring Currencies in raw file
    [CHF] NVARCHAR(10) NULL,
    [CYP] NVARCHAR(10) NULL,
    [EEK] NVARCHAR(10) NULL,
    [GBP] NVARCHAR(10) NULL,
    [ISK] NVARCHAR(10) NULL,
    [MTL] NVARCHAR(10) NULL,
    [NOK] NVARCHAR(10) NULL,
    [ROL] NVARCHAR(10) NULL,
    [RUB] NVARCHAR(10) NULL,
    [SIT] NVARCHAR(10) NULL,
    [SKK] NVARCHAR(10) NULL,
    [TRL] NVARCHAR(10) NULL,
    [TRY] NVARCHAR(10) NULL,
    
    -- Global Tracking Currencies present in eurofxref-hist.csv
    [AUD] NVARCHAR(10) NULL,
    [BRL] NVARCHAR(10) NULL,
    [CAD] NVARCHAR(10) NULL,
    [CNY] NVARCHAR(10) NULL,
    [HKD] NVARCHAR(10) NULL,
    [IDR] NVARCHAR(10) NULL,
    [ILS] NVARCHAR(10) NULL,
    [INR] NVARCHAR(10) NULL,
    [JPY] NVARCHAR(10) NULL,
    [KRW] NVARCHAR(10) NULL,
    [MXN] NVARCHAR(10) NULL,
    [MYR] NVARCHAR(10) NULL,
    [NZD] NVARCHAR(10) NULL,
    [PHP] NVARCHAR(10) NULL,
    [SGD] NVARCHAR(10) NULL,
    [THB] NVARCHAR(10) NULL,
    [USD] NVARCHAR(10) NULL,
    [ZAR] NVARCHAR(10) NULL,
    
    -- Metadata columns
    CreationDate          DATETIME DEFAULT GETDATE(),
    SourceSystem          NVARCHAR(100),
    UpdatedBy             NVARCHAR(100)
);
GO

SELECT * FROM staging.Fact_Exchange_Rates;