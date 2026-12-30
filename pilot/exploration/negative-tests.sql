-- DRAFT ONLY. Isolated disposable PostgreSQL; execute as superuser after provision.sql.
-- This is role simulation, not verification of real identities or scope claims.
\set ON_ERROR_STOP on
BEGIN;
CREATE ROLE nh_story_test_allowed NOLOGIN NOINHERIT;
CREATE ROLE nh_story_test_denied NOLOGIN NOINHERIT;
CREATE ROLE nh_story_test_dc5 NOLOGIN NOINHERIT;
GRANT nh_story_reader TO nh_story_test_allowed;

SET SESSION AUTHORIZATION nh_story_test_allowed;
SET LOCAL ROLE nh_story_reader;
DO $test$
DECLARE scene text;
BEGIN
  FOREACH scene IN ARRAY ARRAY['chrudim','stock','targets','season','tv','visits','stores','loans','refunds'] LOOP
    EXECUTE format('SELECT 1 FROM nh_story_output.%I LIMIT 1', scene);
  END LOOP;
  BEGIN
    PERFORM 1 FROM hartland.complaint LIMIT 1;
    RAISE EXCEPTION 'base read unexpectedly allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    EXECUTE 'CREATE TABLE nh_story_output.unwanted (id integer)';
    RAISE EXCEPTION 'write unexpectedly allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
RESET ROLE;
RESET SESSION AUTHORIZATION;

SET SESSION AUTHORIZATION nh_story_test_denied;
DO $test$
BEGIN
  BEGIN
    PERFORM 1 FROM nh_story_output.chrudim LIMIT 1;
    RAISE EXCEPTION 'unauthorized read unexpectedly allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    EXECUTE 'SET LOCAL ROLE nh_story_reader';
    RAISE EXCEPTION 'unauthorized role change unexpectedly allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
RESET SESSION AUTHORIZATION;

SET SESSION AUTHORIZATION nh_story_test_dc5;
DO $test$
BEGIN
  BEGIN
    PERFORM 1 FROM nh_story_output.chrudim LIMIT 1;
    RAISE EXCEPTION 'restricted read unexpectedly allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    EXECUTE 'SET LOCAL ROLE nh_story_reader';
    RAISE EXCEPTION 'restricted role change unexpectedly allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
RESET SESSION AUTHORIZATION;

-- Revocation is checked using the same synthetic principal before rollback.
REVOKE nh_story_reader FROM nh_story_test_allowed;
SET SESSION AUTHORIZATION nh_story_test_allowed;
DO $test$
BEGIN
  BEGIN
    EXECUTE 'SET LOCAL ROLE nh_story_reader';
    RAISE EXCEPTION 'revoked role change unexpectedly allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM 1 FROM nh_story_output.chrudim LIMIT 1;
    RAISE EXCEPTION 'revoked read unexpectedly allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
RESET SESSION AUTHORIZATION;
ROLLBACK;
