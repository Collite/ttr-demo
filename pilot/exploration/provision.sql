-- DRAFT ONLY: disposable, independently verified synthetic pilot. Run with psql ON_ERROR_STOP.
-- An isolated administrator/owner creates these views over the matching pilot; do not run as a reader.
-- No application or login membership is granted here. Identity and DC-5 gating are external prerequisites.
BEGIN;
DO $guard$
BEGIN
  IF to_regnamespace('nh_story_output') IS NOT NULL OR to_regrole('nh_story_reader') IS NOT NULL THEN
    RAISE EXCEPTION 'expected fresh isolated story schema and role';
  END IF;
  IF to_regnamespace('hartland') IS NULL OR to_regnamespace('nh_input') IS NULL THEN
    RAISE EXCEPTION 'matching synthetic pilot schemas required';
  END IF;
END $guard$;
CREATE ROLE nh_story_reader NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS;
CREATE SCHEMA nh_story_output;
REVOKE ALL ON SCHEMA nh_story_output FROM PUBLIC;
SET LOCAL search_path = pg_catalog, hartland;

CREATE VIEW nh_story_output.chrudim AS
WITH quality AS (
    SELECT complaint_id, received_on, shipment_id, sku_id
    FROM complaint
    WHERE kind = 'quality'
      AND received_on >= DATE '2025-10-01'
      AND received_on < DATE '2026-01-01'
),
spike AS (
    SELECT * FROM quality
    WHERE received_on >= DATE '2025-11-26'
      AND received_on < DATE '2025-11-28'
),
linked AS (
    SELECT * FROM spike WHERE shipment_id IS NOT NULL AND sku_id IS NOT NULL
),
regional AS (
    SELECT COALESCE(k.name, 'Neznámý kraj') AS kraj,
           COUNT(DISTINCT c.complaint_id) AS complaint_count
    FROM linked c
    LEFT JOIN shipment s ON s.shipment_id = c.shipment_id
    LEFT JOIN delivery_point dp ON dp.delivery_point_id = s.delivery_point_id
    LEFT JOIN okres o ON o.okres_id = dp.okres_id
    LEFT JOIN kraj k ON k.kraj_id = o.kraj_id
    GROUP BY k.name
),
product_counts AS (
    SELECT COALESCE(sku.name, 'Neznámá položka') AS sku_name,
           COUNT(DISTINCT c.complaint_id) AS complaint_count
    FROM linked c LEFT JOIN sku ON sku.sku_id = c.sku_id
    GROUP BY sku.name
),
receipt_pairs AS (
    SELECT DISTINCT c.complaint_id, c.sku_id, gr.goods_receipt_id,
           gr.received_on, s.name AS dc_name, le.name AS supplier_name
    FROM linked c
    JOIN d207_fifo f ON f.shipment_id = c.shipment_id AND f.sku_id = c.sku_id
    JOIN goods_receipt_line grl ON grl.goods_receipt_line_id = f.goods_receipt_line_id
      AND grl.sku_id = c.sku_id
    JOIN goods_receipt gr ON gr.goods_receipt_id = grl.goods_receipt_id
    LEFT JOIN site s ON s.site_id = gr.dc_site_id
    LEFT JOIN purchase_order po ON po.purchase_order_id = gr.purchase_order_id
    LEFT JOIN legal_entity le ON le.legal_entity_id = po.supplier_entity_id
),
receipt_counts AS (
    SELECT goods_receipt_id, received_on, dc_name, supplier_name,
           COUNT(DISTINCT complaint_id) AS complaint_count,
           COUNT(DISTINCT sku_id) AS sku_count
    FROM receipt_pairs
    GROUP BY goods_receipt_id, received_on, dc_name, supplier_name
),
per_complaint AS (
    SELECT complaint_id, COUNT(DISTINCT goods_receipt_id) AS receipt_count
    FROM receipt_pairs GROUP BY complaint_id
)
SELECT
    (SELECT jsonb_agg(n ORDER BY day_number)
     FROM (
        SELECT d AS day_number, count(q.complaint_id) AS n
        FROM generate_series(0,29) AS dates(d)
        LEFT JOIN quality q ON q.received_on = DATE '2025-11-01' + d
        GROUP BY d
     ) by_day) AS november_daily,
    (SELECT count(*) FROM (SELECT DISTINCT shipment_id, sku_id FROM linked) AS keys) AS linked_shipment_skus,
    (SELECT COUNT(*) FROM quality WHERE received_on >= DATE '2025-10-01' AND received_on < DATE '2025-11-01') AS october_quality_complaints,
    (SELECT COUNT(*) FROM quality WHERE received_on >= DATE '2025-11-01' AND received_on < DATE '2025-12-01') AS november_quality_complaints,
    (SELECT COUNT(*) FROM quality WHERE received_on >= DATE '2025-12-01' AND received_on < DATE '2026-01-01') AS december_quality_complaints,
    (SELECT COUNT(*) FROM spike WHERE received_on = DATE '2025-11-26') AS november_26_quality_complaints,
    (SELECT COUNT(*) FROM spike WHERE received_on = DATE '2025-11-27') AS november_27_quality_complaints,
    (SELECT COUNT(DISTINCT complaint_id) FROM spike) AS spike_complaints,
    (SELECT COUNT(DISTINCT complaint_id) FROM linked) AS linked_complaints,
    (SELECT COUNT(DISTINCT complaint_id) FROM spike WHERE shipment_id IS NULL) AS missing_shipment_complaints,
    (SELECT COALESCE(jsonb_agg(jsonb_build_object('kraj', kraj, 'complaints', complaint_count) ORDER BY kraj), '[]'::jsonb) FROM regional) AS kraje,
    (SELECT COALESCE(jsonb_agg(jsonb_build_object('sku', sku_name, 'complaints', complaint_count) ORDER BY sku_name), '[]'::jsonb) FROM product_counts) AS products,
    (SELECT COUNT(DISTINCT complaint_id) FROM receipt_pairs) AS traced_complaints,
    (SELECT COUNT(*) FROM (SELECT DISTINCT complaint_id, goods_receipt_id FROM receipt_pairs) pairs) AS complaint_receipt_pairs,
    (SELECT COUNT(*) FROM receipt_counts) AS distinct_receipts,
    (SELECT COUNT(*) FROM per_complaint WHERE receipt_count > 1) AS complaints_with_multiple_receipts,
    (SELECT COUNT(DISTINCT sku_id) FROM receipt_pairs) AS distinct_traced_skus,
    (SELECT COUNT(*) FROM (SELECT sku_id FROM receipt_pairs GROUP BY sku_id HAVING COUNT(DISTINCT goods_receipt_id) > 1) shared) AS skus_shared_by_receipts,
    (SELECT COALESCE(jsonb_agg(jsonb_build_object('date', received_on, 'dc', dc_name, 'supplier', supplier_name,
             'complaints', complaint_count, 'skus', sku_count) ORDER BY received_on, dc_name, supplier_name), '[]'::jsonb)
       FROM receipt_counts) AS receipts;

