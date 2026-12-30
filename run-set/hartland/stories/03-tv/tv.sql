-- HARTLAND    /    03    /    Marketing  /  S2
-- How did premium offers perform on TV?
--
-- Use a fresh session on an authorized, isolated PostgreSQL 16 pilot.
-- Run the entire script. It opens a read-only transaction and rolls back.
-- If the client stops on error, issue ROLLBACK or close that session.
--
-- Join d207_attainment to promotion, campaign and the targeted product line. Require known
-- pre-pricing demand and campaign.has_tv. Group by product_line.is_premium. Each promotion
-- contributes once.
--
-- Expected in the frozen 2024–25 simulation
-- Two rows. Counts 10 and 6. The unknown_tv value of 8 repeats across both rows. Read it
-- once.
--
-- Both groups had TV support. These are pre-pricing demand lifts. The comparison cannot
-- isolate TV, prove an affluence effect or establish a return on media spend.

BEGIN TRANSACTION READ ONLY;
SET TRANSACTION READ ONLY;
SET LOCAL search_path = pg_catalog, hartland, pg_temp;
SET LOCAL statement_timeout = '2min';
SET LOCAL lock_timeout = '5s';
SET LOCAL idle_in_transaction_session_timeout = '5min';

-- 1. Restrict the denominator to TV-supported promotions with a measured simulated lift.
WITH matched AS (
    SELECT
        p.promotion_id,
        l.is_premium,
        a.uplift_pct,
        count(*) OVER (PARTITION BY p.promotion_id) AS joined_rows
    FROM d207_attainment a
    JOIN promotion p ON p.promotion_id = a.promotion_id
    JOIN campaign c ON c.campaign_id = p.campaign_id
    JOIN product_line l ON l.product_line_id = p.target_product_line_id
    WHERE a.status = 'known'
      AND a.basis = 'simulated_pre_pricing_demand'
      AND a.uplift_pct IS NOT NULL
      AND c.has_tv IS TRUE
      AND l.is_premium IS NOT NULL
)
-- 2. One result per premium flag. The scalar counts are calendar-wide metadata and repeat.
SELECT
    is_premium,
    count(*) AS promotion_count,
    (SELECT count(*) FROM d207_attainment a
     JOIN promotion p ON p.promotion_id = a.promotion_id
     JOIN campaign c ON c.campaign_id = p.campaign_id
     WHERE c.has_tv AND a.status = 'unknown') AS unknown_tv,
    (SELECT count(*) FROM d207_attainment WHERE status = 'unknown') AS unknown_periods,
    (SELECT count(*) FROM d207_attainment) AS calendar_entries,
    avg(uplift_pct) AS average_simulated_uplift_pct
FROM matched
-- 3. A join that multiplies a promotion would distort its weight. Keep one matched row per promotion.
WHERE joined_rows = 1
GROUP BY is_premium
ORDER BY is_premium DESC;

ROLLBACK;
