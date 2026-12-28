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
