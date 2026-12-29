WITH s0 AS MATERIALIZED (
  SELECT p."id" AS k0
  FROM "p_0cd4519d" p
),
s1 AS MATERIALIZED (
  SELECT p.*,
         (SELECT count(*) FROM "p_0cd4519d" r WHERE r."id" = p.k0) AS c0
  FROM s0 p
),
s2 AS MATERIALIZED (
  SELECT p.*,
         CASE WHEN p.c0 = 1 THEN (SELECT CAST(r."state" AS TEXT) FROM "p_0cd4519d" r WHERE r."id" = p.k0 LIMIT 1) END AS c1,
         (p.c0 = 0) AS c2,
         (p.c0 > 1) AS c3,
         (SELECT count(*) FROM "p_0cd4519d" r WHERE r."id" = p.k0) AS c4
  FROM s1 p
),
s3 AS MATERIALIZED (
  SELECT p.*,
         CASE WHEN p.c4 = 1 THEN (SELECT CAST(r."data_day" AS DATE) FROM "p_0cd4519d" r WHERE r."id" = p.k0 LIMIT 1) END AS c5,
         (p.c4 = 0) AS c6,
         (p.c4 > 1) AS c7,
         CAST(:invoice_tolerance AS DECIMAL(12,2)) AS c8
  FROM s2 p
),
s4 AS MATERIALIZED (
  SELECT p.*,
         (p.c8 IS NULL) AS c9,
         CAST(p.c1 AS TEXT) AS c10
  FROM s3 p
),
s5 AS MATERIALIZED (
  SELECT p.*,
         ((p.c10 = 'active') IS TRUE) AS c11,
         ((p.c10 = 'released' OR p.c10 = 'withdrawn') IS TRUE) AS c12,
         ((p.c10 IS NULL) IS TRUE) AS c13
  FROM s4 p
),
s6 AS MATERIALIZED (
  SELECT p.*,
         (CASE WHEN p.c11 THEN 1 ELSE 0 END + CASE WHEN p.c12 THEN 1 ELSE 0 END + CASE WHEN p.c13 THEN 1 ELSE 0 END) AS c14
  FROM s5 p
),
s7 AS MATERIALIZED (
  SELECT p.*,
         (p.c14 > 1) AS c15,
         (chr(1) || chr(2) || chr(3) || chr(4) || chr(5) || chr(6) || chr(7) || chr(8) || chr(11) || chr(12) || chr(14) || chr(15) || chr(16) || chr(17) || chr(18) || chr(19) || chr(20) || chr(21) || chr(22) || chr(23) || chr(24) || chr(25) || chr(26) || chr(27) || chr(28) || chr(29) || chr(30) || chr(31)) AS c16,
         CASE WHEN p.c11 THEN 1 WHEN p.c12 THEN 2 WHEN p.c13 THEN 3 ELSE 4 END AS c17
  FROM s6 p
),
s8 AS MATERIALIZED (
  SELECT p.*,
         CASE p.c17 WHEN 1 THEN CAST('active' AS TEXT) WHEN 2 THEN CAST('not_active' AS TEXT) WHEN 3 THEN CAST('hand_over' AS TEXT) WHEN 4 THEN CAST('hand_over' AS TEXT) END AS c18,
         CASE p.c17 WHEN 1 THEN CAST('the block is active' AS TEXT) WHEN 2 THEN CAST('the block is already ' || COALESCE(p.c10, '') AS TEXT) WHEN 3 THEN CAST('the block has no state' AS TEXT) WHEN 4 THEN CAST('the block is in the state ' || COALESCE(p.c10, '') || ', which no rule covers' AS TEXT) END AS c19,
         (SELECT count(*) FROM "p_e27706ab" r WHERE r."id" = p.k0) AS c20,
         (SELECT CASE WHEN count(*) FILTER (WHERE CAST(r."open_amount" AS DECIMAL(14,2)) IS NULL) > 0 THEN NULL ELSE CAST(COALESCE(sum(CAST(r."open_amount" AS DECIMAL(14,2))), 0) AS DECIMAL(38,2)) END FROM "p_e27706ab" r WHERE r."id" = p.k0) AS c21
  FROM s7 p
),
s9 AS MATERIALIZED (
  SELECT p.*,
         ((p.c18 = 'not_active') IS TRUE) AS c22,
         ((p.c18 = 'hand_over') IS TRUE) AS c23,
         ((p.c5 IS NULL) IS TRUE) AS c24,
         ((p.c18 = 'active') IS TRUE) AND ((p.c20 = CAST(0 AS BIGINT)) IS TRUE) AS c25,
         ((p.c21 IS NULL) IS TRUE) AS c26,
         ((p.c18 = 'active') IS TRUE) AND ((p.c21 < p.c8) IS TRUE) AS c27,
         CASE WHEN p.c2 OR p.c6 OR p.c9 THEN 'missing_input' WHEN p.c3 OR p.c7 THEN 'two_rows' WHEN p.c15 THEN 'two_rows' END AS c28,
         CASE WHEN p.c2 OR p.c6 OR p.c9 THEN concat_ws(', ', CASE WHEN p.c2 THEN 'state' END, CASE WHEN p.c6 THEN 'data_day' END, CASE WHEN p.c9 THEN 'tolerance' END) WHEN p.c3 OR p.c7 THEN concat_ws(', ', CASE WHEN p.c3 THEN 'state' END, CASE WHEN p.c7 THEN 'data_day' END) WHEN p.c15 THEN concat_ws(', ', CASE WHEN p.c15 THEN 'block' END) END AS c29
  FROM s8 p
),
s10 AS MATERIALIZED (
  SELECT p.*,
         '{"bindings":[' || '{"name":"block","value":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c18, p.c16, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}' || ',' || '{"name":"n","value":' || COALESCE(CAST(p.c20 AS TEXT), 'null') || '}' || ',' || '{"name":"owed","value":' || COALESCE(CAST(p.c21 AS TEXT), 'null') || '}' || '],"tables":[' || '{"table":"block","mode":"exclusive","rows":[' || CASE WHEN p.c11 THEN '{"row":1,"fired":true}' ELSE '{"row":1,"fired":false,"failed":{"column":"state","test":"\"active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c10, p.c16, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c12 THEN '{"row":2,"fired":true}' ELSE '{"row":2,"fired":false,"failed":{"column":"state","test":"\"released\", \"withdrawn\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c10, p.c16, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c13 THEN '{"row":3,"fired":true}' ELSE '{"row":3,"fired":false,"failed":{"column":"state","test":"null","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c10, p.c16, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ']}' || ',' || '{"table":"overdue_invoice","mode":"first","rows":[' || CASE WHEN p.c22 THEN '{"row":1,"fired":true}' ELSE '{"row":1,"fired":false,"failed":{"column":"block","test":"\"not_active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c18, p.c16, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c23 AND (p.c22) THEN '{"row":2,"fired":false}' WHEN p.c23 THEN '{"row":2,"fired":true}' ELSE '{"row":2,"fired":false,"failed":{"column":"block","test":"\"hand_over\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c18, p.c16, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c24 AND (p.c22 OR p.c23) THEN '{"row":3,"fired":false}' WHEN p.c24 THEN '{"row":3,"fired":true}' ELSE '{"row":3,"fired":false,"failed":{"column":"data_day","test":"null","actual":' || COALESCE('"' || CAST(p.c5 AS TEXT) || '"', 'null') || '}}' END || ',' || CASE WHEN p.c25 AND (p.c22 OR p.c23 OR p.c24) THEN '{"row":4,"fired":false}' WHEN p.c25 THEN '{"row":4,"fired":true}' WHEN NOT ((p.c18 = 'active') IS TRUE) THEN '{"row":4,"fired":false,"failed":{"column":"block","test":"\"active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c18, p.c16, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' ELSE '{"row":4,"fired":false,"failed":{"column":"n","test":"0","actual":' || COALESCE(CAST(p.c20 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c26 AND (p.c22 OR p.c23 OR p.c24 OR p.c25) THEN '{"row":5,"fired":false}' WHEN p.c26 THEN '{"row":5,"fired":true}' ELSE '{"row":5,"fired":false,"failed":{"column":"owed","test":"null","actual":' || COALESCE(CAST(p.c21 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c27 AND (p.c22 OR p.c23 OR p.c24 OR p.c25 OR p.c26) THEN '{"row":6,"fired":false}' WHEN p.c27 THEN '{"row":6,"fired":true}' WHEN NOT ((p.c18 = 'active') IS TRUE) THEN '{"row":6,"fired":false,"failed":{"column":"block","test":"\"active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c18, p.c16, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' ELSE '{"row":6,"fired":false,"failed":{"column":"owed","test":"< tolerance","actual":' || COALESCE(CAST(p.c21 AS TEXT), 'null') || '}}' END || ']}' || ']}' AS c30,
         CASE WHEN p.c28 IS NULL THEN CASE WHEN p.c22 THEN 1 WHEN p.c23 THEN 2 WHEN p.c24 THEN 3 WHEN p.c25 THEN 4 WHEN p.c26 THEN 5 WHEN p.c27 THEN 6 ELSE 7 END END AS c31
  FROM s9 p
)
SELECT p.k0 AS "id",
       CASE p.c31 WHEN 1 THEN CAST('not_active' AS TEXT) WHEN 2 THEN CAST('hand_over' AS TEXT) WHEN 3 THEN CAST('hand_over' AS TEXT) WHEN 4 THEN CAST('release' AS TEXT) WHEN 5 THEN CAST('hand_over' AS TEXT) WHEN 6 THEN CAST('release' AS TEXT) WHEN 7 THEN CAST('keep' AS TEXT) END AS route,
       CASE p.c31 WHEN 1 THEN CAST(COALESCE(p.c19, '') AS TEXT) WHEN 2 THEN CAST(COALESCE(p.c19, '') AS TEXT) WHEN 3 THEN CAST('the last day of the data is not known' AS TEXT) WHEN 4 THEN CAST('no invoice is overdue' AS TEXT) WHEN 5 THEN CAST('overdue invoices: ' || COALESCE(CAST(p.c20 AS TEXT), '') || ', at least one without an amount' AS TEXT) WHEN 6 THEN CAST(COALESCE(CAST(p.c21 AS TEXT), '') || ' CZK overdue is under the tolerance' AS TEXT) WHEN 7 THEN CAST('overdue invoices: ' || COALESCE(CAST(p.c20 AS TEXT), '') || ', ' || COALESCE(CAST(p.c21 AS TEXT), '') || ' CZK in all' AS TEXT) END AS because,
       CASE p.c31 WHEN 5 THEN CAST(p.c20 AS BIGINT) WHEN 6 THEN CAST(p.c20 AS BIGINT) WHEN 7 THEN CAST(p.c20 AS BIGINT) END AS "invoices_overdue",
       CASE p.c31 WHEN 6 THEN CAST(p.c21 AS DECIMAL(38,2)) WHEN 7 THEN CAST(p.c21 AS DECIMAL(38,2)) END AS "amount_overdue",
       p.c28 AS ttr_refused,
       p.c29 AS ttr_refused_names,
       p.c30 AS ttr_explain
FROM s10 p
ORDER BY p.k0
