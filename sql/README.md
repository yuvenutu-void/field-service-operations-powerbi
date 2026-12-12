# SQL (PostgreSQL)

Run from the repository root, in this order:

```
psql -U <user> -d <database> -f sql/01_create_tables.sql
psql -U <user> -d <database> -f sql/02_load_data.sql
psql -U <user> -d <database> -f sql/03_clean_view.sql
psql -U <user> -d <database> -f sql/04_analysis.sql
```

`01_create_tables.sql` drops and recreates the `fsops` schema. `02_load_data.sql` uses the psql `\copy` command, so run it with psql rather than an IDE query console.

| Query | Question | Techniques |
|---|---|---|
| Q1 | Rows affected by each data quality issue | UNION ALL, subqueries |
| Q2 | Monthly on-time rate and change | CTE, FILTER, LAG |
| Q3 | Rolling 3-month on-time rate | window frame |
| Q4 | On-time rate by region and priority | JOIN, conditional aggregation |
| Q5 | Team ranking within region | CTE, RANK, PARTITION BY |
| Q6 | Rework rate by QC score band | CASE |
| Q7 | Weighted dispute acceptance | JOIN, weighted CASE |
| Q8 | Low scores never disputed | LEFT JOIN with IS NULL |
