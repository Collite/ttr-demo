-- HARTLAND    /    07    /    Trade marketing  /  S6
-- Would you repeat the offer that just missed?
--
-- Use a fresh session on an authorized, isolated PostgreSQL 16 pilot.
-- Run the entire script. It opens a read-only transaction and rolls back.
-- If the client stops on error, issue ROLLBACK or close that session.
--
-- Keep one known pre-pricing d207_attainment row per promotion. Aggregate d214_media by
-- campaign before joining. Use KP-2025-08-KELIMKY-SKOLA for the miss and
-- KP-2025-10-PREMIUM-11 for the budget. The TV query supplies the full calendar counts.
--
-- Expected in the frozen 2024–25 simulation
-- 49 eligible rows, 44 hits. Check the negative gap closest to zero. Sum media once per
-- campaign, never across duplicated representations.
--
-- The remaining 27 calendar rows have unknown status. The pilot notes identify incomplete
-- periods. Demand is simulated before pricing. Media purchases give no evidence of payment,
-- profit, forecast accuracy or causal lift.

BEGIN TRANSACTION READ ONLY;
SET TRANSACTION READ ONLY;
SET LOCAL search_path = pg_catalog, hartland, pg_temp;
SET LOCAL statement_timeout = '2min';
SET LOCAL lock_timeout = '5s';
SET LOCAL idle_in_transaction_session_timeout = '5min';

-- 1. Only known pre-pricing periods qualify. Unknowns cannot become misses.
WITH matched AS (
    SELECT
        p.promotion_id,
        c.campaign_id,
        c.code AS campaign_code,
        c.name AS campaign_name,
        c.valid_from AS campaign_start,
        c.valid_to AS campaign_end,
        c.budget AS campaign_budget_czk,
        a.uplift_pct AS simulated_uplift_pct,
        a.target_uplift_pct,
        a.attained,
        count(*) OVER (PARTITION BY p.promotion_id) AS joined_rows
    FROM d207_attainment a
    JOIN promotion p ON p.promotion_id = a.promotion_id
    JOIN campaign c ON c.campaign_id = p.campaign_id
    WHERE a.status = 'known'
      AND a.basis = 'simulated_pre_pricing_demand'
      AND a.uplift_pct IS NOT NULL
      AND a.target_uplift_pct IS NOT NULL
      AND a.attained IS NOT NULL
-- 2. Collapse media first. Campaign totals can repeat across promotions sharing a campaign.
), media_by_campaign AS (
    SELECT
        campaign_id,
        count(*) AS purchase_rows,
        count(*) FILTER (
            WHERE amount IS NULL OR currency IS DISTINCT FROM 'CZK'
               OR source IS DISTINCT FROM 'synthetic_media_purchase'
               OR media NOT IN ('tv', 'outdoor', 'digital', 'instore') OR media IS NULL
        ) AS unsupported_rows,
        sum(amount) FILTER (WHERE media = 'tv') AS tv_czk,
        sum(amount) FILTER (WHERE media = 'outdoor') AS outdoor_czk,
        sum(amount) FILTER (WHERE media = 'digital') AS digital_czk,
        sum(amount) FILTER (WHERE media = 'instore') AS instore_czk,
        sum(amount) AS total_czk
    FROM d214_media
    GROUP BY campaign_id
)
SELECT
    x.campaign_code,
    x.campaign_name,
    x.campaign_start,
    x.campaign_end,
    x.campaign_budget_czk,
    -- 3. Refuse unsupported costs. Missing media can never be interpreted as measured zero.
    CASE WHEN m.purchase_rows IS NULL THEN 'no_recorded_purchases'
         WHEN m.unsupported_rows > 0 THEN 'unknown_purchase_values'
         ELSE 'simulated_purchases' END AS media_status,
    CASE WHEN m.unsupported_rows = 0 THEN m.tv_czk END AS tv_czk,
    CASE WHEN m.unsupported_rows = 0 THEN m.outdoor_czk END AS outdoor_czk,
    CASE WHEN m.unsupported_rows = 0 THEN m.digital_czk END AS digital_czk,
    CASE WHEN m.unsupported_rows = 0 THEN m.instore_czk END AS instore_czk,
    CASE WHEN m.unsupported_rows = 0 THEN m.total_czk END AS simulated_media_total_czk,
    x.simulated_uplift_pct,
    x.target_uplift_pct,
    x.attained
FROM matched x
LEFT JOIN media_by_campaign m ON m.campaign_id = x.campaign_id
-- 4. Check one matched row per promotion before ranking the gaps.
WHERE x.joined_rows = 1
ORDER BY x.campaign_start, x.campaign_code;

ROLLBACK;
