"""Offline release contract. No SQL, notebook, browser or routing requests are executed."""
import ast
from html.parser import HTMLParser
import json
from pathlib import Path
import unittest


RUN_SET = Path(__file__).resolve().parents[1] / "run-set"
PACK = RUN_SET / "hartland"
SCENES = ("chrudim", "season", "tv", "visits", "stores", "loans", "targets", "stock", "refunds")
STUDIO_ORDER = ("chrudim", "stock", "targets", "season", "tv", "visits", "stores", "loans", "refunds")


class LocalLinks(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = set()

    def handle_starttag(self, tag, attrs):
        for name, value in attrs:
            if name in ("href", "src"):
                self.links.add(value)


def query_lines(script):
    # The annotated copies insert whole-line comments around the original SQL.
    return [line.rstrip() for line in script.splitlines() if line.strip() and not line.lstrip().startswith("--")]


class HartlandRunSet(unittest.TestCase):
    def test_only_the_offline_pack_ships(self):
        # Bringing a routing or BI corpus back requires restoring its production
        # schema gate in the same change. A missing pack must fail as well.
        files = [p.relative_to(RUN_SET) for p in RUN_SET.rglob("*") if p.is_file()]
        self.assertEqual({p.parts[0] for p in files}, {"hartland"})
        self.assertFalse(any(p.is_symlink() for p in RUN_SET.rglob("*")))
        for name in ("Hartland.html", "Presenter.md", "README.md", "README-SQL.md",
                     "prompts/cs/business-guidance.md", "LICENSE", "NOTICE.md"):
            with self.subTest(name=name):
                self.assertTrue((PACK / name).read_text(encoding="utf-8").strip())

    def test_nine_scene_queries_are_packaged_in_presenter_order(self):
        sql = PACK / "sql"
        queries = [name + ".sql" for name in SCENES]
        self.assertEqual({p.name for p in sql.iterdir()}, {"run.sql", *queries})
        lines = [line.strip() for line in (sql / "run.sql").read_text(encoding="utf-8").splitlines()
                 if line.strip() and not line.lstrip().startswith("--")]
        self.assertEqual(lines[:2], [r"\set ON_ERROR_STOP on", "BEGIN TRANSACTION READ ONLY;"])
        self.assertIn("SET LOCAL search_path = pg_catalog, hartland, pg_temp;", lines)
        self.assertEqual([line for line in lines if line.startswith("\\") and not line.startswith("\\echo ")],
                         [r"\set ON_ERROR_STOP on"] + [r"\ir " + name for name in queries])
        self.assertEqual(lines[-1], "ROLLBACK;")
        for name in queries:
            with self.subTest(name=name):
                self.assertTrue((sql / name).read_text(encoding="utf-8").strip().endswith(";"))

    def test_story_index_and_standalone_kits(self):
        root = PACK / "stories"
        index = LocalLinks()
        index.feed((root / "index.html").read_text(encoding="utf-8"))
        for number, name in enumerate(SCENES, 1):
            folder = f"{number:02}-{name}"
            with self.subTest(scene=name):
                for filename in ("story.html", "presenter.html", f"{name}.sql", f"{name}.ipynb"):
                    self.assertIn(f"{folder}/{filename}", index.links)
                    self.assertTrue((root / folder / filename).is_file())
                nb = json.loads((root / folder / f"{name}.ipynb").read_text(encoding="utf-8"))
                self.assertEqual(nb["nbformat"], 4)
                code = [cell for cell in nb["cells"] if cell["cell_type"] == "code"]
                self.assertTrue(code)
                for cell in code:
                    self.assertEqual(cell["outputs"], [])
                    self.assertIsNone(cell["execution_count"])
                    ast.parse("".join(cell["source"]))
        for page in root.rglob("*.html"):
            links = LocalLinks()
            links.feed(page.read_text(encoding="utf-8"))
            for link in links.links:
                with self.subTest(page=page.name, link=link):
                    target = (page.parent / link.split("#", 1)[0]).resolve() if not link.startswith("#") else page.resolve()
                    self.assertTrue(target.is_relative_to(PACK.resolve()) and target.is_file())

    def test_notebook_sql_preserves_the_reference_query(self):
        for number, scene in enumerate(SCENES, 1):
            with self.subTest(scene=scene):
                script = PACK / "stories" / f"{number:02}-{scene}" / f"{scene}.sql"
                lines = query_lines(script.read_text(encoding="utf-8"))
                source = query_lines((PACK / "sql" / script.name).read_text(encoding="utf-8"))
                self.assertEqual(lines[:3], [
                    "BEGIN TRANSACTION READ ONLY;",
                    "SET TRANSACTION READ ONLY;",
                    "SET LOCAL search_path = pg_catalog, hartland, pg_temp;",
                ])
                for line, setting in zip(lines[3:6], ("statement_timeout", "lock_timeout", "idle_in_transaction_session_timeout")):
                    self.assertRegex(line, rf"^SET LOCAL {setting} = '[1-9][0-9]*(s|min)';$")
                self.assertEqual(lines[6:], source + ["ROLLBACK;"])

    def test_czech_library_contains_only_the_nine_display_tables(self):
        payload = json.loads((PACK / "pilot-stories.cs.json").read_text(encoding="utf-8"))
        self.assertEqual(set(payload), {"version", "stories"})
        self.assertIs(type(payload["version"]), int)
        self.assertEqual(payload["version"], 1)
        self.assertEqual(tuple(s["id"] for s in payload["stories"]), STUDIO_ORDER)
        for story in payload["stories"]:
            with self.subTest(scene=story["id"]):
                self.assertEqual(set(story), {"id", "title", "question", "columns", "rows", "takeaway", "caution"})
                columns, rows = story["columns"], story["rows"]
                self.assertIsInstance(columns, list)
                self.assertIsInstance(rows, list)
                self.assertTrue(2 <= len(columns) <= 6)
                self.assertTrue(1 <= len(rows) <= 12)
                labels = [story[k] for k in ("title", "question", "takeaway", "caution")]
                for row in rows:
                    self.assertIsInstance(row, list)
                    self.assertEqual(len(row), len(columns))
                    labels.extend(row)
                for text in columns + labels:
                    self.assertIsInstance(text, str)
                    self.assertTrue(1 <= len(text) <= 400 and text == text.strip())
