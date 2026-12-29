-- What holds an order: the records of its blocks, the remarks on it, and the calls that released blocks.
-- Run once, by the operator, on the database of the release's schema `hartland`. A second run is refused.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE hartland;

CREATE TABLE hartland.order_block (
    block_id integer NOT NULL,
    sales_order_id bigint NOT NULL,
    block_type text NOT NULL CHECK (block_type IN ('comment', 'payment', 'stock')),
    state text NOT NULL CHECK (state IN ('active', 'released', 'withdrawn')),
    raised_on date NOT NULL,
    released_at timestamptz,
    CONSTRAINT order_block_pkey PRIMARY KEY (block_id),
    CONSTRAINT order_block_sales_order_id_block_type_key UNIQUE (sales_order_id, block_type),
    CONSTRAINT order_block_released_at_check CHECK ((state = 'released') = (released_at IS NOT NULL)),
    CONSTRAINT order_block_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES hartland.sales_order (sales_order_id)
);

CREATE TABLE hartland.order_remark (
    remark_id integer NOT NULL,
    sales_order_id bigint NOT NULL,
    remark text NOT NULL,
    written_on date NOT NULL,
    CONSTRAINT order_remark_pkey PRIMARY KEY (remark_id),
    CONSTRAINT order_remark_sales_order_id_fkey FOREIGN KEY (sales_order_id) REFERENCES hartland.sales_order (sales_order_id)
);
CREATE INDEX order_remark_sales_order_id_idx ON hartland.order_remark (sales_order_id);

-- One row for each key a call came with. `block_id` is what the call asked for: code 2 is about a block that is not there,
-- so there is no foreign key.
CREATE TABLE hartland.order_block_call (
    action_id text NOT NULL,
    block_id integer NOT NULL,
    result_code integer NOT NULL,
    called_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT order_block_call_pkey PRIMARY KEY (action_id)
);
COMMIT;
