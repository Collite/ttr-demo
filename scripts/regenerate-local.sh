#!/usr/bin/env bash
# The regenerate job (SO-demo P0·S0.2, contracts §1, D-21) on any checkout. regenerate.yml runs this script as-is, so
# a local run IS the workflow's dry run, minus the commit and the push.
#
#   scripts/regenerate-local.sh [<checkout>]          # default: the checkout this script is in
#
# Rebuilds generated/ and the Golem's layouts (model/layouts/agent/) at the [ttr-core] lock pin.
# When recipe inputs differ from master, also rebuilds the derived recipes at the [ttrp] pin.
#   exit 0   the derived artifacts are current. The loop guard: the workflow pushes nothing,
#            so its own push → pull_request → run chain stops after one bot commit.
#   exit 10  stale: rebuilt and left in the tree for the caller to commit
#   exit 1   a build failed or changed an authored model or recipe file
#   exit 2   the toolchain at <checkout>/../tatrman is not at toolchain.lock's [ttr-core].ref
#
# model/layouts/agent/ is the one folder under model/ the job writes: nobody authors it — scripts/agent-layout.mjs owns
# it, from agents/ and the model's area closure — so a new entity in the agent's area makes it stale exactly as it
# makes the lexicon stale, and the Studio cannot write it (SO-demo P1·S1.2, Bora's ruling 2026-10-28).
#
# The toolchain is the justfile's side-by-side `../tatrman`, built. RESOLVE_CLI / LEXICON_CLI / LAYOUTS_CLI override
# the three builds (the recipes' `cli=`, and the gen-layouts command); with all three set the ref check is skipped —
# that is the tests' stubs, not a way to build generated/ with another toolchain.
set -euo pipefail

mode="${1:-}"
case "$mode" in
  --recipes-needed|--derived-recipe-paths) shift ;;
esac
checkout="$(cd "${1:-$(dirname "$0")/..}" && pwd)"
cd "$checkout"

recipes_needed() {
  local base="${REGENERATE_BASE_REF:-}" changed untracked
  # [ttrp].extra-model-roots, the model manifest, and the compiler pin all feed the bundles.
  local inputs=(model automation authoring-stubs modeler.toml toolchain.lock)
  if [ -z "$base" ]; then
    base="$(git rev-parse --verify --quiet refs/remotes/origin/master ||
      git rev-parse --verify --quiet refs/heads/master || git rev-parse HEAD)" || return 1
  fi
  changed="$(git diff --name-only "$base" -- "${inputs[@]}")" || return 1
  untracked="$(git ls-files --others --exclude-standard -- "${inputs[@]}")" || return 1
  if [ -n "$changed$untracked" ]; then echo true; else echo false; fi
}

# Share the recipe path rules with the push step. The build guard also fingerprints files already
# authored before the build, so creating a sidecar cannot authorize overwriting an existing program.
recipe_files() {
  python3 - "$@" <<'PY'
import hashlib
import json
import os
from pathlib import Path
import stat
import subprocess
import sys


def derived(path, has_sidecar):
    if any(part.endswith('.bundle') for part in path.parts[1:-1]) or path.suffix == '.ttrd':
        return True
    if path.suffix == '.ttrp':
        return has_sidecar(path.with_suffix('.ttrd'))
    if len(path.parts) > 2 and path.name in ('README.md', 'README.cs.md'):
        suffix = '.cs.ttrd' if path.name == 'README.cs.md' else '.ttrd'
        sidecar = path.parent.name + suffix
        return has_sidecar(path.parent / sidecar) or has_sidecar(path.parent.parent / sidecar)
    return False


def fingerprint(path):
    if path.is_symlink():
        return ['symlink', os.readlink(path)]
    if path.is_file():
        return [stat.S_IMODE(path.stat().st_mode), hashlib.sha256(path.read_bytes()).hexdigest()]
    return None


def worktree_sidecar(path):
    return path.is_file() and not path.is_symlink()


def git_paths(*args):
    data = subprocess.check_output(['git', *args, '-z', '--', 'automation'])
    return {Path(os.fsdecode(name)) for name in data.split(b'\0') if name}


mode = sys.argv[1]
if mode == 'paths':
    changed = (git_paths('diff', '--no-renames', '--name-only', 'HEAD')
               | git_paths('diff', '--cached', '--no-renames', '--name-only')
               | git_paths('ls-files', '--others', '--exclude-standard'))
    old = git_paths('ls-tree', '-r', '--name-only', 'HEAD')
    for path in sorted(changed):
        if path.exists() or path.is_symlink():
            allowed = derived(path, worktree_sidecar) and (path not in old or derived(path, old.__contains__))
        else:
            allowed = path in old and derived(path, old.__contains__)
        if allowed:
            sys.stdout.buffer.write(os.fsencode(path) + b'\0')
else:
    authored = {str(path): fingerprint(path) for path in Path('automation').rglob('*')
                if (path.is_file() or path.is_symlink()) and not derived(path, worktree_sidecar)}
    if mode == 'snapshot':
        json.dump(authored, sys.stdout)
    else:
        with open(sys.argv[2]) as snapshot:
            before = json.load(snapshot)
        changed = sorted((authored.keys() - before.keys()) |
                         {name for name, original in before.items() if fingerprint(Path(name)) != original})
        if changed:
            print('regenerate: the build changed authored files under automation/ — refusing:', file=sys.stderr)
            print(*changed, sep='\n', file=sys.stderr)
            sys.exit(1)
PY
}

