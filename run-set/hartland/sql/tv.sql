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
WHERE joined_rows = 1
GROUP BY is_premium
ORDER BY is_premium DESC;
