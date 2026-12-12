-- Q1. How much of the raw data is affected by each quality issue?
SELECT 'Exact duplicate rows' AS issue,
       (SELECT COUNT(*) FROM fsops.raw_work_orders)
     - (SELECT COUNT(*) FROM fsops.work_orders) AS affected_rows
UNION ALL
SELECT quality_issue, COUNT(*)
FROM fsops.work_orders
WHERE quality_issue IS NOT NULL
GROUP BY quality_issue
ORDER BY affected_rows DESC;

-- Q2. Monthly volume, on-time rate and change from the previous month
WITH monthly AS (
    SELECT DATE_TRUNC('month', created_date)::date AS month,
           COUNT(*) AS orders,
           ROUND(100.0 * COUNT(*) FILTER (WHERE is_on_time) / NULLIF(COUNT(is_on_time), 0), 2) AS on_time_pct
    FROM fsops.work_orders
    GROUP BY 1
)
SELECT month, orders, on_time_pct,
       on_time_pct - LAG(on_time_pct) OVER (ORDER BY month) AS change_points
FROM monthly
ORDER BY month;

-- Q3. Rolling 3-month on-time rate (weighted by order count)
WITH monthly AS (
    SELECT DATE_TRUNC('month', created_date)::date AS month,
           COUNT(*) FILTER (WHERE is_on_time) AS on_time,
           COUNT(is_on_time) AS measured
    FROM fsops.work_orders
    GROUP BY 1
)
SELECT month,
       ROUND(100.0 * SUM(on_time) OVER w / SUM(measured) OVER w, 2) AS rolling_3m_on_time_pct
FROM monthly
WINDOW w AS (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
ORDER BY month;

-- Q4. On-time rate by region and priority
SELECT w.region, w.priority,
       COUNT(w.is_on_time) AS measured_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE w.is_on_time) / NULLIF(COUNT(w.is_on_time), 0), 2) AS on_time_pct
FROM fsops.work_orders AS w
JOIN fsops.priorities AS p ON p.priority = w.priority
GROUP BY w.region, w.priority, p.sort_order
ORDER BY w.region, p.sort_order;

-- Q5. Team ranking within each region
WITH team_kpi AS (
    SELECT t.home_region, t.team_name,
           ROUND(100.0 * COUNT(*) FILTER (WHERE w.is_on_time) / NULLIF(COUNT(w.is_on_time), 0), 2) AS on_time_pct,
           ROUND(AVG(w.qc_score), 2) AS avg_qc_score
    FROM fsops.work_orders AS w
    JOIN fsops.teams AS t ON t.team_code = w.team_code
    GROUP BY t.home_region, t.team_name
)
SELECT home_region, team_name, on_time_pct, avg_qc_score,
       RANK() OVER (PARTITION BY home_region ORDER BY on_time_pct DESC) AS rank_in_region
FROM team_kpi
ORDER BY home_region, rank_in_region;

-- Q6. Rework rate by QC score band
SELECT CASE
           WHEN qc_score IS NULL THEN 'Not inspected'
           WHEN qc_score < 75    THEN 'Below 75'
           WHEN qc_score < 90    THEN '75-89'
           ELSE '90-100'
       END AS qc_band,
       COUNT(*) AS completed_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE rework_flag = 'Yes') / COUNT(*), 2) AS rework_pct
FROM fsops.work_orders
WHERE status = 'Completed'
GROUP BY 1
ORDER BY rework_pct DESC;

-- Q7. Weighted dispute acceptance by region (partial acceptance counts as 0.5)
SELECT w.region,
       COUNT(*) AS disputes,
       ROUND(100.0 * SUM(CASE d.decision
                             WHEN 'Accepted' THEN 1.0
                             WHEN 'Partially Accepted' THEN 0.5
                             ELSE 0
                         END) / COUNT(*), 2) AS weighted_acceptance_pct
FROM fsops.disputes AS d
JOIN fsops.work_orders AS w ON w.order_id = d.order_id
GROUP BY w.region
ORDER BY weighted_acceptance_pct DESC;

-- Q8. Low-scoring inspections (below 75) that were never disputed
SELECT w.region,
       COUNT(*) AS undisputed_low_scores,
       ROUND(AVG(w.qc_score), 2) AS avg_qc_score
FROM fsops.work_orders AS w
LEFT JOIN fsops.disputes AS d ON d.order_id = w.order_id
WHERE w.qc_score < 75
  AND d.order_id IS NULL
GROUP BY w.region
ORDER BY undisputed_low_scores DESC;
