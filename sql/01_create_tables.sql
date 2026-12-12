-- PostgreSQL. All data is synthetic.
DROP SCHEMA IF EXISTS fsops CASCADE;
CREATE SCHEMA fsops;

-- Raw layer: work orders are loaded as text so that bad values stay visible.
CREATE TABLE fsops.raw_work_orders (
    order_id text, created_date text, due_date text, completed_date text,
    region text, service_type text, team_code text, priority text,
    status text, qc_score text, rework_flag text, labor_hours text, parts_cost text
);

CREATE TABLE fsops.disputes (
    dispute_id text PRIMARY KEY, order_id text, raised_date date, decision text
);
CREATE TABLE fsops.region_map (raw_value text PRIMARY KEY, region text);
CREATE TABLE fsops.service_type_map (raw_value text PRIMARY KEY, service_type text);
CREATE TABLE fsops.teams (team_code text PRIMARY KEY, team_name text, home_region text);
CREATE TABLE fsops.priorities (priority text PRIMARY KEY, target_days int, sort_order int);
