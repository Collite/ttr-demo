#!/usr/bin/env bash
# The golden cases of the recipes, `automation/recipes/tests/<recipe>.yaml`: what a recipe reads, and not only what its rule set
# is given. A throwaway local PostgreSQL (data/automation/tests/pg-local.sh: no Docker, no cluster) with a small invented
# world, then DuckDB of the version that the automation service has.
#
#   automation/tests/recipe-cases.sh [folder of the bundles]     the committed ones when none is named
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=../../data/automation/tests/pg-local.sh
source "$ROOT/data/automation/tests/pg-local.sh"
trap 'pg_local_stop' EXIT
pg_local_start || exit 1
uv run --quiet --python 3.12 --with duckdb==1.5.6 --with pyyaml==6.0.3 python3 -I "$ROOT/automation/tests/recipe-cases.py" "$ROOT" "${1:-$ROOT/automation}"
