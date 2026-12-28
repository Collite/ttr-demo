"""Specs for scripts/routing-run.py's pure half (assertions, schema check, verdicts) — no cluster.

    just routing-test      # = uv run --with pyyaml --with httpx python3 -B -m unittest scripts/test_routing_run.py
"""

from __future__ import annotations

import contextlib
import datetime as dt
import importlib.util
import io
import pathlib
import shutil
import sys
import tempfile
import textwrap
import unittest
from unittest.mock import patch

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("routing_run", HERE / "routing-run.py")
rr = importlib.util.module_from_spec(spec)
sys.modules["routing_run"] = rr  # dataclasses resolve annotations through sys.modules
spec.loader.exec_module(rr)


class CzechRoutingSafetySpec(unittest.TestCase):
    def test_retired_world_fails_before_network_or_process(self):
        args = type("Args", (), {"world": "us"})()
        with patch.object(rr, "Cluster", side_effect=AssertionError("network")), contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(rr.run(args), 2)

    def test_missing_corpus_does_not_open_a_cluster(self):
        args = type("Args", (), {"cases": str(rr.DEFAULT_CORPUS), "core": ["cz"]})()
        with patch.object(rr, "Cluster", side_effect=AssertionError("network")), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rr.check(args), 1)

    def test_reference_database_is_czech_and_inherited_other_database_is_refused(self):
        cluster = rr.Cluster.__new__(rr.Cluster)
        cluster.args = type("Args", (), {"pg": "env"})()
        result = type("Result", (), {"returncode": 0, "stdout": "n\n1\n", "stderr": ""})()
        with patch.dict("os.environ", {"PGDATABASE": "hartland_us"}), patch.object(rr.subprocess, "run") as call:
            with self.assertRaises(ValueError):
                cluster.core("SELECT 1", "cz")
            call.assert_not_called()
        with patch.dict("os.environ", {"PGDATABASE": "hartland"}), patch.object(rr.subprocess, "run", return_value=result) as call:
            cluster.core("SELECT 1", "cz")
            self.assertEqual(call.call_args.kwargs["env"]["PGDATABASE"], "hartland")
            self.assertIn("-X", call.call_args.args[0])
        with patch.object(rr.subprocess, "run") as call:
            with self.assertRaises(ValueError):
                cluster.core("SELECT 1", "us")
            call.assert_not_called()