CREATE VIEW nh_story_output.stock AS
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

CREATE VIEW nh_story_output.targets AS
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

CREATE VIEW nh_story_output.season AS
-- D216 S1: ordered cases in 2024–2025; 2025-12-29 is a partial week.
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
SELECT code, name, winter_weeks, summer_weeks,
       round(winter_avg_cases, 0) AS winter_display_cases,
       round(summer_avg_cases, 0) AS summer_display_cases,
       round(winter_avg_cases / nullif(summer_avg_cases, 0), 3) AS winter_summer_ratio,
       winter_avg_cases, summer_avg_cases
FROM averages
ORDER BY winter_summer_ratio DESC NULLS LAST, code;

CREATE VIEW nh_story_output.tv AS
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

CREATE VIEW nh_story_output.visits AS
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

CREATE VIEW nh_story_output.stores AS
-- D216 S4: one vote per positive-volume store, ties retained in denominators.
WITH customer_per_store AS (
    SELECT store_id, min(customer_id) AS customer_id
    FROM customer
    WHERE store_id IS NOT NULL
    GROUP BY store_id
    HAVING count(*) = 1
), eligible_customer AS (
    SELECT s.store_id, s.street_type, c.customer_id
    FROM customer_per_store u
    JOIN customer c ON c.customer_id = u.customer_id AND c.store_id = u.store_id
    JOIN store s ON s.store_id = u.store_id
    WHERE c.channel = 'small_retail'
      AND s.street_type IN ('transport_hub', 'village', 'high_street')
), store_line AS (
    SELECT e.store_id, e.street_type, pl.product_line_id, pl.name,
           sum(l.qty_cases) AS ordered_cases
    FROM eligible_customer e
    JOIN sales_order o ON o.customer_id = e.customer_id
    JOIN sales_order_line l ON l.sales_order_id = o.sales_order_id
    JOIN sku s ON s.sku_id = l.sku_id
    JOIN product p ON p.product_id = s.product_id
    JOIN product_line pl ON pl.product_line_id = p.product_line_id
    WHERE o.ordered_on >= DATE '2025-01-01'
      AND o.ordered_on < DATE '2026-01-01'
    GROUP BY e.store_id, e.street_type, pl.product_line_id, pl.name
), ranked AS (
    SELECT *, sum(ordered_cases) OVER (PARTITION BY store_id) AS store_total_cases,
           rank() OVER (PARTITION BY store_id ORDER BY ordered_cases DESC) AS position
    FROM store_line
), leaders AS (
    SELECT store_id, street_type, count(*) AS first_place_count,
           max(name) AS sole_leader
    FROM ranked
    WHERE store_total_cases > 0 AND position = 1
    GROUP BY store_id, street_type
), cohorts AS (
    SELECT street_type,
           CASE street_type WHEN 'transport_hub' THEN 'Kávové směsi'
                            WHEN 'village' THEN 'Sáčkové polévky'
                            WHEN 'high_street' THEN 'Gold' END AS featured_line,
           count(*) AS eligible_stores,
           count(*) FILTER (WHERE first_place_count > 1) AS tied_stores,
           count(*) FILTER (WHERE first_place_count = 1 AND sole_leader =
               CASE street_type WHEN 'transport_hub' THEN 'Kávové směsi'
                                WHEN 'village' THEN 'Sáčkové polévky'
                                WHEN 'high_street' THEN 'Gold' END) AS featured_sole_leaders
    FROM leaders
    GROUP BY street_type
)
SELECT street_type, featured_line, eligible_stores, featured_sole_leaders,
       tied_stores, eligible_stores - featured_sole_leaders - tied_stores AS other_sole_leaders
