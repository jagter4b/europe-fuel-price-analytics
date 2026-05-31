-- ------------------------------------- --
-- Staging - Dimension: Country          --
-- ------------------------------------- --

USE EuroFuelAnalytics_DW;
GO

-- Drop table if exists in staging schema
DROP TABLE IF EXISTS staging.Dim_Country;
GO

-- Create table under staging schema
CREATE TABLE staging.Dim_Country (
    CountryCode    NVARCHAR(2)   NULL, -- 2-digit country code
    CountryCode3   NVARCHAR(3)   NULL, -- 3-digit country code
    CountryName    NVARCHAR(255) NULL,
    CurrencyCode   NVARCHAR(3)   NULL,
    -- Metadata columns
    CreationDate   DATETIME DEFAULT GETDATE(),
    SourceSystem   NVARCHAR(100),
    UpdatedBy      NVARCHAR(100)
);
GO

-- Insert all 27 European countries from your file list with official ISO codes and currencies
INSERT INTO staging.Dim_Country (CountryCode, CountryCode3, CountryName, CurrencyCode, SourceSystem, UpdatedBy)
VALUES
    ('AT', 'AUT', 'Austria', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('BE', 'BEL', 'Belgium', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('BG', 'BGR', 'Bulgaria', 'BGN', 'Staging_Manual_Script', CURRENT_USER),
    ('CY', 'CYP', 'Cyprus', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('CZ', 'CZE', 'Czechia (Czech Republic)', 'CZK', 'Staging_Manual_Script', CURRENT_USER),
    ('DE', 'DEU', 'Germany', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('DK', 'DNK', 'Denmark', 'DKK', 'Staging_Manual_Script', CURRENT_USER),
    ('EE', 'EST', 'Estonia', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('ES', 'ESP', 'Spain', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('FI', 'FIN', 'Finland', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('FR', 'FRA', 'France', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('GR', 'GRC', 'Greece', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('HR', 'HRV', 'Croatia', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('HU', 'HUN', 'Hungary', 'HUF', 'Staging_Manual_Script', CURRENT_USER),
    ('IE', 'IRL', 'Ireland', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('IT', 'ITA', 'Italy', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('LT', 'LTU', 'Lithuania', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('LU', 'LUX', 'Luxembourg', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('LV', 'LVA', 'Latvia', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('MT', 'MLT', 'Malta', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('NL', 'NLD', 'Netherlands', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('PL', 'POL', 'Poland', 'PLN', 'Staging_Manual_Script', CURRENT_USER),
    ('PT', 'PRT', 'Portugal', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('RO', 'ROU', 'Romania', 'RON', 'Staging_Manual_Script', CURRENT_USER),
    ('SE', 'SWE', 'Sweden', 'SEK', 'Staging_Manual_Script', CURRENT_USER),
    ('SI', 'SVN', 'Slovenia', 'EUR', 'Staging_Manual_Script', CURRENT_USER),
    ('SK', 'SVK', 'Slovakia', 'EUR', 'Staging_Manual_Script', CURRENT_USER);
GO

-- Check inserted data
SELECT *
FROM   staging.Dim_Country;