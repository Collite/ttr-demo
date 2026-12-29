"""Each case is one blocked order in an invented world. The compiled SQL of its recipe runs on PostgreSQL, the compiled
decision on DuckDB, and the route is compared. Run by recipe-cases.sh.

The tables have the names and types of the model, and no column of them is NOT NULL: what a table forbids today is still a
case here, because a missing value must never release an order."""
import json, re, subprocess, sys, tempfile
from pathlib import Path

import duckdb, yaml

ROOT, BUNDLES = Path(sys.argv[1]), Path(sys.argv[2])
DAY, BEFORE = "2025-12-31", "2025-12-01"   # the last day of stock_day, and a day before it
TOLERANCE = "100.00"
TYPES = {"release_stock_block": "stock", "release_payment_block": "payment", "release_comment_block": "comment"}
KEYS = {"name", "route", "cases_short", "state", "held", "stock", "lines", "invoices", "remarks"}


def cases() -> list[dict]:
    """Every recipe has its file, and every file its recipe."""
    found, files = [], sorted((ROOT / "automation/recipes/tests").glob("*.yaml"))
    if {f.stem for f in files} != {p.stem for p in (ROOT / "automation/recipes").glob("*.ttrp")}:
        sys.exit("recipe-cases: automation/recipes/tests/ does not have one file for each recipe")
    for file in files:
        text = yaml.safe_load(file.read_text())
        if text["recipe"] != file.stem or not text["cases"]:
            sys.exit(f"recipe-cases: {file.name} is not of its recipe, or has no case")
        for case in text["cases"]:
            if unknown := case.keys() - KEYS:
                sys.exit(f"recipe-cases: {file.name}: {case['name']}: what is {sorted(unknown)}?")
            found.append(case | {"recipe": file.stem})
    return found


def psql(sql: str) -> str:
    ran = subprocess.run(["psql", "-X", "-v", "ON_ERROR_STOP=1", "-tAq", "-f", "-"], input=sql, capture_output=True, text=True)
    if ran.returncode:
        sys.exit(f"psql: {ran.stderr}")
    return ran.stdout


def tables() -> str:
    """The entities of the model that the recipes read, as tables with all their attributes."""
    text = "\n".join(p.read_text() for p in sorted((ROOT / "model/er").glob("*.ttrm")))
    kinds = {"decimal": "numeric", "int": "integer", "bool": "boolean", "datetime": "timestamptz"}
    made = ["CREATE SCHEMA er; SET search_path = er;"]
    for entity in ("order_block", "order_remark", "sales_order", "sales_order_line", "stock_day", "invoice", "payment_allocation"):
        body = re.search(rf"^def entity {entity} \{{(.*?)^\}}", text, re.S | re.M).group(1)
        found = re.findall(r"def attribute (\w+)\s*\{\s*type:\s*(?:\{\s*type:\s*)?(\w+)", body)
        made.append(f"CREATE TABLE {entity} (" + ", ".join(f'"{name}" {kinds.get(kind, kind)}' for name, kind in found) + ");")
    return "\n".join(made)


def literal(value) -> str:
    return "NULL" if value is None else "'" + str(value).replace("'", "''") + "'"


def insert(table: str, **row) -> str:
    return f"INSERT INTO {table} ({', '.join(row)}) VALUES ({', '.join(literal(v) for v in row.values())});"


