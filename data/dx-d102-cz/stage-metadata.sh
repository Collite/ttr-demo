#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
destination="${1:?usage: bash data/dx-d102-cz/stage-metadata.sh <new-metadata-source-root>}"

mkdir -- "$destination"
mkdir -- "$destination/reviews"
cp -- "$here/model/modeler.toml" "$destination/modeler.toml"
cp -- "$here/model/review.ttrm.fixture" "$destination/reviews/review.ttrm"
