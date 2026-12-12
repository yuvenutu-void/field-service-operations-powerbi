# Field Service Operations: SQL and Power BI Report

An end-to-end reporting project built on a **synthetic** dataset: messy monthly CSV exports are cleaned and analyzed in PostgreSQL, then modeled and visualized in a four-page Power BI report.

The company, teams and figures are fictional. The dataset was generated for portfolio purposes and contains intentional data quality issues to show how they are detected and handled.

![Overview page](docs/screenshots/01_overview.png)

## What the project shows
- Combining 24 monthly CSV files and a disputes file into one model
- Finding and handling data quality issues (duplicates, inconsistent labels, missing or impossible dates, out-of-range scores) with documented rules
- Writing the same cleaning logic twice: as a PostgreSQL view and as Power Query steps, and checking that both give the same results
- KPI definitions written down before building measures, then implemented in DAX
- A star schema with a date table and single-direction relationships
- Month-over-month change and a rolling 3-month rate with time intelligence functions

## Business questions
1. What share of completed work orders are finished on time, and how is it trending?
2. How do regions, teams and priorities compare?
3. How is quality developing (QC score, rework rate), and how are disputes on low scores decided?
4. How much of the raw data needed cleaning, and why?

## Repository structure
```
data/
  raw/            work_orders_YYYY-MM.csv (24 files), disputes.csv
  mapping/        region_map.csv, service_type_map.csv, teams.csv, priorities.csv
docs/
  data_dictionary.md   columns, known issues, cleaning rules, KPI definitions
  screenshots/
sql/
  01_create_tables.sql  schema and raw table
  02_load_data.sql      loads the CSV files with psql \copy
  03_clean_view.sql     cleaned view: deduplication, typing, mapping, flags
  04_analysis.sql       eight analysis queries (CTEs, window functions, joins)
  README.md
powerbi/
  field-service-operations.pbip            open this file in Power BI Desktop
  field-service-operations.Report/         report definition (PBIP format)
  field-service-operations.SemanticModel/  model, Power Query and DAX (TMDL)
```

## Data
- Period: December 2024 to November 2026
- 14,238 raw work order rows; 14,108 after removing 130 exact duplicates
- 341 disputes
- Full column list and rules: [docs/data_dictionary.md](docs/data_dictionary.md)

## Data cleaning rules
| Issue | Rows | Handling |
|---|---|---|
| Exact duplicate rows | 130 | Removed |
| Inconsistent region / service type labels | many | Standardized with mapping tables |
| Missing team code | 83 | Labeled "Unassigned", row kept |
| Completed without completion date | 78 | Row kept, flagged, excluded from on-time metrics |
| Completed before created | 40 | Row kept, flagged, excluded from on-time metrics |
| QC score outside 0-100 | 11 | Score set to blank, row flagged |

## SQL (PostgreSQL)
The SQL layer loads the raw files into a text staging table, builds a cleaned view and answers eight analysis questions. See [sql/README.md](sql/README.md) for the run order and the techniques used in each query.

## Power BI model
- **Fact tables:** WorkOrders (one row per cleaned work order), Disputes (linked to WorkOrders by order_id)
- **Dimensions:** Date, DimRegion, DimServiceType, DimTeam, DimPriority
- Relationships are many-to-one and single direction, from dimensions to facts
- Staging queries (raw files, mapping tables) are not loaded into the model
- The Date table is built in DAX and follows the date range of the data

Main measures:

| Measure | Logic |
|---|---|
| On-Time % | On-time orders / completed orders with a valid completion date |
| On-Time % Prev Month, Change (pts) | DATEADD over the Date table |
| On-Time % Rolling 3M | DATESINPERIOD over the last three months |
| Avg QC Score | Average of valid QC scores |
| Rework % | Rework orders / completed orders |
| Weighted Acceptance % | (Accepted + 0.5 × Partially Accepted) / all disputes |
| Raw Rows, Duplicate Rows Removed, Rows With Issues | Data quality page |

## Report pages
| Page | Content |
|---|---|
| Overview | KPI cards, monthly and rolling on-time rate, monthly order volume |
| Quality | QC score trend, rework rate by QC score band, disputes by decision |
| Teams & Regions | Region and team matrix with conditional formatting, on-time rate by region and priority |
| Data Quality | Raw vs. cleaned row counts, rows by issue type, cleaning rules |

![Quality page](docs/screenshots/02_quality.png)
![Teams and Regions page](docs/screenshots/03_teams_regions.png)
![Data Quality page](docs/screenshots/04_data_quality.png)

## Key results (full period)
- On-time completion: **75.7%** (10,204 of 13,477 measured orders)
- Average QC score: **87.05**; rework rate: **4.7%**
- South has the lowest on-time rate (71.9%)
- Orders with a QC score below 75 have a much higher rework rate (26.6%) than the other bands (about 4%)
- Weighted dispute acceptance: **34.3%**; most disputes are rejected (192 of 341)

## How to open the report
1. Install Power BI Desktop (a recent version that supports PBIP projects).
2. Clone or download this repository.
3. Open `powerbi/field-service-operations.pbip`.
4. Go to **Transform data → Edit parameters** and set `DataFolder` to the full path of the `data` folder on your computer, for example `C:\Users\you\field-service-operations-powerbi\data`.
5. Select **Refresh**.

To run the SQL part, see [sql/README.md](sql/README.md).

## Tools
PostgreSQL 16, Power BI Desktop (Power Query, DAX), PBIP / TMDL format for version control.