def world(cases: list[dict]) -> str:
    """Every case has an order, a customer and items of its own, so that none can change another one's answer."""
    rows = [insert("stock_day", sku_id=1, dc_id=1, day=DAY, on_hand_cases=0, reserved_cases=0)]
    for n, case in enumerate(cases, 1):
        base = n * 1000
        rows += [
            insert("sales_order", id=base, code=f"T-{n}", customer_id=base, status="held", hold_reason=case.get("held", "overdue"), dc_id=1, ordered_on=BEFORE),
            insert("order_block", id=n, sales_order_id=base, block_type=TYPES[case["recipe"]], state=case.get("state", "active"), raised_on=BEFORE),
        ]
        item = lambda name: None if name is None else base + ord(name)
        for name, (on_hand, reserved) in case.get("stock", {}).items():
            rows.append(insert("stock_day", sku_id=item(name), dc_id=1, day=DAY, on_hand_cases=on_hand, reserved_cases=reserved))
        for i, (name, ordered) in enumerate(case.get("lines", []), 1):
            rows.append(insert("sales_order_line", id=base + i, sales_order_id=base, line_no=i, sku_id=item(name), qty_cases=ordered))
        for i, invoice in enumerate(case.get("invoices", []), 1):
            rows.append(insert("invoice", id=base + i, code=f"I-{base + i}", invoice_type=invoice["type"], customer_id=base, due_on=invoice["due"], gross_amount_czk=invoice["amount"]))
            rows += [insert("payment_allocation", payment_id=base + 10 * i + j, invoice_id=base + i, amount_czk=part) for j, part in enumerate(invoice["paid"])]
        for i, _ in enumerate(case.get("remarks", []), 1):
            rows.append(insert("order_remark", id=base + i, sales_order_id=base, remark=f"remark {i}", written_on=BEFORE))
    return "\n".join(rows)


def verdicts(recipe: str, cases: list[dict]) -> dict[int, dict]:
    bundle = next(p for p in (BUNDLES / f"{recipe}.bundle", BUNDLES / recipe / f"{recipe}.bundle") if p.is_dir())
    made = json.loads((bundle / "manifest.json").read_text())["recipe"]
    kinds = {"int": "INTEGER", "bigint": "BIGINT", "text": "VARCHAR", "date": "DATE", "decimal": "DECIMAL(38,6)"}
    db = duckdb.connect()
    with tempfile.TemporaryDirectory() as work:
        for part in made["parts"]:
            rows = Path(work) / f"{part['name']}.csv"
            rows.write_text(psql(f"SET search_path = er; COPY ({(bundle / part['file']).read_text()}) TO STDOUT WITH (FORMAT CSV, HEADER)"))
            columns = "{" + ", ".join(f"'{c['name']}': '{kinds[c['type']]}'" for c in part["columns"]) + "}"
            db.execute(f"CREATE TABLE \"{part['name']}\" AS SELECT * FROM read_csv('{rows}', header = true, columns = {columns})")
        if recipe == "release_comment_block":
            # The types stand for the model's answers: one for each remark that the recipe has read.
            read = next(p["name"] for p in made["parts"] if "remark_id" in [c["name"] for c in p["columns"]])
            db.execute("CREATE TABLE types (id INTEGER, remark_type VARCHAR)")
            for block, remark in db.execute(f'SELECT id, remark_id FROM "{read}"').fetchall():
                if (given := cases[block - 1]["remarks"][remark - block * 1000 - 1]) is not None:
                    db.execute("INSERT INTO types VALUES (?, ?)", [block, given])
        text = (bundle / "islands/verdict.verdict.duckdb.sql").read_text()
        found = db.execute(re.sub(r"(?<!:):invoice_tolerance\b", TOLERANCE, text))
        names = [column[0] for column in found.description]
        return {row[0]: dict(zip(names, row)) for row in found.fetchall()}


CASES = cases()
psql(tables() + "\n" + world(CASES))
got = {recipe: verdicts(recipe, CASES) for recipe in TYPES}
failed = 0
for n, case in enumerate(CASES, 1):
    verdict = got[case["recipe"]].get(n, {})
    route = verdict.get("route") or f"no route ({verdict.get('ttr_refused') or 'no such candidate'})"
    right = route == case["route"]
    want = case["route"]
    if right and "cases_short" in case:
        right = verdict.get("cases_short") is not None and float(verdict["cases_short"]) == case["cases_short"]
        want += f", {case['cases_short']} cases short"
    failed += not right
    mark = "✓" if right else "✗"
    print(f"  {mark} {case['recipe']}: {case['name']}: {route}, \"{verdict.get('because')}\"" + ("" if right else f"; want {want}"))
print(f"== recipe-cases: {len(CASES) - failed} passed, {failed} failed")
sys.exit(1 if failed else 0)
