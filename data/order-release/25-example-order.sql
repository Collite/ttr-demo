-- One made-up order that goes out whole: its customer has no outstanding invoice and its goods are in stock. The order and
-- the customer are both `A3-0001`; no real row is changed. The way out is remove-example-order.sql.
-- After 20-rows.sql, never before: 20 gives every held order its blocks, and this one would get others than it should.
-- Refused as a whole when a key is taken or anything with the prefix `A3-` is there.
--
--   ordered on 31 October 2025: in none of the weeks that the summer and winter averages of the run-set read
--   no price: no sum of money moves
--   the ids are made as the data makes its own, from the table and the key: blake2b, 8 bytes, a signed bigint
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE hartland;

DO $$
DECLARE
    the_customer CONSTANT bigint := -4873708564884715571;
    the_place CONSTANT bigint := 6883107438496109450;
    the_order CONSTANT bigint := 5844298841631906993;
    the_line CONSTANT bigint := 1550279644620629129;
    ordered CONSTANT date := DATE '2025-10-31';
    cases CONSTANT integer := 2;
    stock record;
    last_block integer;
BEGIN
    SELECT max(block_id) INTO last_block FROM hartland.order_block;
    IF last_block IS NULL THEN RAISE EXCEPTION 'order-release: run 20-rows.sql first'; END IF;
    IF EXISTS (SELECT FROM hartland.customer WHERE customer_id = the_customer OR code LIKE 'A3-%')
        OR EXISTS (SELECT FROM hartland.delivery_point WHERE delivery_point_id = the_place OR customer_id = the_customer OR name LIKE 'A3-%')
        OR EXISTS (SELECT FROM hartland.sales_order WHERE sales_order_id = the_order OR customer_id = the_customer OR order_no LIKE 'A3-%')
        OR EXISTS (SELECT FROM hartland.sales_order_line WHERE sales_order_line_id = the_line OR sales_order_id = the_order)
        OR EXISTS (SELECT FROM hartland.order_block WHERE sales_order_id = the_order)
        OR EXISTS (SELECT FROM hartland.invoice WHERE customer_id = the_customer) THEN
        RAISE EXCEPTION 'order-release: a key of the example order is taken, or the order is there already';
    END IF;

    -- The item with the most free stock on the last day, on hand less reserved, and its distribution centre.
    SELECT s.sku_id, s.dc_site_id, s.on_hand_cases - s.reserved_cases AS free, k.units_per_case, k.vat_rate, d.okres_id, d.town
    INTO stock
    FROM hartland.stock_day s
    JOIN hartland.sku k USING (sku_id)
    JOIN hartland.site d ON d.site_id = s.dc_site_id
    WHERE s.day = (SELECT max(day) FROM hartland.stock_day)
    ORDER BY free DESC, s.sku_id, s.dc_site_id
    LIMIT 1;
    IF stock.free IS NULL OR stock.free < cases THEN RAISE EXCEPTION 'order-release: no item has % free cases', cases; END IF;

    INSERT INTO hartland.customer (customer_id, code, name, channel, payment_terms_days, price_list_channel, status)
    VALUES (the_customer, 'A3-0001', 'A3-0001 Vzorový odběratel', 'small_retail', 14, 'small_retail', 'active');
    INSERT INTO hartland.delivery_point (delivery_point_id, customer_id, name, town, okres_id, dc_site_id, unloading_minutes)
    VALUES (the_place, the_customer, 'A3-0001 Vzorový odběratel', stock.town, stock.okres_id, stock.dc_site_id, 15);
    INSERT INTO hartland.sales_order (sales_order_id, order_no, customer_id, delivery_point_id, channel, ordered_on, requested_on,
                                      source, status, hold_reason, dc_site_id)
    VALUES (the_order, 'A3-0001', the_customer, the_place, 'small_retail', ordered, ordered + 3, 'phone', 'held', 'overdue', stock.dc_site_id);
    INSERT INTO hartland.sales_order_line (sales_order_line_id, sales_order_id, line_no, sku_id, qty_cases, qty_pieces, list_price_case,
                                           discount_total_case, discount_total, invoice_price_case, is_free_goods,
                                           purchase_price_case, inbound_cost_case, vat_rate)
    VALUES (the_line, the_order, 1, stock.sku_id, cases, cases * stock.units_per_case, 0, 0, 0, 0, false, 0, 0, stock.vat_rate);
    INSERT INTO hartland.order_block (block_id, sales_order_id, block_type, state, raised_on)
    VALUES (last_block + 1, the_order, 'payment', 'active', ordered), (last_block + 2, the_order, 'stock', 'active', ordered);
END $$;
COMMIT;
