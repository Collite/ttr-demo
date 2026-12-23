"""Specs for scripts/automation-events.py, the check of the demo day's event timeline — no cluster, no network.

    just automation-events-test   # = python3 -B -m unittest scripts/test_automation_events.py
"""

from __future__ import annotations

import contextlib
import importlib.util
import io
import pathlib
import sys
import tempfile
import textwrap
import unittest

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("automation_events", HERE / "automation-events.py")
ae = importlib.util.module_from_spec(spec)
sys.modules["automation_events"] = ae  # dataclasses resolve annotations through sys.modules
spec.loader.exec_module(ae)

TIMELINE = textwrap.dedent("""\
    seq,kind,at,payload,demo
    1,order_placed,2026-10-25 09:14:00+01,"{""order_number"": 200004711}",false
    2,line_received,2026-10-25 10:02:00+01,"{""line_id"": 1000231}",false
    3,receipt_posted,2026-10-26 09:00:00+01,"{""line_id"": 1000188}",true
    4,settlement_posted,2026-10-26 09:30:00+01,"{""line_id"": 1000190}",true
    """)


def write(text: str) -> pathlib.Path:
    f = tempfile.NamedTemporaryFile("w", suffix=".csv", delete=False, encoding="utf-8")
    f.write(text)
    f.close()
    return pathlib.Path(f.name)


class TimelineSpec(unittest.TestCase):
    def test_a_good_timeline_checks_clean(self):
        events = ae.load(write(TIMELINE))
        self.assertEqual([e.seq for e in events], [1, 2, 3, 4])
        self.assertEqual(events[0].payload, {"order_number": 200004711})
        self.assertTrue(events[2].demo)
        self.assertEqual(ae.check(events), [])

    def test_time_running_backwards_is_refused(self):
        bad = TIMELINE.replace("2026-10-25 10:02:00+01", "2026-10-25 08:00:00+01")
        self.assertTrue(any("before" in p for p in ae.check(ae.load(write(bad)))))

    def test_a_gap_in_seq_is_refused(self):
        bad = TIMELINE.replace("\n3,receipt_posted", "\n5,receipt_posted")
        self.assertTrue(any("seq" in p for p in ae.check(ae.load(write(bad)))))

    def test_a_payload_must_name_its_kinds_key_and_nothing_else(self):
        bad = TIMELINE.replace('{""line_id"": 1000231}', '{""order_number"": 1000231}')
        self.assertTrue(any("payload" in p for p in ae.check(ae.load(write(bad)))))
        extra = TIMELINE.replace('{""line_id"": 1000231}', '{""line_id"": 1000231, ""x"": 1}')
        self.assertTrue(any("payload" in p for p in ae.check(ae.load(write(extra)))))

    def test_an_unknown_kind_is_refused(self):
        bad = TIMELINE.replace("receipt_posted", "receipt_lost")
        self.assertTrue(any("kind" in p for p in ae.check(ae.load(write(bad)))))


class CommandSpec(unittest.TestCase):
    def run_check(self, text: str) -> tuple[int, str]:
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            rc = ae.main(["check", "--world", "cz", "--csv", str(write(text))])
        return rc, out.getvalue()

    def test_a_good_timeline_exits_0_with_its_counts(self):
        self.assertEqual(self.run_check(TIMELINE), (0, "4 events, 2 demo, 0 problems\n"))

    def test_a_bad_timeline_exits_1_and_names_the_problem(self):
        rc, out = self.run_check(TIMELINE.replace("receipt_posted", "receipt_lost"))
        self.assertEqual(rc, 1)
        self.assertIn("unknown kind 'receipt_lost'", out)


if __name__ == "__main__":
    unittest.main()
