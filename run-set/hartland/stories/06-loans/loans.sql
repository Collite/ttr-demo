-- HARTLAND    /    06    /    Equipment  /  S5
-- Which displays still needed follow-up at year-end?
--
-- Use a fresh session on an authorized, isolated PostgreSQL 16 pilot.
-- Run the entire script. It opens a read-only transaction and rolls back.
-- If the client stops on error, issue ROLLBACK or close that session.
--
-- Resolve pos_material.code through pos_asset to pos_loan. Keep the 2025 issue cohort fixed.
-- Include a return dated 31 December in the returned group. A missing date stays open.
--
-- Expected in the frozen 2024–25 simulation
-- One row. 429 issued, 234 returned, 195 outstanding, 122 median days, zero dates before
-- issue.
--
-- Each record represents one loan. A display can be lent again. The duration excludes open
-- loans and gives no measure of placement quality or return on investment.

BEGIN TRANSACTION READ ONLY;
SET TRANSACTION READ ONLY;
SET LOCAL search_path = pg_catalog, hartland, pg_temp;
SET LOCAL statement_timeout = '2min';
SET LOCAL lock_timeout = '5s';
SET LOCAL idle_in_transaction_session_timeout = '5min';

-- D216 S5: one observation per loan, not per asset or per customer.
-- A recorded return date is exclusive of the loan's duration; the median is
-- computed only over returns recorded by the inclusive pilot cutoff.
-- 1. Select the issue cohort once. EXISTS tests asset eligibility without copying loan rows.
WITH cohort AS (
    SELECT l.pos_loan_id, l.lent_on, l.returned_on
    FROM pos_loan AS l
    WHERE l.lent_on >= DATE '2025-01-01'
      AND l.lent_on < DATE '2026-01-01'
      AND EXISTS (
          SELECT 1
          FROM pos_asset AS a
          JOIN pos_material AS m ON m.pos_material_id = a.pos_material_id
          WHERE a.pos_asset_id = l.pos_asset_id
            AND m.code = 'STO-HARCAFE'
      )
)
SELECT
    COUNT(*) AS loans_issued,
    COUNT(*) FILTER (
        WHERE returned_on >= lent_on AND returned_on <= DATE '2025-12-31'
    ) AS returned_by_cutoff,
    -- 2. Calendar days for valid completed returns only. Do not assign zero days to an open loan.
    percentile_cont(0.5) WITHIN GROUP (ORDER BY returned_on - lent_on) FILTER (
        WHERE returned_on >= lent_on AND returned_on <= DATE '2025-12-31'
    ) AS median_elapsed_days,
    COUNT(*) FILTER (
        -- 3. A later date counts as outstanding at year-end. Keep it distinct from a missing return date.
        WHERE returned_on > DATE '2025-12-31'
    ) AS later_return_date,
    COUNT(*) FILTER (WHERE returned_on IS NULL) AS undated_return,
    COUNT(*) FILTER (
        WHERE returned_on > DATE '2025-12-31' OR returned_on IS NULL
    ) AS outstanding_at_cutoff,
    COUNT(*) FILTER (WHERE returned_on < lent_on) AS invalid_return_before_loan
FROM cohort;

ROLLBACK;
