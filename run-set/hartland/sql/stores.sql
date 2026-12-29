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
