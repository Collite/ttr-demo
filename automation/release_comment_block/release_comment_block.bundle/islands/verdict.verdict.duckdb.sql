WITH s0 AS MATERIALIZED (
  SELECT p."id" AS k0
  FROM "p_05a41670" p
),
s1 AS MATERIALIZED (
  SELECT p.*,
         (SELECT count(*) FROM "p_05a41670" r WHERE r."id" = p.k0) AS c0
  FROM s0 p
),
s2 AS MATERIALIZED (
  SELECT p.*,
         CASE WHEN p.c0 = 1 THEN (SELECT CAST(r."state" AS TEXT) FROM "p_05a41670" r WHERE r."id" = p.k0 LIMIT 1) END AS c1,
         (p.c0 = 0) AS c2,
         (p.c0 > 1) AS c3
  FROM s1 p
),
s3 AS MATERIALIZED (
  SELECT p.*,
         CAST(p.c1 AS TEXT) AS c4
  FROM s2 p
),
s4 AS MATERIALIZED (
  SELECT p.*,
         ((p.c4 = 'active') IS TRUE) AS c5,
         ((p.c4 = 'released' OR p.c4 = 'withdrawn') IS TRUE) AS c6,
         ((p.c4 IS NULL) IS TRUE) AS c7
  FROM s3 p
),
s5 AS MATERIALIZED (
  SELECT p.*,
         (CASE WHEN p.c5 THEN 1 ELSE 0 END + CASE WHEN p.c6 THEN 1 ELSE 0 END + CASE WHEN p.c7 THEN 1 ELSE 0 END) AS c8
  FROM s4 p
),
s6 AS MATERIALIZED (
  SELECT p.*,
         (p.c8 > 1) AS c9,
         (chr(1) || chr(2) || chr(3) || chr(4) || chr(5) || chr(6) || chr(7) || chr(8) || chr(11) || chr(12) || chr(14) || chr(15) || chr(16) || chr(17) || chr(18) || chr(19) || chr(20) || chr(21) || chr(22) || chr(23) || chr(24) || chr(25) || chr(26) || chr(27) || chr(28) || chr(29) || chr(30) || chr(31)) AS c10,
         CASE WHEN p.c5 THEN 1 WHEN p.c6 THEN 2 WHEN p.c7 THEN 3 ELSE 4 END AS c11
  FROM s5 p
),
s7 AS MATERIALIZED (
  SELECT p.*,
         CASE p.c11 WHEN 1 THEN CAST('active' AS TEXT) WHEN 2 THEN CAST('not_active' AS TEXT) WHEN 3 THEN CAST('hand_over' AS TEXT) WHEN 4 THEN CAST('hand_over' AS TEXT) END AS c12,
         CASE p.c11 WHEN 1 THEN CAST('the block is active' AS TEXT) WHEN 2 THEN CAST('the block is already ' || COALESCE(p.c4, '') AS TEXT) WHEN 3 THEN CAST('the block has no state' AS TEXT) WHEN 4 THEN CAST('the block is in the state ' || COALESCE(p.c4, '') || ', which no rule covers' AS TEXT) END AS c13,
         (SELECT count(*) FROM "p_cffe2482" r WHERE r."id" = p.k0) AS c14,
         (SELECT count(*) FROM "types" r WHERE r."id" = p.k0) AS c15
  FROM s6 p
),
s8 AS MATERIALIZED (
  SELECT p.*,
         (p.c14 <> p.c15) AS c16,
         (SELECT CASE WHEN count(*) FILTER (WHERE m.t) > 0 THEN TRUE WHEN count(*) FILTER (WHERE m.t IS NULL) > 0 THEN NULL ELSE FALSE END FROM (SELECT CAST((COALESCE(CAST(r."remark_type" AS TEXT), 'unknown') = 'unknown') AS BOOLEAN) AS t FROM "types" r WHERE r."id" = p.k0) m) AS c17,
         (SELECT CASE WHEN count(*) FILTER (WHERE m.t) > 0 THEN TRUE WHEN count(*) FILTER (WHERE m.t IS NULL) > 0 THEN NULL ELSE FALSE END FROM (SELECT CAST((COALESCE(CAST(r."remark_type" AS TEXT), 'unknown') = 'more_than_one') AS BOOLEAN) AS t FROM "types" r WHERE r."id" = p.k0) m) AS c18,
         (SELECT CASE WHEN count(*) FILTER (WHERE m.t) > 0 THEN TRUE WHEN count(*) FILTER (WHERE m.t IS NULL) > 0 THEN NULL ELSE FALSE END FROM (SELECT CAST((COALESCE(CAST(r."remark_type" AS TEXT), 'unknown') = 'change_order') AS BOOLEAN) AS t FROM "types" r WHERE r."id" = p.k0) m) AS c19,
         (SELECT CASE WHEN count(*) FILTER (WHERE m.t) > 0 THEN TRUE WHEN count(*) FILTER (WHERE m.t IS NULL) > 0 THEN NULL ELSE FALSE END FROM (SELECT CAST((COALESCE(CAST(r."remark_type" AS TEXT), 'unknown') = 'hold') AS BOOLEAN) AS t FROM "types" r WHERE r."id" = p.k0) m) AS c20,
         (SELECT CASE WHEN count(*) FILTER (WHERE NOT m.t) > 0 THEN FALSE WHEN count(*) FILTER (WHERE m.t IS NULL) > 0 THEN NULL ELSE TRUE END FROM (SELECT CAST((COALESCE(CAST(r."remark_type" AS TEXT), 'unknown') IN ('release_now', 'no_request')) AS BOOLEAN) AS t FROM "types" r WHERE r."id" = p.k0) m) AS c21,
         ((p.c12 = 'not_active') IS TRUE) AS c22,
         ((p.c12 = 'hand_over') IS TRUE) AS c23,
         ((p.c14 = CAST(0 AS BIGINT)) IS TRUE) AS c24
  FROM s7 p
),
s9 AS MATERIALIZED (
  SELECT p.*,
         ((p.c16 = TRUE) IS TRUE) AS c25,
         ((p.c17 = TRUE) IS TRUE) AS c26,
         ((p.c18 = TRUE) IS TRUE) AS c27,
         ((p.c19 = TRUE) IS TRUE) AS c28,
         ((p.c20 = TRUE) IS TRUE) AS c29,
         ((p.c12 = 'active') IS TRUE) AND ((p.c21 = TRUE) IS TRUE) AS c30,
         CASE WHEN p.c2 THEN 'missing_input' WHEN p.c3 THEN 'two_rows' WHEN p.c9 THEN 'two_rows' END AS c31,
         CASE WHEN p.c2 THEN concat_ws(', ', CASE WHEN p.c2 THEN 'state' END) WHEN p.c3 THEN concat_ws(', ', CASE WHEN p.c3 THEN 'state' END) WHEN p.c9 THEN concat_ws(', ', CASE WHEN p.c9 THEN 'block' END) END AS c32
  FROM s8 p
),
s10 AS MATERIALIZED (
  SELECT p.*,
         '{"bindings":[' || '{"name":"block","value":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c12, p.c10, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}' || ',' || '{"name":"read","value":' || COALESCE(CAST(p.c14 AS TEXT), 'null') || '}' || ',' || '{"name":"typed","value":' || COALESCE(CAST(p.c15 AS TEXT), 'null') || '}' || ',' || '{"name":"lost","value":' || COALESCE(CAST(p.c16 AS TEXT), 'null') || '}' || ',' || '{"name":"unclear","value":' || COALESCE(CAST(p.c17 AS TEXT), 'null') || '}' || ',' || '{"name":"several","value":' || COALESCE(CAST(p.c18 AS TEXT), 'null') || '}' || ',' || '{"name":"change","value":' || COALESCE(CAST(p.c19 AS TEXT), 'null') || '}' || ',' || '{"name":"wait","value":' || COALESCE(CAST(p.c20 AS TEXT), 'null') || '}' || ',' || '{"name":"harmless","value":' || COALESCE(CAST(p.c21 AS TEXT), 'null') || '}' || '],"tables":[' || '{"table":"block","mode":"exclusive","rows":[' || CASE WHEN p.c5 THEN '{"row":1,"fired":true}' ELSE '{"row":1,"fired":false,"failed":{"column":"state","test":"\"active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c4, p.c10, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c6 THEN '{"row":2,"fired":true}' ELSE '{"row":2,"fired":false,"failed":{"column":"state","test":"\"released\", \"withdrawn\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c4, p.c10, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c7 THEN '{"row":3,"fired":true}' ELSE '{"row":3,"fired":false,"failed":{"column":"state","test":"null","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c4, p.c10, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ']}' || ',' || '{"table":"comment_block","mode":"first","rows":[' || CASE WHEN p.c22 THEN '{"row":1,"fired":true}' ELSE '{"row":1,"fired":false,"failed":{"column":"block","test":"\"not_active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c12, p.c10, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c23 AND (p.c22) THEN '{"row":2,"fired":false}' WHEN p.c23 THEN '{"row":2,"fired":true}' ELSE '{"row":2,"fired":false,"failed":{"column":"block","test":"\"hand_over\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c12, p.c10, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' END || ',' || CASE WHEN p.c24 AND (p.c22 OR p.c23) THEN '{"row":3,"fired":false}' WHEN p.c24 THEN '{"row":3,"fired":true}' ELSE '{"row":3,"fired":false,"failed":{"column":"read","test":"0","actual":' || COALESCE(CAST(p.c14 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c25 AND (p.c22 OR p.c23 OR p.c24) THEN '{"row":4,"fired":false}' WHEN p.c25 THEN '{"row":4,"fired":true}' ELSE '{"row":4,"fired":false,"failed":{"column":"lost","test":"true","actual":' || COALESCE(CAST(p.c16 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c26 AND (p.c22 OR p.c23 OR p.c24 OR p.c25) THEN '{"row":5,"fired":false}' WHEN p.c26 THEN '{"row":5,"fired":true}' ELSE '{"row":5,"fired":false,"failed":{"column":"unclear","test":"true","actual":' || COALESCE(CAST(p.c17 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c27 AND (p.c22 OR p.c23 OR p.c24 OR p.c25 OR p.c26) THEN '{"row":6,"fired":false}' WHEN p.c27 THEN '{"row":6,"fired":true}' ELSE '{"row":6,"fired":false,"failed":{"column":"several","test":"true","actual":' || COALESCE(CAST(p.c18 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c28 AND (p.c22 OR p.c23 OR p.c24 OR p.c25 OR p.c26 OR p.c27) THEN '{"row":7,"fired":false}' WHEN p.c28 THEN '{"row":7,"fired":true}' ELSE '{"row":7,"fired":false,"failed":{"column":"change","test":"true","actual":' || COALESCE(CAST(p.c19 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c29 AND (p.c22 OR p.c23 OR p.c24 OR p.c25 OR p.c26 OR p.c27 OR p.c28) THEN '{"row":8,"fired":false}' WHEN p.c29 THEN '{"row":8,"fired":true}' ELSE '{"row":8,"fired":false,"failed":{"column":"wait","test":"true","actual":' || COALESCE(CAST(p.c20 AS TEXT), 'null') || '}}' END || ',' || CASE WHEN p.c30 AND (p.c22 OR p.c23 OR p.c24 OR p.c25 OR p.c26 OR p.c27 OR p.c28 OR p.c29) THEN '{"row":9,"fired":false}' WHEN p.c30 THEN '{"row":9,"fired":true}' WHEN NOT ((p.c12 = 'active') IS TRUE) THEN '{"row":9,"fired":false,"failed":{"column":"block","test":"\"active\"","actual":' || COALESCE('"' || replace(replace(replace(replace(replace(translate(p.c12, p.c10, repeat(' ', 28)), '\', '\\'), '"', '\"'), chr(10), '\n'), chr(13), '\r'), chr(9), '\t') || '"', 'null') || '}}' ELSE '{"row":9,"fired":false,"failed":{"column":"harmless","test":"true","actual":' || COALESCE(CAST(p.c21 AS TEXT), 'null') || '}}' END || ']}' || ']}' AS c33,
         CASE WHEN p.c31 IS NULL THEN CASE WHEN p.c22 THEN 1 WHEN p.c23 THEN 2 WHEN p.c24 THEN 3 WHEN p.c25 THEN 4 WHEN p.c26 THEN 5 WHEN p.c27 THEN 6 WHEN p.c28 THEN 7 WHEN p.c29 THEN 8 WHEN p.c30 THEN 9 ELSE 10 END END AS c34
  FROM s9 p
)
SELECT p.k0 AS "id",
       CASE p.c34 WHEN 1 THEN CAST('not_active' AS TEXT) WHEN 2 THEN CAST('hand_over' AS TEXT) WHEN 3 THEN CAST('hand_over' AS TEXT) WHEN 4 THEN CAST('hand_over' AS TEXT) WHEN 5 THEN CAST('hand_over' AS TEXT) WHEN 6 THEN CAST('hand_over' AS TEXT) WHEN 7 THEN CAST('hand_over' AS TEXT) WHEN 8 THEN CAST('keep' AS TEXT) WHEN 9 THEN CAST('release' AS TEXT) WHEN 10 THEN CAST('hand_over' AS TEXT) END AS route,
       CASE p.c34 WHEN 1 THEN CAST(COALESCE(p.c13, '') AS TEXT) WHEN 2 THEN CAST(COALESCE(p.c13, '') AS TEXT) WHEN 3 THEN CAST('the block has no remark' AS TEXT) WHEN 4 THEN CAST('remarks read: ' || COALESCE(CAST(p.c14 AS TEXT), '') || ', typed: ' || COALESCE(CAST(p.c15 AS TEXT), '') AS TEXT) WHEN 5 THEN CAST('at least one remark is not clear' AS TEXT) WHEN 6 THEN CAST('at least one remark asks for more than one thing' AS TEXT) WHEN 7 THEN CAST('the customer asks for a change of the order' AS TEXT) WHEN 8 THEN CAST('the customer asks to wait' AS TEXT) WHEN 9 THEN CAST('remarks read: ' || COALESCE(CAST(p.c14 AS TEXT), '') || ', none asks to wait or for a change' AS TEXT) WHEN 10 THEN CAST('no rule covers these remarks' AS TEXT) END AS because,
       CASE p.c34 WHEN 4 THEN CAST(p.c14 AS BIGINT) WHEN 5 THEN CAST(p.c14 AS BIGINT) WHEN 6 THEN CAST(p.c14 AS BIGINT) WHEN 7 THEN CAST(p.c14 AS BIGINT) WHEN 8 THEN CAST(p.c14 AS BIGINT) WHEN 9 THEN CAST(p.c14 AS BIGINT) WHEN 10 THEN CAST(p.c14 AS BIGINT) END AS "remarks_read",
       CASE p.c34 WHEN 4 THEN CAST(p.c15 AS BIGINT) END AS "remarks_typed",
       p.c31 AS ttr_refused,
       p.c32 AS ttr_refused_names,
       p.c33 AS ttr_explain
FROM s10 p
ORDER BY p.k0
