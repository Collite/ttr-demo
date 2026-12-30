-- HARTLAND    /    09    /    Customer service  /  Follow-up
-- Does an exchange request tell us what happened?
--
-- Use a fresh session on an authorized, isolated PostgreSQL 16 pilot.
-- Run the entire script. It opens a read-only transaction and rolls back.
-- If the client stops on error, issue ROLLBACK or close that session.
--
-- Group d214_returns by requested_resolution. Count request lines and compare with distinct
-- IDs. Read paid, open, zero, unknown and other statuses separately. Use the existing cutoff
-- projection once.
--
-- Expected in the frozen 2024–25 simulation
-- Three resolutions, 5,363 lines. There are 5,314 paid, 17 open, 32 zero, no unknown
-- statuses and no missing IDs.
--
-- Payment date stands in for application date. Count request lines, not unique payments or
-- documents. The zero status alone cannot prove a payment history. Physical fulfilment
-- requires separate evidence.

BEGIN TRANSACTION READ ONLY;
SET TRANSACTION READ ONLY;
SET LOCAL search_path = pg_catalog, hartland, pg_temp;
SET LOCAL statement_timeout = '2min';
SET LOCAL lock_timeout = '5s';
SET LOCAL idle_in_transaction_session_timeout = '5min';

-- 1. Each row of the projection represents a request line. Compare raw and distinct counts per group.
SELECT requested_resolution,
       count(*) AS request_line_rows,
       count(DISTINCT request_line_id) AS distinct_request_lines,
       count(*) FILTER (WHERE request_line_id IS NULL) AS missing_request_line_ids,
       -- 2. Separate the recorded financial outcome from the customer's requested remedy.
       count(*) FILTER (WHERE status = 'paid') AS paid,
       count(*) FILTER (WHERE status = 'open') AS open,
       count(*) FILTER (WHERE status = 'zero') AS zero,
       count(*) FILTER (WHERE status = 'unknown' OR status IS NULL) AS unknown,
       count(*) FILTER (WHERE status IS NOT NULL AND status NOT IN ('paid', 'open', 'zero', 'unknown')) AS other_status,
       -- 3. Read first and last open issue dates together. The final count flags any post-cutoff payments.
       min(issued_on) FILTER (WHERE status = 'open') AS first_open_issue,
       max(issued_on) FILTER (WHERE status = 'open') AS last_open_issue,
       count(*) FILTER (WHERE status = 'paid' AND paid_on > DATE '2025-12-31') AS paid_after_cutoff
FROM d214_returns
GROUP BY requested_resolution
ORDER BY requested_resolution NULLS LAST;

ROLLBACK;
