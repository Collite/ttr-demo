-- Checks the tables, the procedure and the rights, and prints the counts. It changes nothing and fails with the reason.
-- After the first run and after reset.sql at least twenty orders have all three types active; for another number:
--   psql -v min_all_three=<n> -f verify.sql
\set ON_ERROR_STOP on
\if :{?min_all_three} \else \set min_all_three 20 \endif
BEGIN READ ONLY;
SELECT set_config('order_release.min_all_three', :'min_all_three', true) \g /dev/null

DO $$
DECLARE
    n bigint;
    procedure_oid oid := to_regprocedure('hartland.release_order_block(integer, text)');
BEGIN
    SELECT count(*) INTO n FROM hartland.sales_order o
    WHERE o.status = 'held' AND NOT EXISTS
        (SELECT FROM hartland.order_block b WHERE b.sales_order_id = o.sales_order_id AND b.block_type = 'payment');
    IF n > 0 THEN RAISE EXCEPTION 'order-release: % held orders have no payment block', n; END IF;

    SELECT count(*) INTO n FROM hartland.sales_order o
    WHERE o.status = 'held' AND NOT EXISTS
        (SELECT FROM hartland.order_block b WHERE b.sales_order_id = o.sales_order_id AND b.state = 'active');
    IF n > 0 THEN RAISE EXCEPTION 'order-release: % held orders have no active block', n; END IF;

    SELECT count(*) INTO n FROM hartland.order_block b JOIN hartland.sales_order o USING (sales_order_id)
    WHERE b.state = 'active' AND o.status = 'released';
    IF n > 0 THEN RAISE EXCEPTION 'order-release: % active blocks are of a released order', n; END IF;

    SELECT count(*) INTO n
    FROM (SELECT DISTINCT sales_order_id FROM hartland.order_block WHERE block_type = 'comment') b
    FULL JOIN (SELECT DISTINCT sales_order_id FROM hartland.order_remark) r USING (sales_order_id)
    WHERE b.sales_order_id IS NULL OR r.sales_order_id IS NULL;
    IF n > 0 THEN RAISE EXCEPTION 'order-release: % orders have a comment block or a remark without the other', n; END IF;

    SELECT count(*) INTO n FROM (SELECT FROM hartland.order_block WHERE state = 'active'
                                 GROUP BY sales_order_id HAVING count(*) = 3) x;
    IF n < current_setting('order_release.min_all_three')::bigint THEN
        RAISE EXCEPTION 'order-release: only % orders have all three types active', n;
    END IF;

    IF NOT EXISTS (SELECT FROM pg_constraint c WHERE c.conrelid = 'hartland.order_block_call'::regclass
                   AND pg_get_constraintdef(c.oid) = 'PRIMARY KEY (action_id)') THEN
        RAISE EXCEPTION 'order-release: the calls have lost their key';
    END IF;

    IF procedure_oid IS NULL THEN RAISE EXCEPTION 'order-release: the procedure is not there'; END IF;
    IF NOT (SELECT p.prosecdef AND pg_get_userbyid(p.proowner) = 'hartland'
                   AND p.proconfig IS NOT DISTINCT FROM ARRAY['search_path=pg_catalog, pg_temp'] FROM pg_proc p WHERE p.oid = procedure_oid) THEN
        RAISE EXCEPTION 'order-release: the procedure has another owner, another search_path or its caller''s rights';
    END IF;
    IF EXISTS (SELECT FROM pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
               WHERE p.oid = procedure_oid AND a.grantee NOT IN (p.proowner, to_regrole('hartland_cz_writer'))) THEN
        RAISE EXCEPTION 'order-release: somebody besides hartland_cz_writer may call the procedure';
    END IF;
    IF NOT (has_schema_privilege('hartland_cz_writer', 'hartland', 'USAGE')
            AND has_function_privilege('hartland_cz_writer', procedure_oid, 'EXECUTE')) THEN
        RAISE EXCEPTION 'order-release: hartland_cz_writer cannot call the procedure';
    END IF;
    -- Also one whose rights the writer has only after SET ROLE.
    IF EXISTS (SELECT FROM pg_auth_members m WHERE m.member = to_regrole('hartland_cz_writer')) THEN
        RAISE EXCEPTION 'order-release: hartland_cz_writer is a member of another role';
    END IF;
    IF has_schema_privilege('hartland_cz_writer', 'hartland', 'CREATE') THEN
        RAISE EXCEPTION 'order-release: hartland_cz_writer may create in the schema';
    END IF;
    IF EXISTS (SELECT FROM pg_proc p WHERE p.pronamespace = 'hartland'::regnamespace AND p.oid <> procedure_oid
               AND has_function_privilege('hartland_cz_writer', p.oid, 'EXECUTE')) THEN
        RAISE EXCEPTION 'order-release: hartland_cz_writer may call something else in the schema';
    END IF;
    IF has_function_privilege('hartland_cz_writer', procedure_oid, 'EXECUTE WITH GRANT OPTION')
       OR has_schema_privilege('hartland_cz_writer', 'hartland', 'USAGE WITH GRANT OPTION') THEN
        RAISE EXCEPTION 'order-release: hartland_cz_writer may pass its right on';
    END IF;
    IF EXISTS (SELECT FROM pg_class c
               WHERE c.relnamespace = 'hartland'::regnamespace AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
                 AND (has_table_privilege('hartland_cz_writer', c.oid, 'SELECT, INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER')
                      OR has_any_column_privilege('hartland_cz_writer', c.oid, 'SELECT, INSERT, UPDATE, REFERENCES'))) THEN
        RAISE EXCEPTION 'order-release: hartland_cz_writer has a right on a table';
    END IF;
END $$;

SELECT block_type, state, count(*) FROM hartland.order_block GROUP BY block_type, state ORDER BY block_type, state;
SELECT count(*) AS orders_with_all_three_active
FROM (SELECT FROM hartland.order_block WHERE state = 'active' GROUP BY sales_order_id HAVING count(*) = 3) x;
-- Every Czech remark has a letter that English does not.
SELECT CASE WHEN remark ~ '[áčďéěíňóřšťúůýž]' THEN 'cs' ELSE 'en' END AS language, count(*) AS remarks,
       count(DISTINCT remark) AS wordings
FROM hartland.order_remark GROUP BY language ORDER BY language;
SELECT result_code, count(*) AS calls FROM hartland.order_block_call GROUP BY result_code ORDER BY result_code;
COMMIT;