recipe_annotations() {
  python3 - "$1" <<'PY'
import ast
import json
from pathlib import Path
import re
import sys


def escape(value, property_value=False):
    value = value.replace('%', '%25').replace('\r', '%0D').replace('\n', '%0A')
    return value.replace(':', '%3A').replace(',', '%2C') if property_value else value


log = Path(sys.argv[1]).read_text()
diagnostics = []
source = None
if match := re.search(r'^(automation/.+): recipe refused\n(.*)$', log, re.M):
    source, raw = match.groups()
    try:
        # The English build prints the CLI's diagnostic list as Python repr on one line.
        parsed = ast.literal_eval(raw)
        if isinstance(parsed, list):
            diagnostics = parsed
    except (ValueError, SyntaxError):
        pass
elif match := re.search(r'^(automation/.+): Czech derivation refused: ', log, re.M):
    source = match[1]
    try:
        payload, _ = json.JSONDecoder().raw_decode(log[match.end():])
        diagnostics = payload['diagnostics'] + [
            diagnostic for recipe in payload.get('recipes', []) for diagnostic in recipe.get('diagnostics', [])
        ]
    except (ValueError, KeyError, TypeError):
        pass
elif match := re.search(r'^(automation/[^:\n]+):', log, re.M):
    source = match[1]

diagnostics = [item for item in diagnostics if isinstance(item, dict)]
for diagnostic in diagnostics or [{'message': 'Recipe build failed. See the build log for details.'}]:
    file = diagnostic.get('file')
    file = file if isinstance(file, str) and file else source
    properties = ''
    if file:
        path = Path(file)
        if path.is_absolute():
            path = path.relative_to(Path.cwd()) if path.is_relative_to(Path.cwd()) else Path(source or path.name)
        properties = ' file=' + escape(path.as_posix(), property_value=True)
        line = diagnostic.get('line')
        if type(line) is int and line > 0:
            properties += f',line={line}'
    message = str(diagnostic.get('message') or diagnostic)
    print(f"::error{properties}::{escape(message)}")
PY
}

case "$mode" in
  --recipes-needed) recipes_needed; exit ;;
  --derived-recipe-paths) recipe_files paths; exit ;;
esac

build_recipes="$(recipes_needed)"
# In CI the composite action supplies these values. A retry can land on a different recipe pin.
prepared_recipe_pin="${TTRP_REF:-} ${TTRP_VERSION:-}"
pins="$(python3 scripts/toolchain-lock.py)"   # its own line, so a failed read stops the script
while IFS='=' read -r key value; do export "$key=$value"; done <<<"$pins"
echo "toolchain.lock: ttr-core $TTR_CORE_REF · metadata ttr-metadata $VELES_TTR_METADATA"

if [ -n "${RESOLVE_CLI:-}" ] && [ -n "${LEXICON_CLI:-}" ] && [ -n "${LAYOUTS_CLI:-}" ]; then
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
# The Golem's layouts are left out: they are the build's to write.
agent_layouts=model/layouts/agent
model_hash() { find model -type f -not -path "$agent_layouts/*" -print0 | sort -z | xargs -0 sha256sum | sha256sum; }
model_before="$(model_hash)"
recipe_work="$(mktemp -d)"
trap 'rm -rf "$recipe_work"' EXIT
recipe_files snapshot > "$recipe_work/authored"

${LAYOUTS_CLI:-node scripts/agent-layout.mjs} || { echo "regenerate: gen-layouts failed" >&2; exit 1; }

just resolve-packages ${RESOLVE_CLI:+"$RESOLVE_CLI"} || { echo "regenerate: resolve-packages failed" >&2; exit 1; }
just build-lexicon ${LEXICON_CLI:+"$LEXICON_CLI"} || { echo "regenerate: build-lexicon failed" >&2; exit 1; }

recipe_status=0
if [ "$build_recipes" = true ]; then
  if [ -n "${TTRP_SHA:-}" ] && [ "$prepared_recipe_pin" != "$TTRP_REF $TTRP_VERSION" ]; then
    unset TTRP_CLI
  fi
  # Only runs outside the token-bearing push step may bootstrap a compiler.
  if [ -z "${TTRP_CLI:-}" ]; then
    if [ "${REGENERATE_NO_TOOLCHAIN_BUILD:-0}" = 1 ]; then
      echo "regenerate: the recipe toolchain was not prepared for this head — a fresh regenerate run is required" >&2
      exit 1
    fi
    just toolchain-ttrp || { echo "regenerate: recipe toolchain setup failed" >&2; exit 1; }
  fi
  just build-recipes > "$recipe_work/stdout" 2> "$recipe_work/stderr" || recipe_status=$?
  sed 's/^/recipe build: /' "$recipe_work/stdout" "$recipe_work/stderr"
  if [ "$recipe_status" -ne 0 ]; then
    recipe_annotations "$recipe_work/stderr" || true
  fi
fi
if [ "$(model_hash)" != "$model_before" ]; then
  echo "regenerate: the build changed files under model/ outside $agent_layouts/ — refusing (the job never commits authored model/**):" >&2
  git status --porcelain -- model ":!$agent_layouts" >&2
  exit 1
fi
recipe_files verify "$recipe_work/authored"
if [ "$recipe_status" -ne 0 ]; then exit 1; fi

stale="$(git status --porcelain -- generated "$agent_layouts")"
recipe_files paths > "$recipe_work/derived"
if [ -z "$stale" ] && [ ! -s "$recipe_work/derived" ]; then
  echo "regenerate: nothing stale"
  exit 0
fi
if [ -n "$stale" ]; then echo "$stale"; fi
if [ -s "$recipe_work/derived" ]; then git status --short -- automation; fi
echo "regenerate: stale — rebuilt, left in the tree to commit"
exit 10
