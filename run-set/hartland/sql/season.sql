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
