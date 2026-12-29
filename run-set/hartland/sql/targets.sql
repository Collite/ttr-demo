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
WHERE x.joined_rows = 1
ORDER BY x.campaign_start, x.campaign_code;
