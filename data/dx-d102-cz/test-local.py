"""Rehearse the DX-D102 migration on the harness's private PostgreSQL socket."""

import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys


ROOT = Path(__file__).resolve().parent
DATABASE = "hartland_cz"
WRITER = "dx_d102_writer"
READER = "dx_d102_reader"
DENIED = "dx_d102_denied"
ORACLE_SHA = "016d7f5f2fe8603a1d2b4ed3b5def04c6f2454d7a14a45ff94779c808ac623b9"
ROW_IDS = {
    "R-2040-01": "6ca062412e623ad58474fe1c03f9037109b3a09117ff9297bf93899c64aa6d16",
    "R-2040-02": "144bdc982f9fabb07b28e914bb732faa689da2bd39cc2bad2021ebe17a0ef3ca",
}
WRITER_CONTEXT = f"SET ROLE {WRITER}; SET search_path = px_write, pg_catalog;"
READER_CONTEXT = f"SET ROLE {READER}; SET TIME ZONE 'UTC';"
REPLACE = """
DELETE FROM review WHERE subject_id = 'HL-2040';
INSERT INTO review (
    row_id, subject_id, item, customer, rating, title, body, sentiment, verification,
    temporal_context, price_paid, helpful_votes, recommended, reviewed_on, recorded_at,
    annotation_refs, consolidation_run
)
SELECT * FROM jsonb_to_recordset(:'rows'::jsonb) AS data (
    row_id text, subject_id text, item int, customer int, rating int, title text,
    body text, sentiment text, verification text, temporal_context text,
    price_paid numeric, helpful_votes int, recommended bool, reviewed_on date, recorded_at timestamptz,
    annotation_refs bigint[], consolidation_run text
);
"""


def command(database, *options):
    return ["psql", "-XAtq", "-v", "ON_ERROR_STOP=1", "-d", database, *options]


def sql(query, *options, database=DATABASE, expected_error=None):
    result = subprocess.run(command(database, *options), input=query, capture_output=True, text=True)
    if expected_error is not None:
        assert result.returncode and expected_error in result.stderr, result.stderr
        return ""
    result.check_returncode()
    return result.stdout.strip()


def migration(name, database=DATABASE, error=None):
    sql("", "-f", str(ROOT / name), database=database, expected_error=error)


def review_rows(path):
    raw = path.read_bytes()
    assert hashlib.sha256(raw).hexdigest() == ORACLE_SHA, "use the frozen PX v0.11.2 row oracle"
    oracle = json.loads(raw)
    rows = []
    for row in oracle["rows"]:
        if row["subject"] != "HL-2040":
            continue
        # Match record-etl's canonical digest of entity, subject and Decision.chosen.
        identity = [oracle["entity"], row["subject"], row["reviewId"]]
        encoded = (json.dumps(identity, ensure_ascii=False, sort_keys=True, indent=2) + "\n").encode()
        row_id = hashlib.sha256(encoded).hexdigest()
        assert row_id == ROW_IDS[row["reviewId"]]
        record = {key: value for key, value in row.items() if key not in {"subject", "reviewId", "annotation_refs"}}
        # The oracle has symbolic evidence IDs. These integers exercise wire transport in the local database.
        annotation_id = 9007199254740993 + len(rows) * 2
        record.update(row_id=row_id, subject_id=row["subject"], annotation_refs=[annotation_id, annotation_id + 1])
        rows.append(record)
    assert len(rows) == 2
    return rows


def read_rows():
    return json.loads(sql(READER_CONTEXT + " SELECT coalesce(jsonb_agg(r ORDER BY row_id), '[]') FROM px_read.review r;"))


def verify_rows(rows, run):
    actual = read_rows()
    for row in actual:
        row["recorded_at"] = row["recorded_at"].replace("+00:00", "Z")
    optional = dict(price_paid=None, helpful_votes=None, recommended=None)
    expected = [optional | row | {"consolidation_run": run} for row in rows]
    assert actual == sorted(expected, key=lambda row: row["row_id"]), "projected rows differ from the oracle"


def replace(rows, run, end, verify_before_end):
    payload = json.dumps([dict(row, consolidation_run=run) for row in rows])
    with subprocess.Popen(command(DATABASE, "-v", f"rows={payload}"), text=True,
                          stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE) as writer:
        writer.stdin.write(WRITER_CONTEXT + "\nBEGIN;\n" + REPLACE + "\\echo pending\n")
        writer.stdin.flush()
        try:
            assert writer.stdout.readline().strip() == "pending", "writer stopped before the commit barrier"
            verify_before_end()
            writer.stdin.write(end + ";\n")
            writer.stdin.close()
            assert writer.wait(timeout=10) == 0, writer.stderr.read()
        finally:
            if writer.poll() is None:
                writer.kill()


