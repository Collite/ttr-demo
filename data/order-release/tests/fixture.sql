-- A small world for the suite, written by hand: the columns the files in this folder read, as the serving schema has
-- them. Forty held orders, numbered in the order of their order_no, and three that are not held.
-- Their keys are past 2^53, as the real ones are, and run against the order of order_no.
CREATE ROLE hartland NOLOGIN;
CREATE ROLE hartland_cz_writer LOGIN;
CREATE SCHEMA hartland AUTHORIZATION hartland;
SET ROLE hartland;

CREATE TABLE hartland.customer (
    customer_id bigint PRIMARY KEY, code text NOT NULL UNIQUE, name text NOT NULL, channel text NOT NULL,
    payment_terms_days integer NOT NULL, price_list_channel text NOT NULL, status text NOT NULL
);
CREATE TABLE hartland.site (site_id bigint PRIMARY KEY, town text NOT NULL, okres_id bigint NOT NULL);
CREATE TABLE hartland.delivery_point (
    delivery_point_id bigint PRIMARY KEY, customer_id bigint NOT NULL REFERENCES hartland.customer, name text NOT NULL,
    town text NOT NULL, okres_id bigint NOT NULL, dc_site_id bigint NOT NULL REFERENCES hartland.site, unloading_minutes integer NOT NULL
);
CREATE TABLE hartland.product_line (product_line_id bigint PRIMARY KEY, code text NOT NULL, name text NOT NULL);
CREATE TABLE hartland.product (product_id bigint PRIMARY KEY, product_line_id bigint NOT NULL REFERENCES hartland.product_line);
CREATE TABLE hartland.sku (
    sku_id bigint PRIMARY KEY, product_id bigint NOT NULL REFERENCES hartland.product, units_per_case integer NOT NULL, vat_rate numeric(5,2) NOT NULL
);
CREATE TABLE hartland.invoice (invoice_id bigint PRIMARY KEY, customer_id bigint REFERENCES hartland.customer);
INSERT INTO hartland.customer VALUES (1, 'T-1', 'Test', 'small_retail', 14, 'small_retail', 'active');
INSERT INTO hartland.site VALUES (1, 'Town 1', 11), (2, 'Town 2', 12);
INSERT INTO hartland.delivery_point VALUES (1, 1, 'Test', 'Town 1', 11, 1, 15);
INSERT INTO hartland.product_line VALUES (1, 'T', 'Test');
INSERT INTO hartland.product VALUES (1, 1);
INSERT INTO hartland.sku VALUES (1, 1, 6, 12), (2, 1, 12, 12);

CREATE TABLE hartland.sales_order (
    sales_order_id bigint NOT NULL,
    order_no text NOT NULL,
    ordered_on date NOT NULL,
    status text NOT NULL CHECK (status IN ('open', 'held', 'released', 'shipped', 'invoiced', 'cancelled')),
    hold_reason text CHECK (hold_reason IN ('credit_limit', 'overdue')),
    dc_site_id bigint NOT NULL,
    customer_id bigint NOT NULL DEFAULT 1 REFERENCES hartland.customer,
    delivery_point_id bigint NOT NULL DEFAULT 1 REFERENCES hartland.delivery_point,
    channel text NOT NULL DEFAULT 'small_retail',
    requested_on date NOT NULL DEFAULT DATE '2025-12-31',
    source text NOT NULL DEFAULT 'phone',
    CONSTRAINT sales_order_pkey PRIMARY KEY (sales_order_id),
    CONSTRAINT sales_order_order_no_key UNIQUE (order_no)
);
CREATE TABLE hartland.sales_order_line (
    sales_order_line_id bigint NOT NULL,
    sales_order_id bigint NOT NULL,
    line_no integer NOT NULL,
    sku_id bigint NOT NULL,
    qty_cases numeric(12,3) NOT NULL,
    qty_pieces numeric(12,3) NOT NULL DEFAULT 1,
    list_price_case numeric(14,2) NOT NULL DEFAULT 1,
    discount_total_case numeric(14,2) NOT NULL DEFAULT 0,
    discount_total numeric(14,2) NOT NULL DEFAULT 0,
    invoice_price_case numeric(14,2) NOT NULL DEFAULT 1,
    is_free_goods boolean NOT NULL DEFAULT false,
    purchase_price_case numeric(14,2) NOT NULL DEFAULT 1,
    inbound_cost_case numeric(14,2) NOT NULL DEFAULT 0,
    vat_rate numeric(5,2) NOT NULL DEFAULT 12,
    CONSTRAINT sales_order_line_pkey PRIMARY KEY (sales_order_line_id),
    CONSTRAINT sales_order_line_sales_order_id_fkey FOREIGN KEY (sales_order_id)
        REFERENCES hartland.sales_order (sales_order_id) DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE hartland.stock_day (
    sku_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    day date NOT NULL,
    on_hand_cases numeric(12,3) NOT NULL,
    reserved_cases numeric(12,3) NOT NULL DEFAULT 0,
    CONSTRAINT stock_day_pkey PRIMARY KEY (sku_id, dc_site_id, day)
);

INSERT INTO hartland.sales_order
SELECT 9100000000000000000 - i, 'T-' || lpad(i::text, 4, '0'), DATE '2025-12-01' + i % 30, 'held',
       CASE WHEN i % 2 = 0 THEN 'credit_limit' ELSE 'overdue' END, 1 + i / 2 % 2
FROM generate_series(1, 40) i;
INSERT INTO hartland.sales_order VALUES
    (9100000000000000001, 'T-0000', DATE '2025-12-02', 'open', NULL, 1),
    (9100000000000000002, 'T-0041', DATE '2025-12-03', 'released', 'overdue', 1),
    (9100000000000000003, 'T-0042', DATE '2025-12-04', 'cancelled', 'credit_limit', 1);

-- Every order takes 10 cases of SKU 1 and as many of SKU 2 as its number says.
INSERT INTO hartland.sales_order_line
SELECT 10 * right(order_no, 4)::int + l, sales_order_id, l, l, CASE l WHEN 1 THEN 10 ELSE right(order_no, 4)::int END
FROM hartland.sales_order, generate_series(1, 2) l;
-- On the last day: exactly the 10 cases of SKU 1 (enough), 25 of SKU 2 in centre 1 and no row for it in centre 2.
-- The day before there was nothing at all.
INSERT INTO hartland.stock_day VALUES
    (1, 1, DATE '2025-12-30', 0), (1, 2, DATE '2025-12-30', 0), (2, 1, DATE '2025-12-30', 0), (2, 2, DATE '2025-12-30', 0),
    (1, 1, DATE '2025-12-31', 10), (1, 2, DATE '2025-12-31', 10), (2, 1, DATE '2025-12-31', 25);

RESET ROLE;

-- The suite's own count of what happens to an order's status.
CREATE TABLE public.status_change (sales_order_id bigint, was text, is_now text);
CREATE FUNCTION public.note_status_change() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
    INSERT INTO public.status_change VALUES (NEW.sales_order_id, OLD.status, NEW.status);
    RETURN NEW;
END $$;
CREATE TRIGGER note_status_change AFTER UPDATE OF status ON hartland.sales_order
    FOR EACH ROW EXECUTE FUNCTION public.note_status_change();
