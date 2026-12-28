"""Offline release contract. No SQL, browser or routing requests are executed."""
from pathlib import Path
import unittest


RUN_SET = Path(__file__).resolve().parents[1] / "run-set"
PACK = RUN_SET / "hartland"
SCENES = ("chrudim", "season", "tv", "visits", "stores", "loans", "targets", "stock", "refunds")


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
