-- The blocks and the remarks, derived from the orders that are held when this runs. The same orders give the same rows
-- and the same keys: the order of `order_no` decides, there is no random number and no clock.
-- Run once, after 10-tables.sql. When there are rows already it is refused; the way back is reset.sql.
--
--   payment   every held order
--   stock     a line asks for more cases than its distribution centre had on the last day of `stock_day`
--   comment   every fourth held order, with one or two remarks; every nineteenth of these blocks is withdrawn
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE hartland;

DO $$
BEGIN
    IF EXISTS (SELECT FROM hartland.order_block) OR EXISTS (SELECT FROM hartland.order_remark)
        OR EXISTS (SELECT FROM hartland.order_block_call) THEN
        RAISE EXCEPTION 'order-release: there are rows already';
    END IF;
END $$;

CREATE TEMP TABLE held ON COMMIT DROP AS
SELECT o.sales_order_id, o.order_no, o.ordered_on, n,
       CASE WHEN n % 4 = 1 THEN (n + 3) / 4 END AS commented,
       EXISTS (SELECT FROM hartland.sales_order_line l
               JOIN hartland.stock_day s ON s.sku_id = l.sku_id AND s.dc_site_id = o.dc_site_id AND s.day = last.day
               WHERE l.sales_order_id = o.sales_order_id AND l.qty_cases > s.on_hand_cases) AS short,
       last.day AS last_day
FROM (SELECT *, row_number() OVER (ORDER BY order_no COLLATE "C") AS n FROM hartland.sales_order WHERE status = 'held') o,
     (SELECT max(day) AS day FROM hartland.stock_day) last;

INSERT INTO hartland.order_block (block_id, sales_order_id, block_type, state, raised_on)
SELECT row_number() OVER (ORDER BY h.n, b.block_type), h.sales_order_id, b.block_type,
       CASE WHEN b.block_type = 'comment' AND h.commented % 19 = 7 THEN 'withdrawn' ELSE 'active' END,
       CASE WHEN b.block_type = 'stock' THEN greatest(h.ordered_on, h.last_day) ELSE h.ordered_on END
FROM held h, (VALUES ('comment'), ('payment'), ('stock')) b (block_type)
WHERE CASE b.block_type WHEN 'comment' THEN h.commented IS NOT NULL WHEN 'stock' THEN h.short ELSE true END;

-- Written by hand; they name nobody. Five sorts of a remark, four texts of each: 1 and 3 Czech, 2 and 4 English.
-- The sorts: 0 asks to send the order · 1 asks to wait · 2 asks for a change · 3 asks for nothing · 4 is not clear.
CREATE TEMP TABLE wording (sort integer, text_no integer, remark text) ON COMMIT DROP;
INSERT INTO wording VALUES
    (0, 1, 'Prosíme, pošlete objednávku co nejdříve, zboží nám dochází.'),
    (0, 2, 'Please ship this order as soon as you can, our shelves are nearly empty.'),
    (0, 3, 'Platbu už jsme zadali, uvolněte prosím objednávku k expedici.'),
    (0, 4, 'We have settled the invoice today. Please release the order.'),
    (1, 1, 'Zatím prosím neposílejte, sklad přebíráme až příští týden.'),
    (1, 2, 'Please hold this delivery until we confirm a new date.'),
    (1, 3, 'Počkejte s dodávkou, máme uzavřeno kvůli inventuře.'),
    (1, 4, 'Do not send anything yet, our warehouse is full.'),
    (2, 1, 'Místo dvaceti kartonů prosíme jen dvanáct, zbytek objednáme později.'),
    (2, 2, 'Please deliver to our other warehouse this time, not to the usual address.'),
    (2, 3, 'Vyměňte prosím velké balení za malé, velké se neprodává.'),
    (2, 4, 'Can you add five more cases of the same soup to this order?'),
    (3, 1, 'Děkujeme za rychlé vyřízení minulé objednávky.'),
    (3, 2, 'Our loading ramp is open from six in the morning, as always.'),
    (3, 3, 'Objednáno podle letáku na leden.'),
    (3, 4, 'Same order as last month.'),
    (4, 1, 'Viz náš včerejší telefonát.'),
    (4, 2, 'As discussed.'),
    (4, 3, 'Pošlete to jako minule, nebo raději ještě počkejte, dáme vědět.'),
    (4, 4, 'Is this the right one? We are not sure about it.');

-- Every third order with a remark has a second one of the same sort in the same language, written a day later.
INSERT INTO hartland.order_remark (remark_id, sales_order_id, remark, written_on)
SELECT row_number() OVER (ORDER BY h.n, nth), h.sales_order_id, w.remark, least(h.ordered_on + nth, greatest(h.ordered_on, h.last_day))
FROM held h
JOIN generate_series(0, 1) nth ON nth = 0 OR h.commented % 3 = 0
JOIN wording w ON w.sort = (h.commented - 1) % 5 AND w.text_no = 1 + ((h.commented - 1) / 5 + 2 * nth) % 4
WHERE h.commented IS NOT NULL;
COMMIT;
