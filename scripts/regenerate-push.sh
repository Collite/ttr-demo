#!/usr/bin/env bash
# Commit rebuilt generated/, the Golem's layouts and derived recipe files together, and push to the branch
# they were built for (SO-demo P0·S0.2, review-121 R9/R11, SC D-63)
# — regenerate.yml's push step, run after scripts/regenerate-local.sh exited 10.
#
#   scripts/regenerate-push.sh <branch>          # from inside the checkout
#
# A Studio save can land on the branch during the build; the push is then rejected as non-fast-forward. A rebase would
# be wrong — an archive built for the old head is stale on the new one (any model edit moves the snapshot id, SO-1 memo
# W-4) — so the script fetches the new head, resets to it and regenerates there: nothing stale → exit 0 (the new head
# is current); rebuilt → commit and push again; anything else → that exit code. At most REGENERATE_PUSH_ATTEMPTS pushes
# (default 3), then exit 1, "the branch kept moving". Any other push failure (auth, a hook, the network) exits 1 at
# once, not retried.
# A retry uses the prepared toolchain. If the new head needs another compiler, a fresh run prepares it before minting
# its App token.
#
# Env: BOT_NAME, BOT_EMAIL — the commit's identity. GH_TOKEN (optional) — sent as the HTTP auth header of the push and
# the fetch for that one command, never written to .git/config (the checkout persists no credentials, review-121 R11).
#
# Refuses (exit 1, nothing committed, nothing reset) when anything outside the derived paths is modified.
# A retry resets the tree, so it must never run over someone's edits.
set -euo pipefail

branch="${1:?usage: regenerate-push.sh <branch>}"
: "${BOT_NAME:?BOT_NAME is not set}" "${BOT_EMAIL:?BOT_EMAIL is not set}"
attempts="${REGENERATE_PUSH_ATTEMPTS:-3}"
cd "$(git rev-parse --show-toplevel)"

# git, with the token as this one command's auth header when there is one.
authed() {
  if [ -n "${GH_TOKEN:-}" ]; then
    local basic
    basic="$(printf 'x-access-token:%s' "$GH_TOKEN" | base64 | tr -d '\n')"
    git -c http.https://github.com/.extraheader="AUTHORIZATION: basic $basic" "$@"
  else
    git "$@"
  fi
}

commit() {
  local built=(generated model/layouts/agent)
  local excluded=(':!generated' ':!model/layouts/agent')
  local recipes dirty p
  recipes="$(mktemp)"
  bash scripts/regenerate-local.sh --derived-recipe-paths > "$recipes" || { rm -f "$recipes"; return 1; }
  while IFS= read -r -d '' p; do
    built+=(":(literal)$p")
    excluded+=(":(exclude,literal)$p")
  done < "$recipes"
  rm -f "$recipes"
  dirty="$(git status --porcelain --no-renames -- . "${excluded[@]}")"
  if [ -n "$dirty" ]; then
    echo "regenerate-push: refusing — files outside generated/, model/layouts/agent/ and derived recipes are modified, and a retry would reset them:" >&2
    echo "$dirty" >&2
    return 1
  fi
  if [ -z "$(git status --porcelain --no-renames -- "${built[@]}")" ]; then
    echo "regenerate-push: nothing to commit — run it after regenerate-local.sh exits 10" >&2
    return 1
  fi

  # Only the paths that exist on disk or in the index: `git add` refuses a pathspec that matches nothing.
  local present=()
  for p in "${built[@]}"; do
    if [ -e "${p#:(literal)}" ] || [ -L "${p#:(literal)}" ] || [ -n "$(git ls-files -- "$p")" ]; then
      present+=("$p")
    fi
  done
  if [ -n "${present[0]:-}" ]; then
    git add -A -- "${present[@]}"
  fi
  git -c user.name="$BOT_NAME" -c user.email="$BOT_EMAIL" commit -q -m "regenerate: derived artifacts for $(git rev-parse --short HEAD)"
}

commit
attempt=1
while :; do
  echo "regenerate-push: push attempt $attempt of $attempts → $branch"
  set +e
  out="$(authed push origin "HEAD:refs/heads/$branch" 2>&1)"
  code=$?
  set -e
  printf '%s\n' "$out"
  if [ "$code" -eq 0 ]; then
    echo "regenerate-push: pushed $(git rev-parse --short HEAD) to $branch"
    exit 0
  fi
  if ! grep -qE 'non-fast-forward|fetch first' <<<"$out"; then
    echo "regenerate-push: the push failed for another reason than a moved branch — not retried" >&2
    exit 1
  fi
  if [ "$attempt" -ge "$attempts" ]; then
    echo "regenerate-push: the branch kept moving — gave up after $attempts push attempts" >&2
    exit 1
  fi
  attempt=$((attempt + 1))
  echo "regenerate-push: $branch moved during the build — regenerating on its new head"
  authed fetch -q --depth=1 origin "refs/heads/$branch"
  git reset -q --hard FETCH_HEAD
  set +e
  REGENERATE_NO_TOOLCHAIN_BUILD=1 env -u GH_TOKEN -u STUDIO_APP_ID -u APP_SLUG bash scripts/regenerate-local.sh
  code=$?
  set -e
  case "$code" in
    0)  echo "regenerate-push: the new head is current — nothing to push"; exit 0 ;;
    10) commit ;;
    *)  exit "$code" ;;
  esac
done
