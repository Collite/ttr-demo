-- HARTLAND    /    01    /    Quality  /  A-15
-- Which receipt should Quality inspect first?
--
-- Use a fresh session on an authorized, isolated PostgreSQL 16 pilot.
-- Run the entire script. It opens a read-only transaction and rolls back.
-- If the client stops on error, issue ROLLBACK or close that session.
--
-- Start with quality complaints received in Q4 2025. Restrict the trace to 26–27 November
-- with shipment and SKU. Join d207_fifo on both keys and follow the receipt line. Count
-- distinct complaint IDs separately from complaint–receipt pairs.
--
-- Expected in the frozen 2024–25 simulation
-- One result. November sums to 242. The 51 complaints include 40 linked and 11 without a
-- shipment. Look for 41 pairs and one complaint linked twice.
--
-- First-in, first-out (FIFO) links describe simulated stock movements. They cannot establish
-- a defective batch or assign fault to a supplier.

BEGIN TRANSACTION READ ONLY;
SET TRANSACTION READ ONLY;
SET LOCAL search_path = pg_catalog, hartland, pg_temp;
SET LOCAL statement_timeout = '2min';
SET LOCAL lock_timeout = '5s';
SET LOCAL idle_in_transaction_session_timeout = '5min';

-- 1. Keep the full quarter for context. The spike is a subset of this population.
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
-- 2. Use the delivery point for region. Preserve missing geography in its own group.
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
-- 3. Follow shipment AND SKU. A shipment can draw stock from more than one receipt.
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
-- 4. Reduce to one complaint before counting the split. Compare pairs with distinct cases below.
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

ROLLBACK;
