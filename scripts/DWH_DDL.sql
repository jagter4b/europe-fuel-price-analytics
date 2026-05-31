-- ================================================================== --
-- EuroFuelAnalytics_DW — Full DWH Schema                             --
-- Schema  : dwh (same database as staging)                           --
-- Design  : Kimball Pure Star Schema (Option A)                      --
-- Dims    : Dim_Currency and Dim_Country are fully independent        --
--           Currency is denormalized into Dim_Country as plain text  --
--           No FK between any two dimension tables                   --
-- Keys    : Surrogate INT IDENTITY on all dims and facts             --
-- NULLs   : Missing prices stored as NULL, not 0                     --
-- ================================================================== --

USE EuroFuelAnalytics_DW;
GO

-- ------------------------------------------------------------------ --
-- STEP 0 — Create dwh schema                                          --
-- ------------------------------------------------------------------ --
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'dwh')
    EXEC('CREATE SCHEMA dwh');
GO

-- ------------------------------------------------------------------ --
-- STEP 1 — Error Log Table                                            --
-- ------------------------------------------------------------------ --
IF OBJECT_ID('dwh.DWH_Errors', 'U') IS NOT NULL
    IF NOT EXISTS (SELECT 1 FROM dwh.DWH_Errors)
        DROP TABLE dwh.DWH_Errors;
GO

CREATE TABLE dwh.DWH_Errors (
    ErrorID      INT IDENTITY(1,1) NOT NULL,
    ErrorData    NVARCHAR(1000)    NULL,
    ErrorMessage NVARCHAR(1000)    NULL,
    ErrorDate    DATETIME          DEFAULT GETDATE(),
    SourceSystem NVARCHAR(100)     NULL,
    UpdatedBy    NVARCHAR(100)     NULL,

    CONSTRAINT PK_DWH_Errors PRIMARY KEY (ErrorID)
);
GO

-- ------------------------------------------------------------------ --
-- STEP 2 — Dim_Currency                                               --
-- No dependencies — create first                                      --
-- Used exclusively by Fact_Exchange_Rates                             --
-- NOT linked to Dim_Country (no FK between dimensions)               --
-- ------------------------------------------------------------------ --
IF OBJECT_ID('dwh.Dim_Currency', 'U') IS NOT NULL
    IF NOT EXISTS (SELECT 1 FROM dwh.Dim_Currency)
        DROP TABLE dwh.Dim_Currency;
GO

CREATE TABLE dwh.Dim_Currency (
    CurrencyKey      INT IDENTITY(1,1) NOT NULL,  -- Surrogate key
    CurrencyCode     NVARCHAR(3)       NOT NULL,  -- Natural key e.g. 'USD'
    CurrencyName     NVARCHAR(255)     NOT NULL,  -- e.g. 'US Dollar'
    -- Metadata
    CreationDate     DATETIME          DEFAULT GETDATE(),
    ModificationDate DATETIME          DEFAULT GETDATE(),
    SourceSystem     NVARCHAR(100)     NULL,
    UpdatedBy        NVARCHAR(100)     NULL,

    CONSTRAINT PK_Dim_Currency PRIMARY KEY (CurrencyKey)
);
GO

-- ------------------------------------------------------------------ --
-- STEP 3 — Dim_Date                                                   --
-- No dependencies — create alongside Dim_Currency                    --
-- Conformed dimension shared by both fact tables                      --
-- CalendarDate is proper DATE type (fixed from staging NVARCHAR)      --
-- ------------------------------------------------------------------ --
IF OBJECT_ID('dwh.Dim_Date', 'U') IS NOT NULL
    IF NOT EXISTS (SELECT 1 FROM dwh.Dim_Date)
        DROP TABLE dwh.Dim_Date;
GO

CREATE TABLE dwh.Dim_Date (
    DateKey           INT IDENTITY(1,1) NOT NULL,  -- Surrogate key
    CalendarDate      DATE              NOT NULL,   -- Natural key
    CalendarMonth     INT               NOT NULL,   -- 1-12
    CalendarQuarter   INT               NOT NULL,   -- 1-4
    CalendarYear      INT               NOT NULL,
    CalendarMonthName NVARCHAR(10)      NOT NULL,   -- e.g. 'January'
    MonthShort        NVARCHAR(7)       NOT NULL,   -- e.g. '01-Jan'
    QuarterName       NVARCHAR(2)       NOT NULL,   -- e.g. 'Q1'
    -- Metadata
    CreationDate      DATETIME          DEFAULT GETDATE(),
    ModificationDate  DATETIME          DEFAULT GETDATE(),
    SourceSystem      NVARCHAR(100)     NULL,
    UpdatedBy         NVARCHAR(100)     NULL,

    CONSTRAINT PK_Dim_Date PRIMARY KEY (DateKey)
);
GO

-- ------------------------------------------------------------------ --
-- STEP 4 — Dim_Country                                                --
-- No FK to Dim_Currency — currency DENORMALIZED as plain columns      --
-- This eliminates the snowflake link between dimensions               --
-- Dim_Currency and Dim_Country are completely independent tables      --
-- ------------------------------------------------------------------ --
IF OBJECT_ID('dwh.Dim_Country', 'U') IS NOT NULL
    IF NOT EXISTS (SELECT 1 FROM dwh.Dim_Country)
        DROP TABLE dwh.Dim_Country;
GO

