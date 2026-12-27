SELECT requested_resolution,
       count(*) AS request_line_rows,
       count(DISTINCT request_line_id) AS distinct_request_lines,
       count(*) FILTER (WHERE request_line_id IS NULL) AS missing_request_line_ids,
       count(*) FILTER (WHERE status = 'paid') AS paid,
       count(*) FILTER (WHERE status = 'open') AS open,
       count(*) FILTER (WHERE status = 'zero') AS zero,
       count(*) FILTER (WHERE status = 'unknown' OR status IS NULL) AS unknown,
       count(*) FILTER (WHERE status IS NOT NULL AND status NOT IN ('paid', 'open', 'zero', 'unknown')) AS other_status,
       min(issued_on) FILTER (WHERE status = 'open') AS first_open_issue,
       max(issued_on) FILTER (WHERE status = 'open') AS last_open_issue,
       count(*) FILTER (WHERE status = 'paid' AND paid_on > DATE '2025-12-31') AS paid_after_cutoff
FROM d214_returns
GROUP BY requested_resolution
ORDER BY requested_resolution NULLS LAST;
