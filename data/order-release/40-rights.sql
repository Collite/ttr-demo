-- Who may release a block: the writing role of the database, which has to be there. It may call the procedure and gets no
-- right on any table; the procedure works with its owner's rights. Reading rights are not given here to anybody.
-- This file may run again.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE hartland;
GRANT USAGE ON SCHEMA hartland TO hartland_cz_writer;
GRANT EXECUTE ON PROCEDURE hartland.release_order_block(integer, text) TO hartland_cz_writer;
COMMIT;
