#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
oracle="${1:?usage: bash data/dx-d102-cz/test-local.sh <frozen review.rows.json>}"

unset PGDATABASE PGPASSWORD PGPASSFILE PGOPTIONS PGSERVICE PGSERVICEFILE
source "$here/../automation/tests/pg-local.sh"
trap pg_local_stop EXIT
pg_local_start
python3 "$here/test-local.py" "$oracle"
