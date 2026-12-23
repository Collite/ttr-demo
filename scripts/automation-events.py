#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# ///
"""Check the demo day's event timeline that the generator planted (data/automation/60-events.sql →
data/automation/events/<world>.csv): seq 1..n in time order, the four kinds, one integer key each.

    uv run scripts/automation-events.py check --world cz [--csv FILE] [--db-url URL]

With --db-url it also checks (read-only, psql) that every event's key exists in the world's database.
"""

from __future__ import annotations

import argparse
import csv
import datetime as dt
import json
import pathlib
import re
import subprocess
import sys
from dataclasses import dataclass
from typing import Any

KINDS = ("order_placed", "line_received", "receipt_posted", "settlement_posted")
KEY_OF = {"order_placed": "order_number", "line_received": "line_id", "receipt_posted": "line_id",
          "settlement_posted": "line_id"}
ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA = ROOT / "data" / "automation"


@dataclass(frozen=True)
class Event:
    seq: int
    kind: str
    at: dt.datetime
    payload: dict
    demo: bool

    @property
    def key(self) -> Any:
        return self.payload.get(KEY_OF.get(self.kind, ""))


def parse_at(text: str) -> dt.datetime:
    # Postgres prints an offset as +01 when it has no minutes; fromisoformat wants +01:00 on every 3.11
    text = text.strip()
    if re.search(r"[+-]\d\d$", text):
        text += ":00"
    return dt.datetime.fromisoformat(text)


def load(path: pathlib.Path) -> list[Event]:
    with open(path, newline="", encoding="utf-8") as f:
        return [Event(int(r["seq"]), r["kind"], parse_at(r["at"]), json.loads(r["payload"]),
                      r["demo"].strip().lower() in ("t", "true", "1"))
                for r in csv.DictReader(f)]


def check(events: list[Event]) -> list[str]:
    problems = []
    for i, e in enumerate(events):
        if e.seq != i + 1:
            problems.append(f"seq {e.seq} at position {i + 1}: seq must run 1..n")
        if i and e.at < events[i - 1].at:
            problems.append(f"seq {e.seq} at {e.at.isoformat()} is before seq {events[i - 1].seq}")
        if e.kind not in KINDS:
            problems.append(f"seq {e.seq}: unknown kind {e.kind!r}")
            continue
        if set(e.payload) != {KEY_OF[e.kind]} or not isinstance(e.key, int):
            problems.append(f"seq {e.seq}: a {e.kind} payload is {{{KEY_OF[e.kind]}: <int>}}, got {e.payload}")
    return problems


def check_world(events: list[Event], db_url: str) -> list[str]:
    """Every key exists in the world: an open order, or a return line (psql; read-only)."""
    def ids(sql: str) -> set[int]:
        out = subprocess.run(["psql", "-X", "-tA", "-v", "ON_ERROR_STOP=1", db_url, "-c", sql],
                             check=True, capture_output=True, text=True).stdout
        return {int(x) for x in out.split()}
    orders = ids("SELECT so_order_number FROM sales_order WHERE so_state IN ('placed', 'held')")
    lines = ids("SELECT rl_line_id FROM return_request_line")
    return [f"seq {e.seq}: {e.kind} {e.key} is not in the world"
            for e in events if e.key not in (orders if e.kind == "order_placed" else lines)]


def default_csv(world: str) -> pathlib.Path:
    return DATA / "events" / f"{world}.csv"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Check the demo day's event timeline")
    sub = ap.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("check", help="validate the timeline")
    c.add_argument("--world", required=True, choices=("us", "cz"))
    c.add_argument("--csv", help="default: data/automation/events/<world>.csv")
    c.add_argument("--db-url", help="also check every key exists in this database (psql)")
    args = ap.parse_args(argv)

    events = load(pathlib.Path(args.csv) if args.csv else default_csv(args.world))
    problems = check(events)
    if args.db_url and not problems:
        problems += check_world(events, args.db_url)
    for p in problems:
        print(p)
    print(f"{len(events)} events, {sum(e.demo for e in events)} demo, {len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
