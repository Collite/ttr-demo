-- The way back to the state after the first run: every order that has a block is held again, the released blocks are active,
-- the calls are forgotten. For a demo; a key that was used before may be used again. This file may run again.
-- No calls while it runs, or run it again after them: a call that has not ended yet can leave its order released although
-- the blocks are active again. verify.sql sees that.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE hartland;
-- The orders first, as the procedure does it, so that the two are not a deadlock.
UPDATE hartland.sales_order o SET status = 'held'
WHERE o.status <> 'held' AND EXISTS (SELECT FROM hartland.order_block b WHERE b.sales_order_id = o.sales_order_id);
UPDATE hartland.order_block SET state = 'active', released_at = NULL WHERE state = 'released';
DELETE FROM hartland.order_block_call;
COMMIT;
