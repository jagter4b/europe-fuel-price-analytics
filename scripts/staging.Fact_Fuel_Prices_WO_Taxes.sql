-- -------------------------------------------------- --
-- Staging - Fact: Fuel Price Without Taxes           --
-- -------------------------------------------------- --

USE EuroFuelAnalytics_DW;
GO

DROP TABLE IF EXISTS staging.Fact_Fuel_Prices_WO_Taxes;
GO

CREATE TABLE staging.Fact_Fuel_Prices_WO_Taxes (
    CountryCode           NVARCHAR(2)    NULL,
    CalendarDate          DATE           NULL,
    Exchange_Rate_To_Euro DECIMAL(10, 5) NULL,
    Petrol_Wo_Taxes       DECIMAL(10, 2) NULL,
    Diesel_Wo_Taxes       DECIMAL(10, 2) NULL,
    -- Metadata columns
    CreationDate          DATETIME DEFAULT GETDATE(),
    SourceSystem          NVARCHAR(100),
    UpdatedBy             NVARCHAR(100)
);
GO

SELECT * FROM staging.Fact_Fuel_Prices_WO_Taxes;