FROM cohorts
ORDER BY CASE street_type WHEN 'transport_hub' THEN 1 WHEN 'village' THEN 2 ELSE 3 END;

CREATE VIEW nh_story_output.loans AS
-- D216 S5: one observation per loan, not per asset or per customer.
-- A recorded return date is exclusive of the loan's duration; the median is
-- computed only over returns recorded by the inclusive pilot cutoff.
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
    percentile_cont(0.5) WITHIN GROUP (ORDER BY returned_on - lent_on) FILTER (
        WHERE returned_on >= lent_on AND returned_on <= DATE '2025-12-31'
    ) AS median_elapsed_days,
    COUNT(*) FILTER (
        WHERE returned_on > DATE '2025-12-31'
    ) AS later_return_date,
    COUNT(*) FILTER (WHERE returned_on IS NULL) AS undated_return,
    COUNT(*) FILTER (
        WHERE returned_on > DATE '2025-12-31' OR returned_on IS NULL
    ) AS outstanding_at_cutoff,
    COUNT(*) FILTER (WHERE returned_on < lent_on) AS invalid_return_before_loan
FROM cohort;

CREATE VIEW nh_story_output.refunds AS
SELECT requested_resolution,
       count(*) AS request_line_rows,
       count(DISTINCT request_line_id) AS distinct_request_lines,
       count(*) FILTER (WHERE request_line_id IS NULL) AS missing_request_line_ids,
       count(*) FILTER (WHERE status = 'paid') AS paid,
       count(*) FILTER (WHERE status = 'open') AS open,
       count(*) FILTER (WHERE status = 'zero') AS zero,
       count(*) FILTER (WHERE status = 'unknown' OR status IS NULL) AS unknown,
       count(*) FILTER (WHERE status IS NOT NULL AND status NOT IN ('paid', 'open', 'zero', 'unknown')) AS other_status,
       min(issued_on) FILTER (WHERE status = 'open') AS first_open_issue,
       max(issued_on) FILTER (WHERE status = 'open') AS last_open_issue,
       count(*) FILTER (WHERE status = 'paid' AND paid_on > DATE '2025-12-31') AS paid_after_cutoff
FROM d214_returns
GROUP BY requested_resolution
ORDER BY requested_resolution NULLS LAST;

-- The views retain the provisioning owner's authority; never let the reader own or alter them.
REVOKE ALL ON ALL TABLES IN SCHEMA nh_story_output FROM PUBLIC;
GRANT USAGE ON SCHEMA nh_story_output TO nh_story_reader;
GRANT SELECT ON nh_story_output.chrudim, nh_story_output.stock, nh_story_output.targets,
  nh_story_output.season, nh_story_output.tv, nh_story_output.visits, nh_story_output.stores,
  nh_story_output.loans, nh_story_output.refunds TO nh_story_reader;
-- Fail closed if ambient PUBLIC rights would give this role access to any base or input relation.
DO $guard$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_catalog.pg_class c JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname IN ('hartland', 'nh_input') AND c.relkind IN ('r','p','v','m','f')
      AND (pg_catalog.has_table_privilege('nh_story_reader', c.oid, 'SELECT')
           OR pg_catalog.has_any_column_privilege('nh_story_reader', c.oid, 'SELECT'))
  ) THEN RAISE EXCEPTION 'reader has ambient access to pilot relations'; END IF;
  IF pg_catalog.has_schema_privilege('nh_story_reader', 'nh_story_output', 'CREATE') THEN
    RAISE EXCEPTION 'reader can create output objects';
  END IF;
END $guard$;
COMMIT;
