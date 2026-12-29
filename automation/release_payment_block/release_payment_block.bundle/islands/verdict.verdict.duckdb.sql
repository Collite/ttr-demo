WITH s0 AS MATERIALIZED (
  SELECT p."id" AS k0
  FROM "p_b6b83123" p
),
s1 AS MATERIALIZED (
  SELECT p.*,
         (SELECT count(*) FROM "p_b6b83123" r WHERE r."id" = p.k0) AS c0
  FROM s0 p
),
s2 AS MATERIALIZED (
  SELECT p.*,
         CASE WHEN p.c0 = 1 THEN (SELECT CAST(r."state" AS TEXT) FROM "p_b6b83123" r WHERE r."id" = p.k0 LIMIT 1) END AS c1,
         (p.c0 = 0) AS c2,
         (p.c0 > 1) AS c3,
         (SELECT count(*) FROM "p_b6b83123" r WHERE r."id" = p.k0) AS c4
  FROM s1 p
),
s3 AS MATERIALIZED (
  SELECT p.*,
         CASE WHEN p.c4 = 1 THEN (SELECT CAST(r."data_day" AS DATE) FROM "p_b6b83123" r WHERE r."id" = p.k0 LIMIT 1) END AS c5,
         (p.c4 = 0) AS c6,
         (p.c4 > 1) AS c7,
         (SELECT count(*) FROM "p_b6b83123" r WHERE r."id" = p.k0) AS c8
  FROM s2 p
),
s4 AS MATERIALIZED (
  SELECT p.*,
         CASE WHEN p.c8 = 1 THEN (SELECT CAST(r."hold_reason" AS TEXT) FROM "p_b6b83123" r WHERE r."id" = p.k0 LIMIT 1) END AS c9,
         (p.c8 = 0) AS c10,
         (p.c8 > 1) AS c11,
         CAST(:invoice_tolerance AS DECIMAL(12,2)) AS c12
  FROM s3 p
),
s5 AS MATERIALIZED (
  SELECT p.*,
         (p.c12 IS NULL) AS c13,
         CAST(p.c1 AS TEXT) AS c14
  FROM s4 p
),
s6 AS MATERIALIZED (
  SELECT p.*,
         ((p.c14 = 'active') IS TRUE) AS c15,
         ((p.c14 = 'released' OR p.c14 = 'withdrawn') IS TRUE) AS c16,
         ((p.c14 IS NULL) IS TRUE) AS c17
  FROM s5 p
),
s7 AS MATERIALIZED (
  SELECT p.*,
         (CASE WHEN p.c15 THEN 1 ELSE 0 END + CASE WHEN p.c16 THEN 1 ELSE 0 END + CASE WHEN p.c17 THEN 1 ELSE 0 END) AS c18
  FROM s6 p
),
s8 AS MATERIALIZED (
  SELECT p.*,
         (p.c18 > 1) AS c19,
         (chr(1) || chr(2) || chr(3) || chr(4) || chr(5) || chr(6) || chr(7) || chr(8) || chr(11) || chr(12) || chr(14) || chr(15) || chr(16) || chr(17) || chr(18) || chr(19) || chr(20) || chr(21) || chr(22) || chr(23) || chr(24) || chr(25) || chr(26) || chr(27) || chr(28) || chr(29) || chr(30) || chr(31)) AS c20,
         CASE WHEN p.c15 THEN 1 WHEN p.c16 THEN 2 WHEN p.c17 THEN 3 ELSE 4 END AS c21
  FROM s7 p
),
s9 AS MATERIALIZED (
  SELECT p.*,
         CASE p.c21 WHEN 1 THEN CAST('active' AS TEXT) WHEN 2 THEN CAST('not_active' AS TEXT) WHEN 3 THEN CAST('hand_over' AS TEXT) WHEN 4 THEN CAST('hand_over' AS TEXT) END AS c22,
         CASE p.c21 WHEN 1 THEN CAST('the block is active' AS TEXT) WHEN 2 THEN CAST('the block is already ' || COALESCE(p.c14, '') AS TEXT) WHEN 3 THEN CAST('the block has no state' AS TEXT) WHEN 4 THEN CAST('the block is in the state ' || COALESCE(p.c14, '') || ', which no rule covers' AS TEXT) END AS c23,
         (SELECT count(*) FROM "p_243ce4d2" r WHERE r."id" = p.k0) AS c24,
         (SELECT CASE WHEN count(*) FILTER (WHERE CAST(r."open_amount" AS DECIMAL(14,2)) IS NULL) > 0 THEN NULL ELSE CAST(COALESCE(sum(CAST(r."open_amount" AS DECIMAL(14,2))), 0) AS DECIMAL(38,2)) END FROM "p_243ce4d2" r WHERE r."id" = p.k0) AS c25,
         (p.c9 = 'overdue') AS c26
  FROM s8 p
),
s10 AS MATERIALIZED (
  SELECT p.*,
         ((p.c22 = 'not_active') IS TRUE) AS c27,
         ((p.c22 = 'hand_over') IS TRUE) AS c28,
         ((p.c5 IS NULL) IS TRUE) AS c29,
         ((p.c25 >= p.c12) IS TRUE) AS c30,
         ((p.c9 = 'credit_limit') IS TRUE) AS c31,
         ((p.c9 IS NULL) IS TRUE) AS c32,
         ((p.c26 = FALSE) IS TRUE) AS c33,
         ((p.c22 = 'active') IS TRUE) AND ((p.c24 = CAST(0 AS BIGINT)) IS TRUE) AND ((p.c9 = 'overdue') IS TRUE) AS c34,
         ((p.c25 IS NULL) IS TRUE) AS c35,
         ((p.c22 = 'active') IS TRUE) AND ((p.c25 < p.c12) IS TRUE) AND ((p.c9 = 'overdue') IS TRUE) AS c36,
         CASE WHEN p.c2 OR p.c6 OR p.c10 OR p.c13 THEN 'missing_input' WHEN p.c3 OR p.c7 OR p.c11 THEN 'two_rows' WHEN p.c19 THEN 'two_rows' END AS c37,
         CASE WHEN p.c2 OR p.c6 OR p.c10 OR p.c13 THEN concat_ws(', ', CASE WHEN p.c2 THEN 'state' END, CASE WHEN p.c6 THEN 'data_day' END, CASE WHEN p.c10 THEN 'hold_reason' END, CASE WHEN p.c13 THEN 'tolerance' END) WHEN p.c3 OR p.c7 OR p.c11 THEN concat_ws(', ', CASE WHEN p.c3 THEN 'state' END, CASE WHEN p.c7 THEN 'data_day' END, CASE WHEN p.c11 THEN 'hold_reason' END) WHEN p.c19 THEN concat_ws(', ', CASE WHEN p.c19 THEN 'block' END) END AS c38
  FROM s9 p
),
s11 AS MATERIALIZED (
  SELECT p.*,
         '{"bindings":[' || '{"name":"block","value":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c22, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}' || ',' || '{"name":"n","value":' || COALESCE(CAST(p.c24 AS TEXT), 'null') || '}' || ',' || '{"name":"owed","value":' || COALESCE(CAST(p.c25 AS TEXT), 'null') || '}' || ',' || '{"name":"known","value":' || COALESCE(CAST(p.c26 AS TEXT), 'null') || '}' || '],"tables":[' || '{"table":"block","mode":"exclusive","rows":[' || CASE WHEN p.c15 THEN '{"row":1,"fired":true}' ELSE '{"row":1,"fired":false,"failed":{"column":"state","test":"\"active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c14, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c16 THEN '{"row":2,"fired":true}' ELSE '{"row":2,"fired":false,"failed":{"column":"state","test":"\"released\", \"withdrawn\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c14, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c17 THEN '{"row":3,"fired":true}' ELSE '{"row":3,"fired":false,"failed":{"column":"state","test":"null","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c14, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ']}' || ',' || '{"table":"overdue_invoice","mode":"first","rows":[' || CASE WHEN p.c27 THEN '{"row":1,"fired":true}' ELSE '{"row":1,"fired":false,"failed":{"column":"block","test":"\"not_active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c22, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c28 AND (p.c27) THEN '{"row":2,"fired":false}' WHEN p.c28 THEN '{"row":2,"fired":true}' ELSE '{"row":2,"fired":false,"failed":{"column":"block","test":"\"hand_over\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c22, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c29 AND (p.c27 OR p.c28) THEN '{"row":3,"fired":false}' WHEN p.c29 THEN '{"row":3,"fired":true}' ELSE '{"row":3,"fired":false,"failed":{"column":"data_day","test":"null","actual":' || COALESCE('"' || CAST(p.c5 AS TEXT) || '"', 'null') || '}}' END || ',' || CASE WHEN p.c30 AND (p.c27 OR p.c28 OR p.c29) THEN '{"row":4,"fired":false}' WHEN p.c30 THEN '{"row":4,"fired":true}' ELSE '{"row":4,"fired":false,"failed":{"column":"owed","test":">= tolerance","actual":' || COALESCE(CAST(p.c25 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c31 AND (p.c27 OR p.c28 OR p.c29 OR p.c30) THEN '{"row":5,"fired":false}' WHEN p.c31 THEN '{"row":5,"fired":true}' ELSE '{"row":5,"fired":false,"failed":{"column":"hold_reason","test":"\"credit_limit\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c9, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c32 AND (p.c27 OR p.c28 OR p.c29 OR p.c30 OR p.c31) THEN '{"row":6,"fired":false}' WHEN p.c32 THEN '{"row":6,"fired":true}' ELSE '{"row":6,"fired":false,"failed":{"column":"hold_reason","test":"null","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c9, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c33 AND (p.c27 OR p.c28 OR p.c29 OR p.c30 OR p.c31 OR p.c32) THEN '{"row":7,"fired":false}' WHEN p.c33 THEN '{"row":7,"fired":true}' ELSE '{"row":7,"fired":false,"failed":{"column":"known","test":"false","actual":' || COALESCE(CAST(p.c26 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c34 AND (p.c27 OR p.c28 OR p.c29 OR p.c30 OR p.c31 OR p.c32 OR p.c33) THEN '{"row":8,"fired":false}' WHEN p.c34 THEN '{"row":8,"fired":true}' WHEN NOT ((p.c22 = 'active') IS TRUE) THEN '{"row":8,"fired":false,"failed":{"column":"block","test":"\"active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c22, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' WHEN NOT ((p.c24 = CAST(0 AS BIGINT)) IS TRUE) THEN '{"row":8,"fired":false,"failed":{"column":"n","test":"0","actual":' || COALESCE(CAST(p.c24 AS TEXT), 'null') || '}}' ELSE '{"row":8,"fired":false,"failed":{"column":"hold_reason","test":"\"overdue\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c9, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c35 AND (p.c27 OR p.c28 OR p.c29 OR p.c30 OR p.c31 OR p.c32 OR p.c33 OR p.c34) THEN '{"row":9,"fired":false}' WHEN p.c35 THEN '{"row":9,"fired":true}' ELSE '{"row":9,"fired":false,"failed":{"column":"owed","test":"null","actual":' || COALESCE(CAST(p.c25 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c36 AND (p.c27 OR p.c28 OR p.c29 OR p.c30 OR p.c31 OR p.c32 OR p.c33 OR p.c34 OR p.c35) THEN '{"row":10,"fired":false}' WHEN p.c36 THEN '{"row":10,"fired":true}' WHEN NOT ((p.c22 = 'active') IS TRUE) THEN '{"row":10,"fired":false,"failed":{"column":"block","test":"\"active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c22, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' WHEN NOT ((p.c25 < p.c12) IS TRUE) THEN '{"row":10,"fired":false,"failed":{"column":"owed","test":"< tolerance","actual":' || COALESCE(CAST(p.c25 AS TEXT), 'null') || '}}' ELSE '{"row":10,"fired":false,"failed":{"column":"hold_reason","test":"\"overdue\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c9, p.c20, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ']}' || ']}' AS c39,
         CASE WHEN p.c37 IS NULL THEN CASE WHEN p.c27 THEN 1 WHEN p.c28 THEN 2 WHEN p.c29 THEN 3 WHEN p.c30 THEN 4 WHEN p.c31 THEN 5 WHEN p.c32 THEN 6 WHEN p.c33 THEN 7 WHEN p.c34 THEN 8 WHEN p.c35 THEN 9 WHEN p.c36 THEN 10 ELSE 11 END END AS c40
  FROM s10 p
)
SELECT p.k0 AS "id",
       CASE p.c40 WHEN 1 THEN CAST('not_active' AS TEXT) WHEN 2 THEN CAST('hand_over' AS TEXT) WHEN 3 THEN CAST('hand_over' AS TEXT) WHEN 4 THEN CAST('keep' AS TEXT) WHEN 5 THEN CAST('hand_over' AS TEXT) WHEN 6 THEN CAST('hand_over' AS TEXT) WHEN 7 THEN CAST('hand_over' AS TEXT) WHEN 8 THEN CAST('release' AS TEXT) WHEN 9 THEN CAST('hand_over' AS TEXT) WHEN 10 THEN CAST('release' AS TEXT) WHEN 11 THEN CAST('keep' AS TEXT) END AS route,
       CASE p.c40 WHEN 1 THEN CAST(COALESCE(p.c23, '') AS TEXT) WHEN 2 THEN CAST(COALESCE(p.c23, '') AS TEXT) WHEN 3 THEN CAST('the last day of the data is not known' AS TEXT) WHEN 4 THEN CAST('overdue invoices: ' || COALESCE(CAST(p.c24 AS TEXT), '') || ', ' || COALESCE(CAST(p.c25 AS TEXT), '') || ' CZK in all' AS TEXT) WHEN 5 THEN CAST('the customer is over the credit limit' AS TEXT) WHEN 6 THEN CAST('the order does not say why it is held' AS TEXT) WHEN 7 THEN CAST('the order is held for ' || COALESCE(p.c9, '') || ', which no rule covers' AS TEXT) WHEN 8 THEN CAST('no invoice is overdue' AS TEXT) WHEN 9 THEN CAST('overdue invoices: ' || COALESCE(CAST(p.c24 AS TEXT), '') || ', at least one without an amount or a due date' AS TEXT) WHEN 10 THEN CAST(COALESCE(CAST(p.c25 AS TEXT), '') || ' CZK overdue is under the tolerance' AS TEXT) WHEN 11 THEN CAST('overdue invoices: ' || COALESCE(CAST(p.c24 AS TEXT), '') || ', ' || COALESCE(CAST(p.c25 AS TEXT), '') || ' CZK in all' AS TEXT) END AS because,
       CASE p.c40 WHEN 4 THEN CAST(p.c24 AS BIGINT) WHEN 9 THEN CAST(p.c24 AS BIGINT) WHEN 10 THEN CAST(p.c24 AS BIGINT) WHEN 11 THEN CAST(p.c24 AS BIGINT) END AS "invoices_overdue",
       CASE p.c40 WHEN 4 THEN CAST(p.c25 AS DECIMAL(38,2)) WHEN 10 THEN CAST(p.c25 AS DECIMAL(38,2)) WHEN 11 THEN CAST(p.c25 AS DECIMAL(38,2)) END AS "amount_overdue",
       p.c37 AS ttr_refused,
       p.c38 AS ttr_refused_names,
       p.c39 AS ttr_explain
FROM s11 p
ORDER BY p.k0
