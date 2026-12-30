-- Takes out what 25-example-order.sql added, and the calls for its blocks. It changes nothing else and may run again.
-- A call with code 2 stays: it was made for a number that had no block yet, so it is none of this order.
-- verify.sql fails afterwards: it asks for the order.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE hartland;
DELETE FROM hartland.order_block_call c USING hartland.order_block b, hartland.sales_order o
WHERE c.block_id = b.block_id AND b.sales_order_id = o.sales_order_id AND o.order_no = 'A3-0001' AND c.result_code <> 2;
DELETE FROM hartland.order_block b USING hartland.sales_order o WHERE b.sales_order_id = o.sales_order_id AND o.order_no = 'A3-0001';
DELETE FROM hartland.sales_order_line l USING hartland.sales_order o WHERE l.sales_order_id = o.sales_order_id AND o.order_no = 'A3-0001';
DELETE FROM hartland.sales_order WHERE order_no = 'A3-0001';
DELETE FROM hartland.delivery_point p USING hartland.customer c WHERE p.customer_id = c.customer_id AND c.code = 'A3-0001';
DELETE FROM hartland.customer WHERE code = 'A3-0001';
COMMIT;
