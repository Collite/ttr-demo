"""Emit a read-only M1.2 pilot differential for an approved reader session.

The probe maps selected logical inputs to their reviewed physical columns.
It does not run the query door or verify SQL emitted by the serving reader.
"""

import hashlib
from pathlib import Path
import re
import sys


FROZEN_REFS = {
    "refunds": "08d36e65d75e04a9a284c8f49ac5bf63b5332d2344ff8508e2a32e5e55092717",
    "stock": "fb6521bda2dcc68f5ba0e4a26346b9783a7aed2a9e7502c5b9e4b776871d27a9",
    "tv": "a16c3acba298fde8272b2b96e4d9e8c0e8d7b1bae676e3927f75aef8d314bcf8",
    "season": "e768f09dc6da2549a32e00fe5ee60fea3a7be31276b1be2693985e50c5d19392",
    "stores": "71a5f0c61322f238c04ae6c91047df594793ce87605439c3be9281f19b3aa180",
}
CASES = (
    ("refund_model_common", "refund_checked", "refund_expected", 3),
    ("refund_physical_cutoff", "cutoff_checked", "cutoff_expected", 3),
    ("refund_case_null_and_unknown", "refund_control", "refund_control_expected", 2),
    ("refund_case_physical_cutoff", "cutoff_control", "cutoff_control_expected", 2),
    ("stock_model_daily", "stock_checked", "stock_expected", 6),
    ("stock_model_episode_on_observed_day", "episodes_checked", "episodes_expected", 6),
    ("story_s1_season_rollup", "season_checked", "season_frozen", 11),
    ("story_s2_descriptive_tv", "tv_model", "tv_frozen", 2),
    ("story_s4_store_rollup", "stores_checked", "stores_frozen", 3),
)


def statement(text):
    sql = re.sub(r"(?m)^[ \t]*--[^\n]*\n", "", text).strip().removesuffix(";").rstrip()
    if ";" in sql or re.match(r"^(SELECT|WITH)\b", sql) is None:
        raise ValueError("expected one SELECT or WITH statement")
    return sql


def frozen_sql(root, name):
    payload = (root / f"run-set/hartland/sql/{name}.sql").read_bytes()
    if hashlib.sha256(payload).hexdigest() != FROZEN_REFS[name]:
        raise ValueError(f"unreviewed frozen reference: {name}")
    return statement(payload.decode("utf-8"))


def model_sql(root, filename, name):
    text = (root / f"model/er/{filename}.ttrm").read_text(encoding="utf-8")
    match = re.findall(rf'^def query {re.escape(name)} \{{\n(?:(?!^\}}).)*?'
                       r'^\s*sourceText: """sql\n(.*?)\n"""\n\}',
                       text, flags=re.MULTILINE | re.DOTALL)
    if len(match) != 1:
        raise ValueError(f"expected exactly one query body: {name}")
    return statement(match[0])


def physical_inputs(sql, bindings):
    logical_relation = r"\ber\.entity\.[a-z0-9_]+\b"
    if set(re.findall(logical_relation, sql)) != bindings.keys():
        raise ValueError("query does not match the reviewed physical input map")
    return re.sub(logical_relation, lambda match: bindings[match[0]], sql)


def compare(case_name, actual, reference, expected_rows):
    return f"""
SELECT '{case_name}' AS case_name,
       (SELECT count(*) FROM {actual}) AS candidate_rows,
       (SELECT count(*) FROM {reference}) AS reference_rows,
       {expected_rows} AS expected_rows,
       (SELECT count(*) FROM (
            (SELECT * FROM {actual} EXCEPT ALL SELECT * FROM {reference})
            UNION ALL
            (SELECT * FROM {reference} EXCEPT ALL SELECT * FROM {actual})
       ) AS mismatches) AS mismatch_rows
""".strip()


