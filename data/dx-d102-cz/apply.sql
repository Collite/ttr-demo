-- Install the isolated HL-2040 sink and Query read model as their owner.
BEGIN;

DO $$
BEGIN
    IF current_database() <> 'hartland_cz' THEN
        RAISE EXCEPTION 'DX-D102 requires the hartland_cz database';
    END IF;
    IF current_user IN ('dx_d102_writer', 'dx_d102_reader') THEN
        RAISE EXCEPTION 'DX-D102 must be installed by the fixture owner';
    END IF;
END
$$;

CREATE SCHEMA px_write;
CREATE SCHEMA px_read;
REVOKE ALL ON SCHEMA px_write, px_read FROM PUBLIC;

-- Only the dimension keys from the frozen Czech pack, isolated from Hartland's public dimensions.
CREATE TABLE px_write.item (
    sk integer PRIMARY KEY,
    item_id text NOT NULL UNIQUE
);
INSERT INTO px_write.item (sk, item_id) VALUES (2, 'HL-2040');

CREATE TABLE px_write.customer (
    sk integer PRIMARY KEY,
    name text NOT NULL UNIQUE
);
INSERT INTO px_write.customer (sk, name) VALUES (103, 'C-31102'), (104, 'C-31560');

CREATE TABLE px_write.review (
    row_id text PRIMARY KEY CHECK (row_id ~ '^[0-9a-f]{64}$'),
    review_id integer GENERATED ALWAYS AS IDENTITY UNIQUE,
    subject_id text NOT NULL CHECK (subject_id = 'HL-2040'),
    item integer NOT NULL REFERENCES px_write.item (sk),
    customer integer REFERENCES px_write.customer (sk),
    rating integer NOT NULL CHECK (rating BETWEEN 1 AND 5),
    title varchar(120),
    body text NOT NULL,
    sentiment text NOT NULL CHECK (sentiment IN ('positive', 'neutral', 'negative')),
    verification text NOT NULL CHECK (verification IN ('verified_purchase', 'unverified', 'employee')),
    temporal_context text NOT NULL CHECK (temporal_context IN ('current', 'past', 'intended')),
    price_paid numeric(10, 2),
    helpful_votes integer,
    recommended boolean,
    reviewed_on date NOT NULL,
    recorded_at timestamptz NOT NULL,
    annotation_refs bigint[] NOT NULL CHECK (cardinality(annotation_refs) > 0),
    consolidation_run text NOT NULL CHECK (consolidation_run <> '')
);
CREATE INDEX review_subject_idx ON px_write.review (subject_id);

-- Hermes discovers actual keyed tables. The Query PostgreSQL adapter emits JSONB values as JSON text.
CREATE TABLE px_read.review (LIKE px_write.review);
ALTER TABLE px_read.review
    DROP COLUMN review_id,
    ALTER COLUMN annotation_refs TYPE jsonb USING to_jsonb(annotation_refs),
    ADD PRIMARY KEY (row_id);

CREATE FUNCTION px_write.project_review() RETURNS trigger
    LANGUAGE plpgsql
    SECURITY DEFINER
    SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    IF TG_OP <> 'INSERT' THEN
        DELETE FROM px_read.review WHERE row_id = OLD.row_id;
    END IF;
    IF TG_OP <> 'DELETE' THEN
        INSERT INTO px_read.review (
            row_id, subject_id, item, customer, rating, title, body, sentiment,
            verification, temporal_context, price_paid, helpful_votes, recommended,
            reviewed_on, recorded_at, annotation_refs, consolidation_run
        ) VALUES (
            NEW.row_id, NEW.subject_id, NEW.item, NEW.customer, NEW.rating, NEW.title, NEW.body,
            NEW.sentiment, NEW.verification, NEW.temporal_context, NEW.price_paid, NEW.helpful_votes,
            NEW.recommended, NEW.reviewed_on, NEW.recorded_at,
            pg_catalog.to_jsonb(NEW.annotation_refs), NEW.consolidation_run
        );
    END IF;
    RETURN NULL;
END
$$;
REVOKE ALL ON FUNCTION px_write.project_review() FROM PUBLIC;
CREATE TRIGGER review_projection
    AFTER INSERT OR UPDATE OR DELETE ON px_write.review
    FOR EACH ROW EXECUTE FUNCTION px_write.project_review();

REVOKE ALL ON ALL TABLES IN SCHEMA px_write, px_read FROM PUBLIC;
REVOKE ALL ON SEQUENCE px_write.review_review_id_seq FROM PUBLIC;
GRANT USAGE ON SCHEMA px_write TO dx_d102_writer;
GRANT SELECT ON px_write.item, px_write.customer TO dx_d102_writer;
GRANT SELECT, INSERT, DELETE ON px_write.review TO dx_d102_writer;
GRANT USAGE ON SEQUENCE px_write.review_review_id_seq TO dx_d102_writer;

GRANT USAGE ON SCHEMA px_read TO dx_d102_reader;
GRANT SELECT ON px_read.review TO dx_d102_reader;

COMMIT;