class AssertionSpec(unittest.TestCase):
    CORE_MONTHS = [{"month": "1", "revenue": "832516610.01"}, {"month": "2", "revenue": "747355959.37"}]

    def test_row_set_matches_keys_and_values_across_column_names(self):
        door = [{"month": 1, "ext_sales_price": 832516610.01}, {"month": 2, "ext_sales_price": 747355959.37}]
        llm = [{"d_year": 2025, "d_moy": 2, "revenue": "747355959.37"}, {"d_year": 2025, "d_moy": 1, "revenue": 832516610.0}]
        a = {"row_set": {"keys": ["month"], "value": "revenue", "tolerance": 0.001}}
        self.assertEqual(rr.evaluate(a, door, "", self.CORE_MONTHS, "cs"), [])
        self.assertEqual(rr.evaluate(a, llm, "", self.CORE_MONTHS, "cs"), [])

    def test_row_set_catches_a_wrong_value_and_a_missing_key(self):
        a = {"row_set": {"keys": ["month"], "value": "revenue", "tolerance": 0.001}}
        wrong = [{"month": 1, "v": 832516610.01}, {"month": 2, "v": 1.0}]
        self.assertTrue(rr.evaluate(a, wrong, "", self.CORE_MONTHS, "cs"))
        missing = [{"month": 1, "v": 832516610.01}]
        self.assertTrue(rr.evaluate(a, missing, "", self.CORE_MONTHS, "cs"))

    def test_row_set_pops_unless_told_the_answer_is_pivoted(self):
        core = [{"year": "2024", "revenue": "100"}, {"year": "2025", "revenue": "90"}]
        pivoted = [{"channel": "marketplace", "y2024": 100, "y2025": 90}]
        popping = {"row_set": {"keys": [], "value": "revenue"}}
        self.assertTrue(rr.evaluate(popping, pivoted, "", core, "cs"))
        self.assertEqual(rr.evaluate({"row_set": {"keys": [], "value": "revenue", "pop": False}}, pivoted, "", core, "cs"), [])

    def test_padded_char_keys_and_date_shaped_months_match(self):
        self.assertTrue(rr.cell_matches_key("Books     ", "Books                    "))
        self.assertTrue(rr.cell_matches_key("2025-03-01T00:00:00Z", "3"))
        self.assertTrue(rr.cell_matches_key(3.0, "3"))
        self.assertFalse(rr.cell_matches_key("2025-04", "3"))

    def test_scalar_accepts_a_fraction_or_a_percentage_and_prose(self):
        core = [{"yoy": "-0.1254"}]
        a = {"scalar": {"value": "yoy", "tolerance": 0.01, "scale": [1, 100]}}
        self.assertEqual(rr.evaluate(a, [{"pct": -12.5}], "", core, "cs"), [])
        self.assertEqual(rr.evaluate(a, [{"pct": -0.1254}], "", core, "cs"), [])
        self.assertTrue(rr.evaluate(a, [{"pct": -8.4}], "", core, "cs"))
        aov = {"scalar": {"value": "aov", "tolerance": 0.002}}
        self.assertEqual(rr.evaluate(aov, [], "Průměrná hodnota objednávky byla 492 883,66 Kč.", [{"aov": "492883.66"}], "cs"), [])
        self.assertEqual(rr.evaluate(aov, [], "The average order value was $21,429.72.", [{"aov": "21429.72"}], "en"), [])

    def test_empty_counts_one_all_null_aggregate_row_as_no_rows(self):
        a = {"empty": True}
        self.assertEqual(rr.evaluate(a, [{"ext_sales_price": None}], "", None, "cs"), [])
        self.assertTrue(rr.evaluate(a, [{"ext_sales_price": 0.0}], "", None, "cs"))

    def test_text_contains_is_per_locale(self):
        a = {"text_contains": {"cs": "nemohu odpovědět", "en": "can't answer"}}
        self.assertEqual(rr.evaluate(a, [], "Na tuto otázku nemohu odpovědět.", None, "cs"), [])
        self.assertTrue(rr.evaluate(a, [], "Na tuto otázku nemohu odpovědět.", None, "en"))

    def test_first_row_and_row_count(self):
        core = [{"dc": "Brno DC", "share": "0.24"}]
        a = {"first_row": {"keys": ["dc"]}, "row_count": {"min": 1, "max": 5}}
        self.assertEqual(rr.evaluate(a, [{"warehouse": "Brno DC", "pct": 24.4}, {"warehouse": "Praha DC"}], "", core, "cs"), [])
        self.assertTrue(rr.evaluate(a, [{"warehouse": "Praha DC"}, {"warehouse": "Brno DC"}], "", core, "cs"))
        self.assertTrue(rr.evaluate({"row_count": 12}, [{"a": 1}], "", None, "cs"))

    def test_a_failed_core_fails_the_assertions_that_need_it(self):
        self.assertTrue(rr.evaluate({"scalar": {"value": "x"}}, [{"a": 1}], "", None, "cs"))


class VerdictSpec(unittest.TestCase):
    def test_xfail_never_reddens_and_an_xpass_is_flagged(self):
        self.assertEqual(rr.verdict(False, True, [], None, "ttr-server#152"), "XFAIL")
        self.assertEqual(rr.verdict(True, True, [], None, "ttr-server#152"), "XPASS")
        self.assertEqual(rr.verdict(True, True, ["row_count 1 not in [12, 12]"], None, None), "FAIL")
        self.assertEqual(rr.verdict(True, True, [], None, None), "PASS")
        self.assertEqual(rr.verdict(False, True, [], "HTTP 502", None), "ERROR")

    def test_route_classes(self):
        self.assertEqual(rr.classify("ROUTE_FAST_PATH"), "FAST")
        self.assertEqual(rr.classify("ROUTE_LLM_COMPOSE"), "LLM")
        self.assertEqual(rr.classify("ROUTE_ASK"), "ASK")
        self.assertEqual(rr.classify("ROUTE_REFUSAL"), "REFUSE")
        self.assertEqual(rr.classify(None), "NONE")

    def test_substitute_reference_date_and_world_params(self):
        sql = "WHERE d >= DATE '{reference_date}' AND name LIKE '%{term}%'"
        out = rr.substitute(sql, dt.date(2026, 10, 12), {"term": "O'Brien"})
        self.assertEqual(out, "WHERE d >= DATE '2026-10-12' AND name LIKE '%O''Brien%'")


