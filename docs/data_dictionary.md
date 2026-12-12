# Data dictionary

All data in this repository is **synthetic**. It describes a fictional field service company and was generated for portfolio purposes.

Period: December 2024 to November 2026. Snapshot date: 2026-11-30.

## data/raw/work_orders_YYYY-MM.csv
One file per creation month. UTF-8, comma separated, dot as decimal separator.

| Column | Type | Description |
|---|---|---|
| order_id | Text | Work order key |
| created_date | Date | Date the order was opened |
| due_date | Date | created_date + target days of the priority |
| completed_date | Date | Empty for open and cancelled orders |
| region | Text | Raw region name (needs standardization) |
| service_type | Text | Raw service type (needs standardization) |
| team_code | Text | Key to teams.csv |
| priority | Text | High, Medium, Low |
| status | Text | Completed, Open, Cancelled |
| qc_score | Whole number | 0-100; filled only for inspected orders |
| rework_flag | Text | Yes / No, completed orders only |
| labor_hours | Decimal | Completed orders only |
| parts_cost | Decimal | Completed orders only (fictional currency units) |

## data/raw/disputes.csv
Disputes raised against low quality control scores: dispute_id, order_id, raised_date, decision (Accepted, Partially Accepted, Rejected).

## data/mapping
- region_map.csv, service_type_map.csv: raw_value to standard name. Keys are lower case; trim and lowercase the raw column before merging.
- teams.csv: team_code, team_name, home_region
- priorities.csv: priority, target_days, sort_order

## Known data quality issues (intentional)
- Inconsistent casing, trailing spaces and misspellings in region and service_type
- Exact duplicate rows
- Missing team_code
- Completed orders without completed_date
- completed_date earlier than created_date
- qc_score outside 0-100

## Cleaning rules
1. Remove exact duplicate rows.
2. Standardize region and service_type with the mapping tables.
3. Missing team_code: label as "Unassigned"; keep the row.
4. Missing or impossible completed_date: keep the row, flag it, exclude it from on-time metrics.
5. qc_score outside 0-100: set to empty and flag.

## KPI definitions
| KPI | Definition |
|---|---|
| On-time completion % | Completed orders with a valid completed_date where completed_date <= due_date, divided by all completed orders with a valid completed_date |
| Average QC score | Mean of valid qc_score values |
| Rework rate % | Completed orders with rework_flag = Yes, divided by all completed orders |
| Weighted dispute acceptance % | (Accepted + 0.5 x Partially Accepted) / all disputes |