def verify_schema():
    for schema in ("px_write", "px_read"):
        assert sql(f"""
            SELECT pg_get_constraintdef(oid) FROM pg_constraint
            WHERE conrelid = '{schema}.review'::regclass AND contype = 'p';
        """) == "PRIMARY KEY (row_id)"
    assert sql("""
        SELECT string_agg(table_schema || ':' || udt_name, ' ' ORDER BY table_schema)
        FROM information_schema.columns
        WHERE table_schema IN ('px_write', 'px_read') AND table_name = 'review' AND column_name = 'annotation_refs';
    """) == "px_read:jsonb px_write:_int8"
    plan = json.loads(sql(WRITER_CONTEXT + """
        SET enable_seqscan = off;
        EXPLAIN (FORMAT JSON) SELECT row_id FROM review WHERE subject_id = 'HL-2040';
    """))
    assert plan[0]["Plan"]["Index Name"] == "review_subject_idx"
    assert sql(WRITER_CONTEXT + " SELECT sk FROM item WHERE item_id = 'HL-2040';") == "2"
    assert sql(WRITER_CONTEXT + " SELECT sk FROM customer WHERE name IN ('C-31102', 'C-31560') ORDER BY sk;") == "103\n104"
    model = (ROOT / "model/review.ttrm.fixture").read_text()
    columns = sql("""
        SELECT column_name FROM information_schema.columns
        WHERE table_schema = 'px_read' AND table_name = 'review' ORDER BY ordinal_position;
    """).splitlines()
    assert re.findall(r"def column (\w+)", model) == columns
    assert "model db schema px_read" in model and "primaryKey: [row_id]" in model


def verify_roles():
    for role, query in (
        (DENIED, "SELECT row_id FROM px_read.review"),
        (READER, "SELECT row_id FROM px_write.review"),
        (READER, "DELETE FROM px_read.review"),
        (READER, "INSERT INTO px_read.review DEFAULT VALUES"),
        (READER, "UPDATE px_read.review SET rating = 5"),
        (WRITER, "SELECT row_id FROM px_read.review"),
        (WRITER, "UPDATE px_write.review SET rating = 5"),
        (WRITER, "DELETE FROM px_write.customer"),
    ):
        sql(f"SET ROLE {role}; {query};", expected_error="permission denied")
    door_read = READER_CONTEXT + """
        PREPARE explain(text) AS
            SELECT jsonb_build_array("row_id", "annotation_refs", "consolidation_run")
            FROM "px_read"."review" WHERE "row_id" = $1;
        EXECUTE explain(:'row_id');
    """
    assert sql(door_read, "-v", "row_id=" + "0" * 64) == ""
    row = json.loads(sql(door_read, "-v", f"row_id={ROW_IDS['R-2040-01']}"))
    assert row == [ROW_IDS["R-2040-01"], [9007199254740993, 9007199254740994], "local-generation-2"]


def main(path):
    socket = Path(os.environ["PG_LOCAL_DIR"])
    assert socket.is_dir() and socket.resolve() == Path(os.environ["PGHOST"]).resolve(), "use the disposable PostgreSQL harness"
    assert sql("SELECT inet_server_addr() IS NULL;", database="postgres") == "t"
    rows = review_rows(path)
    sql(f"CREATE ROLE {WRITER}; CREATE ROLE {READER}; CREATE ROLE {DENIED};", database="postgres")
    sql(f"CREATE DATABASE {DATABASE};", database="postgres")
    migration("apply.sql", "postgres", "requires the hartland_cz database")
    migration("rollback.sql", "postgres", "requires the hartland_cz database")
    sql("CREATE TABLE public.item (i_item_sk integer PRIMARY KEY); INSERT INTO public.item VALUES (7);")
    migration("apply.sql")
    verify_schema()
    replace(rows, "local-generation-1", "COMMIT", lambda: assert_empty(read_rows()))
    verify_rows(rows, "local-generation-1")
    replace(rows, "rolled-back", "ROLLBACK", lambda: verify_rows(rows, "local-generation-1"))
    verify_rows(rows, "local-generation-1")
    replace(rows, "local-generation-2", "COMMIT", lambda: verify_rows(rows, "local-generation-1"))
    verify_rows(rows, "local-generation-2")
    foreign_subject = dict(rows[0], subject_id="HL-1001", consolidation_run="irrelevant")
    sql(
        WRITER_CONTEXT + "\nBEGIN;\n" + REPLACE + "COMMIT;",
        "-v", "rows=" + json.dumps([foreign_subject]), expected_error="check constraint",
    )
    verify_rows(rows, "local-generation-2")
    verify_roles()
    sql(WRITER_CONTEXT + f" DELETE FROM review WHERE row_id = '{ROW_IDS['R-2040-02']}';")
    verify_rows(rows[:1], "local-generation-2")
    migration("rollback.sql")
    assert sql("SELECT count(*) FROM pg_namespace WHERE nspname IN ('px_write', 'px_read');") == "0"
    assert sql("SELECT i_item_sk FROM public.item;") == "7"
    migration("apply.sql")
    assert_empty(read_rows())
    migration("rollback.sql")
    print("DX-D102: frozen rows, keys, SQL projection, role boundaries and migration/rollback passed")


def assert_empty(rows):
    assert rows == [], "a reader saw uncommitted review rows"


if __name__ == "__main__":
    main(Path(sys.argv[1]))