class PickSpec(unittest.TestCase):
    # The store homonym's ask, as the envelope carries it: the label is `display`, the id travels back.
    EN = [
        {"id": "o-2", "display": "Store Sales", "entityTypeRef": "entity", "resolvedId": "er.entity.store_sales"},
        {"id": "o-1", "display": "Store", "entityTypeRef": "entity", "resolvedId": "er.entity.store"},
        {"id": "escape", "display": "None of these"},
    ]
    CS = [
        {"id": "o-2", "display": "Prodeje v prodejnách", "resolvedId": "er.entity.store_sales.ext_sales_price"},
        {"id": "o-1", "display": "Prodejna", "resolvedId": "er.entity.store"},
        {"id": "escape", "display": "nic z toho"},
    ]

    def test_an_exact_label_wins_over_an_earlier_option_that_contains_the_pick(self):
        # `store` is in both "Store Sales" and "Store": containment alone would take whichever comes first.
        self.assertEqual(rr.pick_option(self.EN, "store")["id"], "o-1")
        self.assertEqual(rr.pick_option(list(reversed(self.EN)), "store")["id"], "o-1")
        self.assertEqual(rr.pick_option(self.CS, "prodejna")["id"], "o-1")
        self.assertEqual(rr.pick_option(self.EN, "  STORE ")["id"], "o-1")

    def test_containment_is_the_fallback(self):
        self.assertEqual(rr.pick_option(self.EN, "sales")["id"], "o-2")
        self.assertEqual(rr.pick_option(self.CS, "v prodejnách")["id"], "o-2")
        self.assertEqual(rr.pick_option(self.EN, "store_sales")["id"], "o-2")  # the JSON, not only the label

    def test_no_option_matches(self):
        self.assertIsNone(rr.pick_option(self.EN, "place"))
        self.assertIsNone(rr.pick_option(self.CS, "místo"))
        self.assertIsNone(rr.pick_option([], "store"))

    def test_the_label_is_the_envelopes_display(self):
        self.assertEqual(rr.option_label({"id": "x", "display": "Store"}), "Store")
        self.assertEqual(rr.option_label({"id": "x", "label": "Store"}), "Store")
        self.assertEqual(rr.option_label({"id": "x"}), "")


