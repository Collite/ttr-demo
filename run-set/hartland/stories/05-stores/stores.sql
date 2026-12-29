-- HARTLAND    /    05    /    Merchandising  /  S4
-- Which product belongs at the front of the store?
--
-- Use a fresh session on an authorized, isolated PostgreSQL 16 pilot.
-- Run the entire script. It opens a read-only transaction and rolls back.
-- If the client stops on error, issue ROLLBACK or close that session.
--
-- Require a small-retail store with a single customer link and positive total ordered cases
-- in 2025. Sum by store and line, rank within store, keep joint first places, then count
-- stores within each street type.
--
-- Expected in the frozen 2024–25 simulation
-- Three rows. In each, featured wins, ties and other wins must add to eligible stores. Keep
-- 1, 19 and 6 ties.
--
-- These shares measure stores where a line leads by ordered cases. They do not measure
-- market share, shelf demand, a causal location effect or a fitted store segmentation.

BEGIN TRANSACTION READ ONLY;
SET TRANSACTION READ ONLY;
SET LOCAL search_path = pg_catalog, hartland, pg_temp;
SET LOCAL statement_timeout = '2min';
SET LOCAL lock_timeout = '5s';
SET LOCAL idle_in_transaction_session_timeout = '5min';

-- D216 S4: one vote per positive-volume store, ties retained in denominators.
-- 1. Exclude ambiguous store-to-customer links before assigning volume.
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
-- 2. RANK preserves ties for first place. Positive volume applies to the whole store.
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
-- 3. Each store is now one row. A tied store stays in the denominator but cannot win outright.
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

ROLLBACK;