def build_probe(root):
    refund_body = model_sql(root, "return-request-outcomes", "return_request_outcome_q")
    if re.search(r"\bFILTER\s*\(", refund_body, re.IGNORECASE):
        raise ValueError("refund query uses aggregate FILTER, unsupported by the pinned encoder")
    refund_model = physical_inputs(refund_body, {"er.entity.d214_returns": "hartland.d214_returns"})
    refund_control = physical_inputs(refund_body, {"er.entity.d214_returns": "refund_control_input"})
    stock_model = physical_inputs(
        model_sql(root, "stock-cover-observations", "stock_cover_observation_q"),
        {"er.entity.d206_stock_cover": "stock_input"},
    )
    episode_model = physical_inputs(
        model_sql(root, "stock-episode-observations", "stock_episode_observation_q"),
        {"er.entity.stock_cover_observation": "stock_model", "er.entity.stockout": "stockout_input"},
    )
    tv_model = physical_inputs(
        model_sql(root, "detectors", "story_s2"),
        {"er.entity.d207_attainment": "hartland.d207_attainment", "er.entity.promotion": "promotion_input",
         "er.entity.campaign": "campaign_input", "er.entity.product_line": "product_line_input"},
    )

    order_inputs = {
        "er.entity.sales_order": "order_input", "er.entity.sales_order_line": "order_line_input",
        "er.entity.sku": "sku_input", "er.entity.product": "product_input",
        "er.entity.product_line": "product_line_input",
    }
    season_model = physical_inputs(model_sql(root, "detectors", "story_s1"), order_inputs)
    stores_model = physical_inputs(
        model_sql(root, "detectors", "story_s4"),
        {**order_inputs, "er.entity.customer": "customer_input", "er.entity.store": "store_input"},
    )
    season_frozen = frozen_sql(root, "season")
    weekly, separator, rollup = season_frozen.partition("\n), averages AS (")
    if not separator or not weekly.startswith("WITH weekly AS ("):
        raise ValueError("the reviewed seasonal reference no longer has a separate weekly input")

    sql = f"""
WITH refund_model AS (
{refund_model}
), refund_frozen AS (
{frozen_sql(root, "refunds")}
), refund_checked AS (
    SELECT requested_resolution, source_rows, distinct_request_lines, missing_request_line_ids,
           paid_status_rows, open_status_rows, zero_status_rows,
           unknown_status_rows + missing_status_rows, other_status_rows, first_open_issue, last_open_issue
    FROM refund_model
), refund_expected AS (
    SELECT requested_resolution, request_line_rows, distinct_request_lines, missing_request_line_ids,
           paid, open, zero, unknown, other_status, first_open_issue, last_open_issue
    FROM refund_frozen
), cutoff_checked AS (
    SELECT requested_resolution,
           count(*) FILTER (WHERE status = 'paid' AND paid_on > DATE '2025-12-31')
    FROM hartland.d214_returns
    GROUP BY requested_resolution
), cutoff_expected AS (
    SELECT requested_resolution, paid_after_cutoff FROM refund_frozen
), refund_control_input(requested_resolution, request_line_id, status, issued_on, paid_on) AS (
    VALUES
        (NULL::text, 1::bigint, 'unknown', DATE '2025-11-03', NULL::date),
        (NULL, 1, NULL, DATE '2025-11-03', NULL),
        (NULL, NULL, 'other', NULL, NULL),
        ('refund', 2, 'open', DATE '2025-11-01', NULL),
        ('refund', 3, 'open', DATE '2025-11-03', NULL),
        ('refund', 4, 'paid', DATE '2025-12-01', DATE '2025-12-31'),
        ('refund', 5, 'paid', DATE '2025-12-01', DATE '2026-01-01'),
        ('refund', 6, 'zero', DATE '2025-12-01', NULL)
), refund_control AS (
{refund_control}
), refund_control_expected AS (
    VALUES (NULL::text, 3, 1, 1, 0, 0, 0, 1, 1, 1, NULL::date, NULL::date),
           ('refund', 5, 5, 0, 2, 2, 1, 0, 0, 0, DATE '2025-11-01', DATE '2025-11-03')
), cutoff_control AS (
    SELECT requested_resolution,
           count(*) FILTER (WHERE status = 'paid' AND paid_on > DATE '2025-12-31')
    FROM refund_control_input
    GROUP BY requested_resolution
), cutoff_control_expected AS (
    VALUES (NULL::text, 0), ('refund', 1)
), stock_target AS (
    SELECT s.sku_id, s.sku_code, s.name AS sku_name, d.site_id, d.code AS dc_code
    FROM hartland.sku s CROSS JOIN hartland.site d
    WHERE s.sku_code = '2931000000180' AND d.code = 'DC-MODRICE'
), stock_days AS (
    SELECT DATE '2024-03-31' + day_offset AS day
    FROM generate_series(0, 5) AS offsets(day_offset)
), stock_input AS (
    SELECT c.*
    FROM hartland.d206_stock_cover c
    JOIN stock_target t ON t.sku_id = c.sku_id AND t.site_id = c.dc_site_id
    WHERE c.day BETWEEN DATE '2024-03-31' AND DATE '2024-04-05'
), stockout_input AS (
    SELECT e.stockout_id AS id, e.sku_id, e.dc_site_id AS dc_id, e.from_day AS started_on, e.to_day AS ended_on
    FROM hartland.stockout e
    JOIN stock_target t ON t.sku_id = e.sku_id AND t.site_id = e.dc_site_id
    WHERE e.from_day <= DATE '2024-04-05' AND (e.to_day IS NULL OR e.to_day > DATE '2024-03-31')
), stock_model AS (
{stock_model}
), episode_model AS (
{episode_model}
), stock_frozen AS (
{frozen_sql(root, "stock")}
), stock_checked AS (
    SELECT t.sku_code, t.sku_name, t.dc_code, d.day, coalesce(m.snapshot_count, 0),
           m.on_hand_cases, m.in_transit_cases, m.forecast_cases_14d, m.forecast_status,
           m.days_cover, m.min_days, m.max_days
    FROM stock_days d CROSS JOIN stock_target t
    LEFT JOIN stock_model m ON m.day = d.day AND m.sku_id = t.sku_id AND m.dc_site_id = t.site_id
), stock_expected AS (
    SELECT sku_code, sku_name, dc_code, day, snapshot_count,
           on_hand_cases, in_transit_cases, forecast_cases_14d, forecast_status,
           days_cover, min_days, max_days
    FROM stock_frozen
), episodes_checked AS (
    SELECT t.sku_code, t.dc_code, e.day, e.episode_count
    FROM episode_model e JOIN stock_target t ON t.sku_id = e.sku_id AND t.site_id = e.dc_site_id
), episodes_expected AS (
    SELECT sku_code, dc_code, day, CASE WHEN episode_active_on_day THEN 1 ELSE 0 END
    FROM stock_frozen
    WHERE snapshot_count > 0 AND episode_count = 1
), promotion_input AS (
    SELECT promotion_id AS id, campaign_id, target_product_line_id FROM hartland.promotion
), campaign_input AS (
    SELECT campaign_id AS id, has_tv FROM hartland.campaign
), product_line_input AS (
    SELECT product_line_id AS id, code, name, is_premium FROM hartland.product_line
), order_input AS (
    SELECT sales_order_id AS id, customer_id, ordered_on FROM hartland.sales_order
), order_line_input AS (
    SELECT sales_order_id, sku_id, qty_cases FROM hartland.sales_order_line
), sku_input AS (
    SELECT sku_id AS id, product_id FROM hartland.sku
), product_input AS (
    SELECT product_id AS id, product_line_id FROM hartland.product
), customer_input AS (
    SELECT customer_id AS id, store_id, channel FROM hartland.customer
), store_input AS (
    SELECT store_id AS id, street_type FROM hartland.store
), season_checked AS (
    WITH weekly AS (
{season_model}
{separator}{rollup}
), season_frozen AS (
{season_frozen}
), stores_model AS (
{stores_model}
), stores_frozen AS (
{frozen_sql(root, "stores")}
), stores_checked AS (
    SELECT s.street_type, r.featured_line, sum(s.store_count) AS eligible_stores,
           coalesce(sum(s.store_count) FILTER (WHERE NOT s.tied AND s.leading_line = r.featured_line), 0)
             AS featured_sole_leaders,
           coalesce(sum(s.store_count) FILTER (WHERE s.tied), 0) AS tied_stores,
           coalesce(sum(s.store_count) FILTER (WHERE NOT s.tied AND s.leading_line <> r.featured_line), 0)
             AS other_sole_leaders
    FROM stores_model s
    LEFT JOIN stores_frozen r ON r.street_type = s.street_type
    GROUP BY s.street_type, r.featured_line
), tv_model AS (
{tv_model}
), tv_frozen AS (
{frozen_sql(root, "tv")}
)
""".strip()
    return sql + "\n" + "\nUNION ALL\n".join(compare(*case) for case in CASES) + "\nORDER BY case_name;"


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: m12-reference-sql.py <candidate checkout>")
    print(build_probe(Path(sys.argv[1])))