CREATE TABLE dwh.Dim_Country (
    CountryKey       INT IDENTITY(1,1) NOT NULL,  -- Surrogate key
    CountryCode      NVARCHAR(2)       NOT NULL,  -- Natural key e.g. 'AT'
    CountryCode3     NVARCHAR(3)       NOT NULL,  -- e.g. 'AUT'
    CountryName      NVARCHAR(255)     NOT NULL,  -- e.g. 'Austria'
    -- Currency denormalized here — plain text, no FK to Dim_Currency
    CurrencyCode     NVARCHAR(3)       NOT NULL,  -- e.g. 'EUR'
    CurrencyName     NVARCHAR(255)     NOT NULL,  -- e.g. 'Euro'
    -- Metadata
    CreationDate     DATETIME          DEFAULT GETDATE(),
    ModificationDate DATETIME          DEFAULT GETDATE(),
    SourceSystem     NVARCHAR(100)     NULL,
    UpdatedBy        NVARCHAR(100)     NULL,

    CONSTRAINT PK_Dim_Country PRIMARY KEY (CountryKey)
);
GO

-- ------------------------------------------------------------------ --
-- STEP 5 — Fact_Fuel_Prices                                           --
-- Grain    : one row per country per week                             --
-- Sources  : Oil Bulletin (with taxes) + Oil Bulletin (without taxes) --
--            merged into one fact — same grain, same source           --
-- FKs      : DateKey → Dim_Date                                       --
--            CountryKey → Dim_Country                                 --
-- No CurrencyKey — currency info lives on Dim_Country                 --
-- NULL on all measures = no data reported (not zero price)            --
-- ------------------------------------------------------------------ --
IF OBJECT_ID('dwh.Fact_Fuel_Prices', 'U') IS NOT NULL
    IF NOT EXISTS (SELECT 1 FROM dwh.Fact_Fuel_Prices)
        DROP TABLE dwh.Fact_Fuel_Prices;
GO

CREATE TABLE dwh.Fact_Fuel_Prices (
    FuelPriceKey          INT IDENTITY(1,1) NOT NULL,  -- Surrogate PK
    -- Foreign keys
    DateKey               INT               NOT NULL,
    CountryKey            INT               NOT NULL,
    -- Exchange rate as provided by the Oil Bulletin source file
    -- Represents rate used to convert local price to EUR at time of recording
    Exchange_Rate_To_Euro DECIMAL(10, 5)    NULL,
    -- Prices with taxes (EUR per 1000 litres)
    Petrol_With_Taxes     DECIMAL(10, 2)    NULL,
    Diesel_With_Taxes     DECIMAL(10, 2)    NULL,
    -- Prices without taxes (EUR per 1000 litres)
    Petrol_WO_Taxes       DECIMAL(10, 2)    NULL,
    Diesel_WO_Taxes       DECIMAL(10, 2)    NULL,
    -- Metadata
    CreationDate          DATETIME          DEFAULT GETDATE(),
    ModificationDate      DATETIME          DEFAULT GETDATE(),
    SourceSystem          NVARCHAR(100)     NULL,
    UpdatedBy             NVARCHAR(100)     NULL,

    CONSTRAINT PK_Fact_Fuel_Prices
        PRIMARY KEY (FuelPriceKey),

    -- Grain lock: reject any duplicate country+week combination
    CONSTRAINT UQ_Fact_Fuel_Prices_Grain
        UNIQUE (DateKey, CountryKey),

    CONSTRAINT FK_Fact_Fuel_Prices_Date
        FOREIGN KEY (DateKey)    REFERENCES dwh.Dim_Date    (DateKey),
    CONSTRAINT FK_Fact_Fuel_Prices_Country
        FOREIGN KEY (CountryKey) REFERENCES dwh.Dim_Country (CountryKey)
);
GO

-- ------------------------------------------------------------------ --
-- STEP 6 — Fact_Exchange_Rates                                        --
-- Grain    : one row per currency per day                             --
-- Source   : ECB (eurofxref-hist.csv) — unpivoted from wide format   --
-- Measure  : Rate_To_EUR — units of currency per 1 EUR               --
--            ToCurrency column not needed — always EUR by definition  --
-- FKs      : DateKey → Dim_Date                                       --
--            CurrencyKey → Dim_Currency                               --
-- Scope    : 2005-2026 only (pre-2005 rows dropped during transform)  --
-- ------------------------------------------------------------------ --
IF OBJECT_ID('dwh.Fact_Exchange_Rates', 'U') IS NOT NULL
    IF NOT EXISTS (SELECT 1 FROM dwh.Fact_Exchange_Rates)
        DROP TABLE dwh.Fact_Exchange_Rates;
GO

CREATE TABLE dwh.Fact_Exchange_Rates (
    ExchangeRateKey  INT IDENTITY(1,1) NOT NULL,  -- Surrogate PK
    -- Foreign keys
    DateKey          INT               NOT NULL,
    CurrencyKey      INT               NOT NULL,   -- the non-EUR currency
    -- 1 EUR = this many units of the above currency
    Rate_To_EUR      DECIMAL(18, 6)    NULL,
    -- Metadata
    CreationDate     DATETIME          DEFAULT GETDATE(),
    ModificationDate DATETIME          DEFAULT GETDATE(),
    SourceSystem     NVARCHAR(100)     NULL,
    UpdatedBy        NVARCHAR(100)     NULL,

    CONSTRAINT PK_Fact_Exchange_Rates
        PRIMARY KEY (ExchangeRateKey),

    -- Grain lock: reject any duplicate currency+day combination
    CONSTRAINT UQ_Fact_Exchange_Rates_Grain
        UNIQUE (DateKey, CurrencyKey),

    CONSTRAINT FK_Fact_Exchange_Rates_Date
        FOREIGN KEY (DateKey)     REFERENCES dwh.Dim_Date     (DateKey),
    CONSTRAINT FK_Fact_Exchange_Rates_Currency
        FOREIGN KEY (CurrencyKey) REFERENCES dwh.Dim_Currency (CurrencyKey)
);
GO


