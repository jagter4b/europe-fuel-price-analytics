-- ------------------------------------- --
-- Staging - Dimension: Date             --
-- ------------------------------------- --

USE EuroFuelAnalytics_DW;
GO

-- Drop table if exists in staging schema
DROP TABLE IF EXISTS staging.Dim_Date;
GO

-- Create table under staging schema
CREATE TABLE staging.Dim_Date (
    CalendarDate      NVARCHAR(10),
    CalendarMonth     INT,
    CalendarQuarter   INT,
    CalendarYear      INT,
    CalendarMonthName NVARCHAR(10),
    MonthShort        NVARCHAR(7),
    QuarterName       NVARCHAR(2),
    -- Metadata Columns
    CreationDate      DATETIME DEFAULT GETDATE(),
    SourceSystem      NVARCHAR(100),
    UpdatedBy         NVARCHAR(100)
);
GO

-- Declare 2 variables for your updated time range (up to May 2026 data)
DECLARE @StartDate DATE = '2005-01-01';
DECLARE @EndDate   DATE = '2026-12-31'; -- Extended to safely encompass all 2026 rows

-- Create a temporary table to store generated dates
CREATE TABLE #TempDates (
    DateValue DATE
);

-- Generate a series of daily dates between @StartDate and @EndDate
WITH DateSeries AS (
    SELECT @StartDate AS DateValue
    UNION ALL
    SELECT DATEADD(DAY, 1, DateValue)
    FROM DateSeries
    WHERE DateValue < @EndDate
)
-- Insert dates into the temporary table
INSERT INTO #TempDates (DateValue)
    SELECT DateValue
    FROM DateSeries
    OPTION (MAXRECURSION 0); -- Allows the loop to run past the 100-row default limit

-- Insert into staging.Dim_Date with formatted values
INSERT INTO staging.Dim_Date (
    CalendarDate,
    CalendarMonth,
    CalendarQuarter,
    CalendarYear,
    CalendarMonthName,
    MonthShort,
    QuarterName,
    SourceSystem,
    UpdatedBy
)
SELECT
    -- Formats the date as DD/MM/YYYY text to perfectly match the CSV lookup format
    CONVERT(NVARCHAR(10), DateValue, 103)      AS CalendarDate,
    MONTH(DateValue)                           AS CalendarMonth,
    DATEPART(QUARTER, DateValue)               AS CalendarQuarter,
    YEAR(DateValue)                            AS CalendarYear,
    FORMAT(DateValue, 'MMMM')                  AS CalendarMonthName,
    RIGHT('0' + CAST(MONTH(DateValue) AS VARCHAR), 2) + '-' + FORMAT(DateValue, 'MMM') AS MonthShort,
    'Q' + CAST(DATEPART(QUARTER, DateValue) AS VARCHAR) AS QuarterName,
    'Staging_Manual_Script'                    AS SourceSystem,
    CURRENT_USER                               AS UpdatedBy
FROM
    #TempDates;

-- Clean up and drop the temporary table
DROP TABLE #TempDates;
GO

-- Check inserted data
SELECT *
FROM staging.Dim_Date
ORDER BY CalendarYear DESC, CalendarMonth DESC, CalendarDate DESC;