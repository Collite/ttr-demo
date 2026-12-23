#!/usr/bin/env bash
# The regenerate job (SO-demo P0·S0.2, contracts §1, D-21) on any checkout. regenerate.yml runs this script as-is, so
# a local run IS the workflow's dry run, minus the commit and the push.
#
#   scripts/regenerate-local.sh [<checkout>]          # default: the checkout this script is in
#
# Rebuilds generated/ at the [ttr-core] lock pin.
#   exit 0   generated/ is current. The loop guard: the workflow pushes nothing,
#            so its own push → pull_request → run chain stops after one bot commit.
#   exit 10  stale: rebuilt and left in the tree for the caller to commit
#   exit 1   a build failed or changed a file under model/ or automation/
#   exit 2   the toolchain at <checkout>/../tatrman is not at toolchain.lock's [ttr-core].ref
#
# The toolchain is the justfile's side-by-side `../tatrman`, built. RESOLVE_CLI and LEXICON_CLI override the two
# model build commands for tests. The ref check is skipped only when both overrides are set.
set -euo pipefail

checkout="$(cd "${1:-$(dirname "$0")/..}" && pwd)"
cd "$checkout"

pins="$(python3 scripts/toolchain-lock.py)"   # its own line, so a failed read stops the script
while IFS='=' read -r key value; do export "$key=$value"; done <<<"$pins"
echo "toolchain.lock: ttr-core $TTR_CORE_REF · metadata ttr-metadata $VELES_TTR_METADATA"

if [ -n "${RESOLVE_CLI:-}" ] && [ -n "${LEXICON_CLI:-}" ]; then
  echo "regenerate: CLI overrides set — the toolchain's ref is not checked"
else
  toolchain="$checkout/../tatrman"
  have="$(git -C "$toolchain" rev-parse HEAD 2>/dev/null || true)"
  want="$(git -C "$toolchain" rev-parse --verify --quiet "$TTR_CORE_REF^{commit}" 2>/dev/null || true)"
  if [ -z "$have" ] || [ "$have" != "$want" ]; then
    echo "regenerate: $toolchain is at '${have:0:12}', toolchain.lock pins $TTR_CORE_REF${want:+ (${want:0:12})} — check that out and build it first" >&2
    exit 2
  fi
fi

# Content, not `git status`: a file already modified before the build and modified again by it reads the same there.
model_hash() {
  local roots=(model)
  if [ -d automation ]; then roots+=(automation); fi
  find "${roots[@]}" -type f -print0 | sort -z | xargs -0 sha256sum | sha256sum
}
model_before="$(model_hash)"

just resolve-packages ${RESOLVE_CLI:+"$RESOLVE_CLI"} || { echo "regenerate: resolve-packages failed" >&2; exit 1; }
just build-lexicon ${LEXICON_CLI:+"$LEXICON_CLI"} || { echo "regenerate: build-lexicon failed" >&2; exit 1; }

if [ "$(model_hash)" != "$model_before" ]; then
  echo "regenerate: the build changed files under model/ or automation/ — refusing:" >&2
  git status --porcelain -- model automation >&2
  exit 1
fi
stale="$(git status --porcelain -- generated)"
if [ -z "$stale" ]; then
  echo "regenerate: nothing stale"
  exit 0
fi
echo "$stale"
echo "regenerate: stale — rebuilt, left in the tree to commit"
exit 10
