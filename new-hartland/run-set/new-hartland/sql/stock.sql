WITH days(day) AS (
    VALUES (DATE '2024-03-31'), (DATE '2024-04-01'), (DATE '2024-04-02'),
           (DATE '2024-04-03'), (DATE '2024-04-04'), (DATE '2024-04-05')
), target AS (
    SELECT s.sku_id, s.sku_code, s.name AS sku_name, d.site_id, d.code AS dc_code
    FROM sku AS s CROSS JOIN site AS d
    WHERE s.sku_code = '2931000000180' AND d.code = 'DC-MODRICE'
)
SELECT t.sku_code, t.sku_name, t.dc_code, days.day,
       snap.snapshot_count,
       CASE WHEN snap.snapshot_count = 1 THEN snap.on_hand_cases END AS on_hand_cases,
       CASE WHEN snap.snapshot_count = 1 THEN snap.in_transit_cases END AS in_transit_cases,
       CASE WHEN snap.snapshot_count = 1 THEN snap.forecast_cases_14d END AS forecast_cases_14d,
       CASE WHEN snap.snapshot_count = 1 THEN snap.forecast_status END AS forecast_status,
       CASE WHEN snap.snapshot_count = 1 THEN snap.days_cover END AS days_cover,
       CASE WHEN snap.snapshot_count = 1 THEN snap.min_days END AS min_days,
       CASE WHEN snap.snapshot_count = 1 THEN snap.max_days END AS max_days,
       episode.episode_count,
       CASE WHEN episode.episode_count = 1 THEN episode.from_day END AS episode_from_day,
       CASE WHEN episode.episode_count = 1 THEN episode.to_day END AS episode_to_day,
       CASE WHEN episode.episode_count = 1 THEN episode.lost_order_lines END AS episode_shortage_lines,
       CASE WHEN episode.episode_count = 1
            THEN days.day >= episode.from_day AND (episode.to_day IS NULL OR days.day < episode.to_day)
       END AS episode_active_on_day
FROM days CROSS JOIN target AS t
CROSS JOIN LATERAL (
    SELECT count(*) AS snapshot_count, max(c.on_hand_cases) AS on_hand_cases,
           max(c.in_transit_cases) AS in_transit_cases,
           max(c.forecast_cases_14d) AS forecast_cases_14d, max(c.forecast_status) AS forecast_status,
           max(c.days_cover) AS days_cover, max(c.min_days) AS min_days, max(c.max_days) AS max_days
    FROM d206_stock_cover AS c
    WHERE c.day = days.day AND c.sku_id = t.sku_id AND c.dc_site_id = t.site_id
) AS snap
CROSS JOIN LATERAL (
    SELECT count(*) AS episode_count, max(o.from_day) AS from_day,
           max(o.to_day) AS to_day, max(o.lost_order_lines) AS lost_order_lines
    FROM stockout AS o
    WHERE o.sku_id = t.sku_id AND o.dc_site_id = t.site_id
      AND o.from_day <= DATE '2024-04-05'
      AND (o.to_day IS NULL OR o.to_day > DATE '2024-03-31')
) AS episode
ORDER BY days.day;
