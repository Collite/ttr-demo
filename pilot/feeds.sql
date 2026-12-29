SET LOCAL lock_timeout='3s';
SET LOCAL statement_timeout='12min';
SET LOCAL maintenance_work_mem='192MB';
SET LOCAL max_parallel_maintenance_workers=0;
SET LOCAL max_parallel_workers_per_gather=0;
SET LOCAL search_path=pg_catalog;
CREATE SCHEMA nh_input;
REVOKE ALL ON SCHEMA nh_input FROM PUBLIC;
CREATE TABLE nh_input.d206_stock_cover (
    snapshot_row_id bigint,
    day date,
    sku_id bigint,
    dc_site_id bigint,
    on_hand_cases numeric,
    reserved_cases numeric,
    in_transit_cases numeric,
    forecast_cases_14d numeric,
    forecast_status text,
    days_cover numeric,
    min_days numeric,
    max_days numeric,
    below_min boolean,
    above_max boolean
);
\copy nh_input.d206_stock_cover (snapshot_row_id, day, sku_id, dc_site_id, on_hand_cases, reserved_cases, in_transit_cases, forecast_cases_14d, forecast_status, days_cover, min_days, max_days, below_min, above_max) FROM 'feeds/d206_stock_cover.tsv' WITH (FORMAT text)
DO $$ BEGIN IF (SELECT count(*) FROM nh_input.d206_stock_cover) <> 170436 THEN RAISE EXCEPTION 'incomplete d206_stock_cover'; END IF; END $$;
ALTER TABLE nh_input.d206_stock_cover ADD PRIMARY KEY(snapshot_row_id);
CREATE INDEX ON nh_input.d206_stock_cover(sku_id,dc_site_id,day);
ANALYZE nh_input.d206_stock_cover;
CREATE VIEW hartland.d206_stock_cover AS SELECT snapshot_row_id, day, sku_id, dc_site_id, on_hand_cases, reserved_cases, in_transit_cases, forecast_cases_14d, forecast_status, days_cover, min_days, max_days, below_min, above_max FROM nh_input.d206_stock_cover;
REVOKE ALL ON hartland.d206_stock_cover FROM PUBLIC;
GRANT SELECT ON hartland.d206_stock_cover TO nh_reader;
SELECT 'd206_stock_cover ready';
CREATE TABLE nh_input.d207_attainment (
    snapshot_row_id bigint,
    promotion_id bigint,
    promotion_code text,
    valid_from date,
    valid_to date,
    target_period_weeks integer,
    planned_weeks text,
    observed_weeks text,
    complete_weeks text,
    missing_weeks text,
    duplicate_weeks text,
    baseline_cases numeric,
    actual_cases numeric,
    uplift_pct numeric,
    target_uplift_pct numeric,
    attained boolean,
    status text,
    reason text,
    basis text
);
\copy nh_input.d207_attainment (snapshot_row_id, promotion_id, promotion_code, valid_from, valid_to, target_period_weeks, planned_weeks, observed_weeks, complete_weeks, missing_weeks, duplicate_weeks, baseline_cases, actual_cases, uplift_pct, target_uplift_pct, attained, status, reason, basis) FROM 'feeds/d207_attainment.tsv' WITH (FORMAT text)
DO $$ BEGIN IF (SELECT count(*) FROM nh_input.d207_attainment) <> 76 THEN RAISE EXCEPTION 'incomplete d207_attainment'; END IF; END $$;
ALTER TABLE nh_input.d207_attainment ADD PRIMARY KEY(snapshot_row_id);
CREATE INDEX ON nh_input.d207_attainment(promotion_id);
ANALYZE nh_input.d207_attainment;
CREATE VIEW hartland.d207_attainment AS SELECT snapshot_row_id, promotion_id, promotion_code, valid_from, valid_to, target_period_weeks, planned_weeks, observed_weeks, complete_weeks, missing_weeks, duplicate_weeks, baseline_cases, actual_cases, uplift_pct, target_uplift_pct, attained, status, reason, basis FROM nh_input.d207_attainment;
REVOKE ALL ON hartland.d207_attainment FROM PUBLIC;
GRANT SELECT ON hartland.d207_attainment TO nh_reader;
SELECT 'd207_attainment ready';
CREATE TABLE nh_input.d207_fifo (
    snapshot_row_id bigint,
    stock_movement_id bigint,
    day date,
    dc_site_id bigint,
    sku_id bigint,
    sales_order_line_id bigint,
    sales_order_id bigint,
    shipment_id bigint,
    goods_receipt_line_id bigint,
    batch text,
    qty_cases numeric,
    provenance text
);
\copy nh_input.d207_fifo (snapshot_row_id, stock_movement_id, day, dc_site_id, sku_id, sales_order_line_id, sales_order_id, shipment_id, goods_receipt_line_id, batch, qty_cases, provenance) FROM 'feeds/d207_fifo.tsv' WITH (FORMAT text)
DO $$ BEGIN IF (SELECT count(*) FROM nh_input.d207_fifo) <> 8417588 THEN RAISE EXCEPTION 'incomplete d207_fifo'; END IF; END $$;
ALTER TABLE nh_input.d207_fifo ADD PRIMARY KEY(snapshot_row_id);
CREATE INDEX ON nh_input.d207_fifo(shipment_id,sku_id);
CREATE INDEX ON nh_input.d207_fifo(goods_receipt_line_id);
ANALYZE nh_input.d207_fifo;
CREATE VIEW hartland.d207_fifo AS SELECT snapshot_row_id, stock_movement_id, day, dc_site_id, sku_id, sales_order_line_id, sales_order_id, shipment_id, goods_receipt_line_id, batch, qty_cases, provenance FROM nh_input.d207_fifo;
REVOKE ALL ON hartland.d207_fifo FROM PUBLIC;
GRANT SELECT ON hartland.d207_fifo TO nh_reader;
SELECT 'd207_fifo ready';
CREATE TABLE nh_input.d214_media (
    snapshot_row_id bigint,
    campaign_cost_id bigint,
    campaign_id bigint,
    purchased_on date,
    month date,
    media text,
    quantity integer,
    unit text,
    unit_rate numeric,
    amount numeric,
    currency text,
    source text
);
\copy nh_input.d214_media (snapshot_row_id, campaign_cost_id, campaign_id, purchased_on, month, media, quantity, unit, unit_rate, amount, currency, source) FROM 'feeds/d214_media.tsv' WITH (FORMAT text)
DO $$ BEGIN IF (SELECT count(*) FROM nh_input.d214_media) <> 203 THEN RAISE EXCEPTION 'incomplete d214_media'; END IF; END $$;
ALTER TABLE nh_input.d214_media ADD PRIMARY KEY(snapshot_row_id);
CREATE INDEX ON nh_input.d214_media(campaign_id);
ANALYZE nh_input.d214_media;
CREATE VIEW hartland.d214_media AS SELECT snapshot_row_id, campaign_cost_id, campaign_id, purchased_on, month, media, quantity, unit, unit_rate, amount, currency, source FROM nh_input.d214_media;
REVOKE ALL ON hartland.d214_media FROM PUBLIC;
GRANT SELECT ON hartland.d214_media TO nh_reader;
SELECT 'd214_media ready';
CREATE TABLE nh_input.d214_returns (
    snapshot_row_id bigint,
    request_line_id bigint,
    request_number bigint,
    requested_resolution text,
    sales_order_line_id bigint,
    return_id bigint,
    credit_invoice_id bigint,
    credit_note_id bigint,
    issued_on date,
    signed_gross numeric,
    refund_payment_id bigint,
    source_payment_id bigint,
    paid_on date,
    signed_refund numeric,
    status text
);
\copy nh_input.d214_returns (snapshot_row_id, request_line_id, request_number, requested_resolution, sales_order_line_id, return_id, credit_invoice_id, credit_note_id, issued_on, signed_gross, refund_payment_id, source_payment_id, paid_on, signed_refund, status) FROM 'feeds/d214_returns.tsv' WITH (FORMAT text)
DO $$ BEGIN IF (SELECT count(*) FROM nh_input.d214_returns) <> 5363 THEN RAISE EXCEPTION 'incomplete d214_returns'; END IF; END $$;
ALTER TABLE nh_input.d214_returns ADD PRIMARY KEY(snapshot_row_id);
CREATE INDEX ON nh_input.d214_returns(request_line_id);
ANALYZE nh_input.d214_returns;
CREATE VIEW hartland.d214_returns AS SELECT snapshot_row_id, request_line_id, request_number, requested_resolution, sales_order_line_id, return_id, credit_invoice_id, credit_note_id, issued_on, signed_gross, refund_payment_id, source_payment_id, paid_on, signed_refund, status FROM nh_input.d214_returns;
REVOKE ALL ON hartland.d214_returns FROM PUBLIC;
GRANT SELECT ON hartland.d214_returns TO nh_reader;
SELECT 'd214_returns ready';
