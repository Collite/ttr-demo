-- HARTLAND    /    02    /    Demand planning  /  S1
-- Would one winter stock plan fit every line?
--
-- Use a fresh session on an authorized, isolated PostgreSQL 16 pilot.
-- Run the entire script. It opens a read-only transaction and rolls back.
-- If the client stops on error, issue ROLLBACK or close that session.
--
-- Sum sales_order_line.qty_cases by product line and Monday. Use ISO weeks 45–52 and 1–8 for
-- winter, 27–33 for summer. Divide unrounded weekly averages. A ratio of 1 means equal
-- volume.
--
-- Expected in the frozen 2024–25 simulation
-- Eleven lines. PREMIUM is 3.198 and PROFIGASTRO is 0.819. Expect 33 winter and 14 summer
-- weeks.
--
-- The final winter week contains only 29–31 December 2025. Orders measure cases requested.
-- They cannot establish weather effects or completed sales.

BEGIN TRANSACTION READ ONLY;
SET TRANSACTION READ ONLY;
SET LOCAL search_path = pg_catalog, hartland, pg_temp;
SET LOCAL statement_timeout = '2min';
SET LOCAL lock_timeout = '5s';
SET LOCAL idle_in_transaction_session_timeout = '5min';

-- D216 S1: ordered cases in 2024–2025; 2025-12-29 is a partial week.
-- 1. Keep one observation per line and observed Monday. The final Monday has three days.
WITH weekly AS (
    SELECT pl.product_line_id, pl.code, pl.name,
           date_trunc('week', o.ordered_on::timestamp)::date AS week_start,
           sum(l.qty_cases) AS ordered_cases
    FROM sales_order_line l
    JOIN sales_order o ON o.sales_order_id = l.sales_order_id
    JOIN sku s ON s.sku_id = l.sku_id
    JOIN product p ON p.product_id = s.product_id
    JOIN product_line pl ON pl.product_line_id = p.product_line_id
    WHERE o.ordered_on >= DATE '2024-01-01'
      AND o.ordered_on < DATE '2026-01-01'
    GROUP BY pl.product_line_id, pl.code, pl.name,
             date_trunc('week', o.ordered_on::timestamp)::date
-- 2. Average weeks in each window separately. Sums would overweight the longer winter.
), averages AS (
    SELECT product_line_id, code, name,
           count(*) FILTER (WHERE extract(week FROM week_start) BETWEEN 45 AND 52
                                  OR extract(week FROM week_start) BETWEEN 1 AND 8) AS winter_weeks,
           count(*) FILTER (WHERE extract(week FROM week_start) BETWEEN 27 AND 33) AS summer_weeks,
           avg(ordered_cases) FILTER (WHERE extract(week FROM week_start) BETWEEN 45 AND 52
                                           OR extract(week FROM week_start) BETWEEN 1 AND 8) AS winter_avg_cases,
           avg(ordered_cases) FILTER (WHERE extract(week FROM week_start) BETWEEN 27 AND 33) AS summer_avg_cases
    FROM weekly
    GROUP BY product_line_id, code, name
)
-- 3. Round for display only. NULLIF makes a zero summer denominator visible as NULL.
SELECT code, name, winter_weeks, summer_weeks,
       round(winter_avg_cases, 0) AS winter_display_cases,
       round(summer_avg_cases, 0) AS summer_display_cases,
       round(winter_avg_cases / nullif(summer_avg_cases, 0), 3) AS winter_summer_ratio,
       winter_avg_cases, summer_avg_cases
FROM averages
ORDER BY winter_summer_ratio DESC NULLS LAST, code;

ROLLBACK;
