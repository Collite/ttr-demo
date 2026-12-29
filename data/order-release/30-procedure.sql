-- Release one block. With the last active block the order goes from `held` to `released` and keeps its `hold_reason`.
--
--   CALL hartland.release_order_block(<block_id>, <action_id>, NULL);
--
--   0  the block is released
--   1  the block is not active any more
--   2  there is no such block
--   3  the order is not held
--   4  the key was used for another block
--
-- `action_id` is the caller's key for this one release. The same key with the same block gets the first answer again and
-- changes nothing, also when the two calls come at the same moment: the second waits for the first. Code 4 changes nothing
-- and is not recorded; the first record stays.
-- The caller's transaction decides: there is no COMMIT or ROLLBACK in here. Every level but READ COMMITTED, the default, is
-- refused: at REPEATABLE READ a call that waited for another one of the same order would not see what that one did.
-- This file may run again; it replaces the procedure and keeps its rights.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE hartland;

CREATE OR REPLACE PROCEDURE hartland.release_order_block(block_id integer, action_id text, OUT result_code integer)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    first_call hartland.order_block_call%ROWTYPE;
    of_order hartland.order_block.sales_order_id%TYPE;
    order_status hartland.sales_order.status%TYPE;
    block_state hartland.order_block.state%TYPE;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION 'a block is released only at READ COMMITTED' USING ERRCODE = 'invalid_transaction_state';
    END IF;
    IF release_order_block.block_id IS NULL THEN
        RAISE EXCEPTION 'block_id is missing' USING ERRCODE = 'null_value_not_allowed';
    END IF;
    IF coalesce(release_order_block.action_id, '') = '' THEN
        RAISE EXCEPTION 'action_id is missing' USING ERRCODE = 'null_value_not_allowed';
    END IF;

    -- One call of a key at a time, until the caller's transaction ends.
    PERFORM pg_advisory_xact_lock(hashtextextended('hartland.release_order_block ' || release_order_block.action_id, 0));
    SELECT * INTO first_call FROM hartland.order_block_call c WHERE c.action_id = release_order_block.action_id;
    IF FOUND THEN
        result_code := CASE WHEN first_call.block_id = release_order_block.block_id THEN first_call.result_code ELSE 4 END;
        RETURN;
    END IF;

    SELECT b.sales_order_id INTO of_order FROM hartland.order_block b WHERE b.block_id = release_order_block.block_id;
    IF NOT FOUND THEN
        result_code := 2;
    ELSE
        -- The order's row first, always: whoever releases another of its blocks waits here, and what is read after this
        -- line is what the call before left.
        SELECT o.status INTO order_status FROM hartland.sales_order o WHERE o.sales_order_id = of_order FOR UPDATE;
        SELECT b.state INTO block_state FROM hartland.order_block b WHERE b.block_id = release_order_block.block_id FOR UPDATE;
        IF block_state <> 'active' THEN
            result_code := 1;
        ELSIF order_status <> 'held' THEN
            result_code := 3;
        ELSE
            UPDATE hartland.order_block b SET state = 'released', released_at = now()
            WHERE b.block_id = release_order_block.block_id;
            IF NOT EXISTS (SELECT FROM hartland.order_block b WHERE b.sales_order_id = of_order AND b.state = 'active') THEN
                UPDATE hartland.sales_order o SET status = 'released' WHERE o.sales_order_id = of_order;
            END IF;
            result_code := 0;
        END IF;
    END IF;

    INSERT INTO hartland.order_block_call (action_id, block_id, result_code)
    VALUES (release_order_block.action_id, release_order_block.block_id, release_order_block.result_code);
END $$;

-- In the same transaction, so that there is no moment at which everybody may call it.
REVOKE ALL ON PROCEDURE hartland.release_order_block(integer, text) FROM PUBLIC;
COMMIT;
