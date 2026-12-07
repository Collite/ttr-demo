-- Disable the isolated writer and drain its work before removing the fixture.
BEGIN;

DO $$
BEGIN
    IF current_database() <> 'hartland_cz' THEN
        RAISE EXCEPTION 'DX-D102 requires the hartland_cz database';
    END IF;
END
$$;

DROP TRIGGER review_projection ON px_write.review;
DROP FUNCTION px_write.project_review();
DROP TABLE px_read.review;
DROP TABLE px_write.review;
DROP TABLE px_write.customer;
DROP TABLE px_write.item;
DROP SCHEMA px_read;
DROP SCHEMA px_write;

COMMIT;