class CorpusCheckSpec(unittest.TestCase):
    def setUp(self):
        self.root = pathlib.Path(tempfile.mkdtemp(prefix="routing-spec-"))
        (self.root / "cases").mkdir()
        (self.root / "validation").mkdir()
        (self.root / "personas.yaml").write_text("analyst: {cz: marketa, us: maya}\n")
        (self.root / "validation" / "v.yaml").write_text("core: SELECT 1 AS x\nassert:\n  scalar: {value: x}\n")

    def tearDown(self):
        shutil.rmtree(self.root)

    def write(self, name, body):
        (self.root / "cases" / f"{name}.case.yaml").write_text(textwrap.dedent(body))

    def test_no_retired_corpus_is_present_or_claimed_as_coverage(self):
        cases, _, problems = rr.load_corpus(rr.DEFAULT_CORPUS)
        self.assertEqual(cases, [])
        self.assertTrue(any("no approved Czech corpus" in problem for problem in problems))

    def test_empty_corpus_is_not_a_passing_corpus(self):
        cases, _, problems = rr.load_corpus(self.root)
        self.assertEqual(cases, [])
        self.assertTrue(any("no approved cases" in problem for problem in problems))

    def test_synthetic_czech_complaint_case_has_the_declared_source_shape(self):
        # Schema fixture only: FAST is illustrative and does not assert live routing.
        (self.root / "validation" / "complaints.yaml").write_text(
            "core: SELECT count(*) AS n FROM hartland.complaint WHERE kind = 'quality' "
            "AND received_on >= DATE '2025-11-26' AND received_on < DATE '2025-11-27'\n"
            "assert:\n  scalar: {value: n}\n")
        self.write("quality", """
            id: quality
            title: Synthetic complaint schema case
            shape: total
            question: {cs: "Kolik stížností na kvalitu?", en: "How many quality complaints?"}
            expected_route: FAST
            validation: complaints.yaml
        """)
        cases, _, problems = rr.load_corpus(self.root)
        self.assertEqual(problems, [])
        self.assertEqual(cases[0].validation("cs"), "complaints.yaml")

    def test_a_good_case_passes(self):
        self.write("ok", """
            id: ok
            title: t
            shape: total
            question: {cs: "Tržby", en: "Revenue"}
            expected_route: FAST
            validation: v.yaml
        """)
        self.assertEqual(rr.load_corpus(self.root)[2], [])

    def test_problems_are_named(self):
        self.write("a", """
            id: b
            title: t
            shape: total
            question: {cs: "Tržby"}
            expected_route: FASTER
            expected_reason: RATIO
            validation: missing.yaml
            persona: cfo
            wat: 1
        """)
        problems = "\n".join(rr.load_corpus(self.root)[2])
        for needle in ("filename stem", "cs AND en", "expected_route", "LLM cases only", "missing.yaml", "persona", "unknown keys"):
            self.assertIn(needle, problems)

    def test_expected_reason_may_differ_per_language(self):
        self.write("r", """
            id: r
            title: t
            shape: compare
            question: {cs: "Porovnej", en: "Compare"}
            expected_route: LLM
            expected_reason: {cs: UNHONOURED_OP, en: NO_OBJECT_BINDING}
        """)
        self.assertEqual(rr.load_corpus(self.root)[2], [])
        self.write("r", """
            id: r
            title: t
            shape: compare
            question: {cs: "Porovnej", en: "Compare"}
            expected_route: LLM
            expected_reason: {de: RATIO}
        """)
        self.assertIn("expected_reason keys", "\n".join(rr.load_corpus(self.root)[2]))

    def test_validation_may_differ_per_language(self):
        # „A loni?“ is deictic (last year from today) while "And the year before?" is anaphoric (the year
        # before the conversation's): one follow-up, two right answers.
        (self.root / "validation" / "v2.yaml").write_text("core: SELECT 2 AS x\nassert:\n  scalar: {value: x}\n")
        self.write("p", """
            id: p
            title: t
            shape: elliptic
            question: {cs: "A loni?", en: "And the year before?"}
            expected_route: LLM
            validation: {cs: v.yaml, en: v2.yaml}
        """)
        cases, _, problems = rr.load_corpus(self.root)
        self.assertEqual(problems, [])
        self.assertEqual((cases[0].validation("cs"), cases[0].validation("en")), ("v.yaml", "v2.yaml"))
        self.assertEqual(cases[0].validations(), ["v.yaml", "v2.yaml"])
        args = type("Args", (), {"cases": str(self.root), "core": []})()
        with contextlib.redirect_stdout(io.StringIO()) as out:
            self.assertEqual(rr.check(args), 0)
        self.assertIn("2 validations", out.getvalue())

        self.write("p", """
            id: p
            title: t
            shape: elliptic
            question: {cs: "A loni?", en: "And the year before?"}
            expected_route: LLM
            validation: {cs: v.yaml, en: missing.yaml}
        """)
        self.assertIn("validation/missing.yaml does not exist", "\n".join(rr.load_corpus(self.root)[2]))
        self.write("p", """
            id: p
            title: t
            shape: elliptic
            question: {cs: "A loni?", en: "And the year before?"}
            expected_route: LLM
            validation: {de: v.yaml}
        """)
        self.assertIn("validation keys", "\n".join(rr.load_corpus(self.root)[2]))

    def test_a_plain_validation_is_both_languages(self):
        self.write("ok", """
            id: ok
            title: t
            shape: total
            question: {cs: "Tržby", en: "Revenue"}
            expected_route: FAST
            validation: v.yaml
        """)
        c = rr.load_corpus(self.root)[0][0]
        self.assertEqual((c.validation("cs"), c.validation("en"), c.validations()), ("v.yaml", "v.yaml", ["v.yaml"]))

    def test_a_resume_needs_a_session_that_asked_first(self):
        self.write("r1", """
            id: r1
            title: t
            shape: homonym
            resume: {pick: place}
            session: s
            expected_route: FAST
        """)
        self.assertIn("is a resume", "\n".join(rr.load_corpus(self.root)[2]))

    def test_a_resume_answers_a_case_that_expects_an_ask(self):
        # ttr-demo#62: when 2.4's „Tržby podle prodejen“ stopped asking (a GROUPING reads the store
        # dimension), the pick after it had nothing to answer. A recalibration that moves the ask must
        # move the pick with it, and the corpus check says so instead of a live run.
        self.write("s1", """
            id: s1
            title: t
            shape: homonym
            question: {cs: "Tržby podle prodejen", en: "Revenue by store"}
            session: s
            expected_route: LLM
        """)
        self.write("s2", """
            id: s2
            title: t
            shape: homonym
            resume: {pick: place}
            session: s
            expected_route: LLM
        """)
        self.assertIn("s2 answers s1, which expects LLM, not ASK", "\n".join(rr.load_corpus(self.root)[2]))
        self.write("s1", """
            id: s1
            title: t
            shape: homonym
            question: {cs: "Tržby prodejen", en: "Revenue of stores"}
            session: s
            expected_route: ASK
        """)
        self.assertEqual(rr.load_corpus(self.root)[2], [])


if __name__ == "__main__":
    unittest.main()
