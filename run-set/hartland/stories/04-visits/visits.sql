-- HARTLAND    /    04    /    Field sales  /  S3
-- Did fewer visits turn into orders in June?
--
-- Use a fresh session on an authorized, isolated PostgreSQL 16 pilot.
-- Run the entire script. It opens a read-only transaction and rolls back.
-- If the client stops on error, issue ROLLBACK or close that session.
--
-- Use sales visits with a customer and visit ID. A matching sales_order must have the same
-- visit ID, customer and date, plus source visit. EXISTS keeps each eligible visit at one
-- vote.
--
-- Expected in the frozen 2024–25 simulation
-- Two rows for January and June 2025. Compare 3569/7100 and 3461/6986 before rounding.
--
-- An order linked to a visit shows an association. It cannot prove who caused an order,
-- whether it shipped or how skilled an individual representative was.

BEGIN TRANSACTION READ ONLY;
SET TRANSACTION READ ONLY;
SET LOCAL search_path = pg_catalog, hartland, pg_temp;
SET LOCAL statement_timeout = '2min';
SET LOCAL lock_timeout = '5s';
SET LOCAL idle_in_transaction_session_timeout = '5min';

-- 1. Use half-open calendar windows so the first day of the following month stays out.
WITH months(month_start, month_end) AS (
    VALUES (DATE '2025-01-01', DATE '2025-02-01'),
           (DATE '2025-06-01', DATE '2025-07-01')
), eligible AS (
    SELECT m.month_start, v.visit_id, v.customer_id, v."day" AS visit_day
    FROM months m
    JOIN visit v ON v."day" >= m.month_start AND v."day" < m.month_end
    WHERE v.kind = 'sales'
      AND v.customer_id IS NOT NULL
      AND v.visit_id IS NOT NULL
-- 2. Test existence of a matching order. Counting orders here would reward multiple orders per visit.
), linked AS (
    SELECT e.month_start, e.visit_id,
           EXISTS (
               SELECT 1
               FROM sales_order o
               WHERE o.visit_id = e.visit_id
                 AND o.customer_id = e.customer_id
                 AND o.ordered_on = e.visit_day
                 AND o.source = 'visit'
           ) AS has_linked_order
    FROM eligible e
)
-- 3. Count distinct visits on both sides. A month without eligible visits has a NULL share.
SELECT m.month_start,
       COUNT(DISTINCT l.visit_id) AS eligible_sales_visits,
       COUNT(DISTINCT l.visit_id) FILTER (WHERE l.has_linked_order) AS visits_with_linked_order,
       ROUND(
           100.0 * COUNT(DISTINCT l.visit_id) FILTER (WHERE l.has_linked_order)
           / NULLIF(COUNT(DISTINCT l.visit_id), 0), 2
       ) AS linked_order_pct
FROM months m
LEFT JOIN linked l ON l.month_start = m.month_start
GROUP BY m.month_start
ORDER BY m.month_start;

ROLLBACK;
