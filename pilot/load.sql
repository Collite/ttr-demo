-- PostgreSQL 16, fresh isolated cluster only. Run psql -X from the prepared seed directory.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL lock_timeout = '3s';
SET LOCAL search_path = pg_catalog;
DO $$
BEGIN
    IF current_database() <> 'hartland' OR to_regnamespace('hartland') IS NOT NULL
       OR to_regnamespace('nh_input') IS NOT NULL OR to_regrole('nh_reader') IS NOT NULL THEN
        RAISE EXCEPTION 'Expected an empty, isolated hartland database and unused reader role';
    END IF;
END $$;
\ir base.sql
\ir grants.sql
\ir feeds.sql
COMMIT;
