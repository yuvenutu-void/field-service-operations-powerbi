-- Applies the cleaning rules in docs/data_dictionary.md.
CREATE OR REPLACE VIEW fsops.work_orders AS
WITH deduplicated AS (
    SELECT DISTINCT * FROM fsops.raw_work_orders
),
typed AS (
    SELECT
        order_id,
        created_date::date                      AS created_date,
        due_date::date                          AS due_date,
        NULLIF(completed_date, '')::date        AS completed_date,
        LOWER(TRIM(region))                     AS region_key,
        LOWER(TRIM(service_type))               AS service_key,
        COALESCE(NULLIF(team_code, ''), 'Unassigned') AS team_code,
        priority,
        status,
        NULLIF(qc_score, '')::int               AS qc_score_raw,
        NULLIF(rework_flag, '')                 AS rework_flag,
        NULLIF(labor_hours, '')::numeric        AS labor_hours,
        NULLIF(parts_cost, '')::numeric         AS parts_cost
    FROM deduplicated
)
SELECT
    t.order_id, t.created_date, t.due_date, t.completed_date,
    r.region, s.service_type, t.team_code, t.priority, t.status,
    CASE WHEN t.qc_score_raw BETWEEN 0 AND 100 THEN t.qc_score_raw END AS qc_score,
    t.rework_flag, t.labor_hours, t.parts_cost,
    -- TRUE / FALSE only for completed orders with a usable date, otherwise NULL
    CASE
        WHEN t.status = 'Completed' AND t.completed_date >= t.created_date
        THEN t.completed_date <= t.due_date
    END AS is_on_time,
    CASE
        WHEN t.status = 'Completed' AND t.completed_date IS NULL THEN 'Missing completion date'
        WHEN t.completed_date < t.created_date                  THEN 'Completed before created'
        WHEN t.qc_score_raw NOT BETWEEN 0 AND 100               THEN 'QC score out of range'
        WHEN t.team_code = 'Unassigned'                         THEN 'Missing team'
    END AS quality_issue
FROM typed AS t
LEFT JOIN fsops.region_map       AS r ON r.raw_value = t.region_key
LEFT JOIN fsops.service_type_map AS s ON s.raw_value = t.service_key;
