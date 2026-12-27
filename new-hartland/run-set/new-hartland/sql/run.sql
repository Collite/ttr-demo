\set ON_ERROR_STOP on
-- Run in a fresh psql session against an already prepared, trusted pilot schema.
BEGIN TRANSACTION READ ONLY;
SET TRANSACTION READ ONLY;
SET LOCAL search_path = pg_catalog, hartland, pg_temp;
SET LOCAL statement_timeout = '2min';
SET LOCAL lock_timeout = '5s';
SET LOCAL idle_in_transaction_session_timeout = '5min';
\echo 'Chrudim investigation'
\ir chrudim.sql
\echo 'S1: seasonality'
\ir season.sql
\echo 'S2: TV offers'
\ir tv.sql
\echo 'S3: visits'
\ir visits.sql
\echo 'S4: store mix'
\ir stores.sql
\echo 'S5: display loans'
\ir loans.sql
\echo 'S6: promotion targets'
\ir targets.sql
\echo 'Stock'
\ir stock.sql
\echo 'Refunds'
\ir refunds.sql
ROLLBACK;
