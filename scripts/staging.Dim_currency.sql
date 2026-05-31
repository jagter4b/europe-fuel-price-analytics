-- ------------------------------------- --
-- Staging - Dimension: Currency         --
-- ------------------------------------- --

USE [EuroFuelAnalytics_DW]
GO

DROP TABLE IF EXISTS staging.Dim_Currency;

CREATE TABLE staging.Dim_Currency (
	CurrencyCode   NVARCHAR(3) NOT NULL,
	CurrencyName   NVARCHAR(255) NOT NULL,
	CreationDate   DATETIME DEFAULT GETDATE(),
	SourceSystem   NVARCHAR(100),
	UpdatedBy      NVARCHAR(100)
);

INSERT INTO staging.Dim_Currency (CurrencyCode, CurrencyName, CreationDate, SourceSystem, UpdatedBy)
VALUES 
    ('AUD', 'Australian Dollar',        GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('BRL', 'Brazilian Real',           GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('BGN', 'Bulgarian Lev',            GETDATE(), 'Staging_Manual_Script', CURRENT_USER), -- Bulgaria (BG)
    ('CAD', 'Canadian Dollar',          GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('CHF', 'Swiss Franc',              GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('CNY', 'Chinese Yuan',             GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('CZK', 'Czech Koruna',             GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('DKK', 'Danish Krone',             GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('EUR', 'Euro',                     GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('GBP', 'British Pound Sterling',   GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('HKD', 'Hong Kong Dollar',         GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('HRK', 'Croatian Kuna',            GETDATE(), 'Staging_Manual_Script', CURRENT_USER), -- Croatia (HR)
    ('HUF', 'Hungarian Forint',         GETDATE(), 'Staging_Manual_Script', CURRENT_USER), -- Hungary (HU)
    ('INR', 'Indian Rupee',             GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('JPY', 'Japanese Yen',             GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('KRW', 'South Korean Won',         GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('LTL', 'Lithuanian Litas',         GETDATE(), 'Staging_Manual_Script', CURRENT_USER), -- Lithuania (LT)
    ('LVL', 'Latvian Lats',             GETDATE(), 'Staging_Manual_Script', CURRENT_USER), -- Latvia (LV)
    ('MXN', 'Mexican Peso',             GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('NOK', 'Norwegian Krone',          GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('NZD', 'New Zealand Dollar',       GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('PLN', 'Polish Złoty',             GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('RON', 'Romanian Leu',             GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('RUB', 'Russian Ruble',            GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('SEK', 'Swedish Krona',            GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('SGD', 'Singapore Dollar',         GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('USD', 'United States Dollar',     GETDATE(), 'Staging_Manual_Script', CURRENT_USER),
    ('ZAR', 'South African Rand',       GETDATE(), 'Staging_Manual_Script', CURRENT_USER);

SELECT * FROM staging.Dim_Currency;