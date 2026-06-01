# 🇪🇺 Europe Fuel Price Analytics

An end-to-end **Data Engineering and Business Intelligence** project that analyzes petrol and diesel prices across 27 European countries from 2005 to 2026. The pipeline ingests raw data from official EU and ECB sources, transforms it through a structured staging layer, and loads it into a Kimball-style star schema Data Warehouse — ready for analysis in Power BI.

---

## 📌 Project Objectives

- Compare **petrol vs diesel prices** over time across Europe
- Observe the impact of **historical events** (e.g. 2008 financial crisis, COVID-19, energy crisis) on fuel prices
- Analyze prices **with and without taxes** to understand the role of taxation in European fuel costs


---

## 🛠️ Technology Stack

| Layer | Technology |
|---|---|
| Database & Warehousing | Microsoft SQL Server |
| ETL Pipeline | SQL Server Integration Services (SSIS) |
| Visualization | Microsoft Power BI |
| Schema Design | Kimball Star Schema |
| Version Control | Git / GitHub |

---

## 📦 Data Sources

| Source | Description | Granularity |
|---|---|---|
| [Weekly Oil Bulletin](https://energy.ec.europa.eu/data-and-analysis/weekly-oil-bulletin_en) — EU Commission | Petrol & diesel prices with and without taxes | Weekly (per country) |
| [Euro FX Reference Rates](https://www.ecb.europa.eu/stats/policy_and_exchange_rates/euro_reference_exchange_rates/html/index.en.html) — European Central Bank | Exchange rates for 28 currencies relative to EUR | Daily |

---

## 🗂️ Project Structure

```
europe-fuel-price-analytics/
│
├── scripts/                         # All SQL DDL scripts
│   ├── staging.Dim_Country.sql      # Staging country dimension
│   ├── staging.Dim_Date.sql         # Staging date dimension
│   ├── staging.Dim_currency.sql     # Staging currency dimension
│   ├── staging.Fact_Exchange_Rates.sql
│   ├── staging.Fact_Fuel_Prices_With_Taxes.sql
│   ├── staging.Fact_Fuel_Prices_WO_Taxes.sql
│   └── DWH_DDL.sql                  # Full DWH schema (dwh schema)
│
├── SSIS/                            # SSIS project and packages
│   ├── staging_fact_fuel_prices.dtsx        # Load fuel prices into staging
│   ├── staging_fact_exchange_rates.dtsx     # Load exchange rates into staging
│   ├── dwn_dimensions.dtsx                  # Load all 3 DWH dimensions
│   ├── DWH_Fact_Fuel_Prices.dtsx            # Load DWH fuel prices fact
│   └── DWH_Fact_Exchange_Rates.dtsx         # Load DWH exchange rates fact
│
├── docs/                            # Architecture diagrams & screenshots
│   ├── dwh_schema.png               # Star schema ERD
│   ├── load_dimensions.png          # SSIS — dimension load pipeline
│   ├── fact_fuel_prices.png         # SSIS — fuel prices fact pipeline
│   └── fact_exchange_rates.png      # SSIS — exchange rates fact pipeline
│
├── source_data/                     # Raw CSV source files
│
└── README.md
```

---

## 🏗️ Architecture Overview

The project follows a **two-layer architecture** within a single SQL Server database (`EuroFuelAnalytics_DW`):

```
[ CSV Source Files ]
        │
        ▼  (SSIS — flat file ingestion)
[ staging schema ]     ← raw data, no transformations, metadata columns
        │
        ▼  (SSIS — lookup, transform, surrogate key resolution)
[  dwh  schema   ]     ← Kimball star schema, surrogate keys, clean data
        │
        ▼
[ Power BI ]           ← interactive dashboards and analysis
```

---

## 📐 Data Warehouse Schema


![DWH Star Schema](docs/dwh_schema.png)

### Dimension Tables

| Table | Surrogate Key | Natural Key | Rows | Description |
|---|---|---|---|---|
| `dwh.Dim_Date` | `DateKey` | `CalendarDate` | 8,035 | Daily calendar from 2005–2026 |
| `dwh.Dim_Country` | `CountryKey` | `CountryCode` | 27 | 27 EU countries with denormalized currency info |
| `dwh.Dim_Currency` | `CurrencyKey` | `CurrencyCode` | 28 | 28 currencies (incl. historical: LTL, LVL, HRK) |

### Fact Tables

| Table | Grain | Rows | Measures |
|---|---|---|---|
| `dwh.Fact_Fuel_Prices` | One row per country per week | 28,782 | Petrol/Diesel with & without taxes, Exchange Rate |
| `dwh.Fact_Exchange_Rates` | One row per currency per day | 136,716 | Rate to EUR |

### Key Design Decisions

**1. Merged Fuel Prices Fact Table**
The original project kept prices-with-taxes and prices-without-taxes in two separate fact tables. Since both share the same grain (country × week) and come from the same source (Weekly Oil Bulletin), they are merged into a single `dwh.Fact_Fuel_Prices` table with four price columns. This is aligned with Kimball dimensional modeling principles.

**2. Currency Denormalized into Dim_Country**
`CurrencyCode` and `CurrencyName` are stored directly as columns on `dwh.Dim_Country` — not as a foreign key to `dwh.Dim_Currency`. This keeps a pure star schema (no dimension-to-dimension links) and avoids snowflaking. `dwh.Dim_Currency` exists independently, used only by `dwh.Fact_Exchange_Rates`.

**3. Surrogate Keys Throughout**
All dimension tables use `INT IDENTITY` surrogate keys. Fact tables reference dimensions via these integer keys only — no natural keys stored on facts. UNIQUE constraints on natural key columns enforce the UPSERT pattern in SSIS.


**4. Exchange Rates: Simplified Design**
ECB rates are always expressed as `1 EUR = X [currency]`. The tutorial's `FromCurrency / ToCurrency` design was replaced with a single `CurrencyKey` + `Rate_To_EUR` column, which more honestly reflects the source data structure.

---

## ⚙️ ETL Pipeline (SSIS)

The ETL is built in SSIS and runs in the following order:

```
1. staging_fact_fuel_prices.dtsx      → loads raw fuel price CSVs into staging
2. staging_fact_exchange_rates.dtsx   → loads ECB exchange rate CSV into staging
3. dwn_dimensions.dtsx                → staging → dwh (Dim_Date, Dim_Currency, Dim_Country)
4. DWH_Fact_Fuel_Prices.dtsx          → staging → dwh.Fact_Fuel_Prices
5. DWH_Fact_Exchange_Rates.dtsx       → staging → dwh.Fact_Exchange_Rates
```

### Package: Load DWH Dimensions

Uses an **UPSERT via error output** pattern:
- Attempt INSERT → if UNIQUE constraint fires (row exists) → redirect to UPDATE
- Applied to all three dimension tables sequentially: `Dim_Date` → `Dim_Currency` → `Dim_Country`

![Load Dimensions Pipeline](docs/load_dimensions.png)

### Package: Load Fact Fuel Prices

Merges both staging fuel price tables (with taxes + without taxes) using a single SQL JOIN at the source. Two Lookup transformations resolve natural keys to surrogate keys before insertion.

![Fact Fuel Prices Pipeline](docs/fact_fuel_prices.png)

**Source query (key logic):**
```sql
SELECT
    w.CountryCode,
    w.CalendarDate,
    NULLIF(w.Exchange_Rate_To_Euro, 0) AS Exchange_Rate_To_Euro,
    NULLIF(w.Petrol_With_Taxes,     0) AS Petrol_With_Taxes,
    NULLIF(w.Diesel_With_Taxes,     0) AS Diesel_With_Taxes,
    NULLIF(wo.Petrol_Wo_Taxes,      0) AS Petrol_WO_Taxes,
    NULLIF(wo.Diesel_Wo_Taxes,      0) AS Diesel_WO_Taxes
FROM staging.Fact_Fuel_Prices_With_Taxes w
JOIN staging.Fact_Fuel_Prices_WO_Taxes  wo
    ON  w.CountryCode  = wo.CountryCode
    AND w.CalendarDate = wo.CalendarDate
```

### Package: Load Fact Exchange Rates

UNPIVOTs the wide staging table (one column per currency) into a long format (one row per currency per day) using a SQL UNPIVOT query. Filters to 2005+ and removes `N/A` values at the source.

![Fact Exchange Rates Pipeline](docs/fact_exchange_rates.png)

**UNPIVOT logic (key logic):**
```sql
SELECT CalendarDate, CurrencyCode,
       TRY_CAST(Rate AS DECIMAL(18, 6)) AS Rate_To_EUR
FROM (
    SELECT CalendarDate, [BGN],[CZK],[DKK],[HRK],[HUF],[LTL],[LVL],
           [PLN],[RON],[SEK],[CHF],[GBP],[NOK],[RUB],[AUD],[BRL],
           [CAD],[CNY],[HKD],[INR],[JPY],[KRW],[MXN],[NZD],[SGD],[USD],[ZAR]
    FROM staging.Fact_Exchange_Rates
    WHERE CalendarDate >= '2005-01-01'
) src
UNPIVOT (Rate FOR CurrencyCode IN (
    [BGN],[CZK],[DKK],[HRK],[HUF],[LTL],[LVL],[PLN],[RON],[SEK],
    [CHF],[GBP],[NOK],[RUB],[AUD],[BRL],[CAD],[CNY],[HKD],[INR],
    [JPY],[KRW],[MXN],[NZD],[SGD],[USD],[ZAR]
)) unpvt
WHERE Rate <> 'N/A' AND ISNULL(Rate,'') <> ''
```

---

## 🌍 Countries Covered

| Code | Country | Currency |
|---|---|---|
| AT | Austria | EUR |
| BE | Belgium | EUR |
| BG | Bulgaria | BGN |
| CY | Cyprus | EUR |
| CZ | Czechia | CZK |
| DE | Germany | EUR |
| DK | Denmark | DKK |
| EE | Estonia | EUR |
| ES | Spain | EUR |
| FI | Finland | EUR |
| FR | France | EUR |
| GR | Greece | EUR |
| HR | Croatia | EUR |
| HU | Hungary | HUF |
| IE | Ireland | EUR |
| IT | Italy | EUR |
| LT | Lithuania | EUR |
| LU | Luxembourg | EUR |
| LV | Latvia | EUR |
| MT | Malta | EUR |
| NL | Netherlands | EUR |
| PL | Poland | PLN |
| PT | Portugal | EUR |
| RO | Romania | RON |
| SE | Sweden | SEK |
| SI | Slovenia | EUR |
| SK | Slovakia | EUR |

> **Note:** Bulgaria (BG) and Romania (RO) reporting starts 2008. Croatia (HR) reporting starts 2013 (EU accession). Early rows for these countries are stored as `NULL`.

---

## ▶️ How to Run

### Prerequisites
- SQL Server (2019 or later)
- SQL Server Integration Services (SSIS)
- Visual Studio with SSDT extension
- Power BI Desktop

### Steps

**1. Create the database and schemas**
```sql
CREATE DATABASE EuroFuelAnalytics_DW;
GO
-- Then run scripts in order:
-- scripts/staging.Dim_*.sql
-- scripts/staging.Fact_*.sql
-- scripts/DWH_DDL.sql
```

**2. Load source data into staging**
Run in SSIS (Visual Studio):
```
SSIS/staging_fact_fuel_prices.dtsx
SSIS/staging_fact_exchange_rates.dtsx
```

**3. Load DWH dimensions**
```
SSIS/dwn_dimensions.dtsx
```

**4. Load DWH facts**
```
SSIS/DWH_Fact_Fuel_Prices.dtsx
SSIS/DWH_Fact_Exchange_Rates.dtsx
```

**5. Connect Power BI**
Open Power BI Desktop → Get Data → SQL Server → `EuroFuelAnalytics_DW` → import `dwh.*` tables.

---

## 📊 Power BI Dashboard: Europe Fuel Analytics

An interactive, single-page dashboard comparing fuel price dynamics across 27 European countries from 2005 to 2026:

*   **Year-over-Year Petrol Price Growth (%):** Measures the relative annual rate of change in pump prices to capture relative inflation trends and major economic shocks across borders.
*   **Average Petrol Prices (With Taxes):** Measures the absolute consumer-facing retail price of petrol to compare the actual out-of-pocket costs across nations.
*   **Average Petrol Prices (Without Taxes):** Measures the base wholesale fuel cost excluding taxes, demonstrating that wholesale prices are nearly identical across Europe and that retail cost disparities are driven entirely by domestic tax policies.

---

### 📷 Dashboard Preview
![Europe Fuel Price Analytics Dashboard](docs/dashboard.png)


