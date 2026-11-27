#!/usr/bin/env bash
# land.sh <pr-number> — bring a PR up to date, GATE it, and report LANDABLE.
#
# Every failed check exits non-zero, and the LANDABLE verdict sits behind all of
# them. A check that is reported but not honoured (a gate that prints a failure
# and proceeds anyway) would make the verdict meaningless, so none is allowed.
#
# Merges origin/<base> INTO the branch rather than rebasing. Branches may carry
# merge commits, so a rebase buys nothing and would need a force-push —
# and force-pushing a branch you do not own is how you destroy the work you were
# trying to help with.
#
# STACK-AGNOSTIC. It needs git and gh; everything else is detected from the
# repo. Supported gate runners, in precedence order:
#
#     just · make · npm/pnpm/yarn/bun · cargo · go · python (uv/poetry/tox/
#     pytest+ruff+mypy) · mix · gradle
#
# A gate the repo does not have is SKIPPED and NAMED. An unrun gate is a fact
# for the review, never a silence — the summary at the end lists every skip so
# the reviewer can quote it.
#
# Env:
#   LAND_MERGE=1        also merge the PR (opt-in; for whoever has that authority)
#   CI_WAIT_SECONDS=N   how long to wait for CI on the merge commit (default 900)
#   CI_START_SECONDS=N  how long to wait for checks to APPEAR on the pushed commit
#                       (default 90 if the repo has CI config files, else 10)
#   LAND_SKIP_CI=1      do not wait for CI (say so in the review)
#
# Exit: 0 landable · 1 a gate failed · 2 usage/environment error
set -euo pipefail

PR=${1:?usage: land.sh <pr-number>}

command -v gh  >/dev/null || { echo "land.sh: needs gh"  >&2; exit 2; }
command -v git >/dev/null || { echo "land.sh: needs git" >&2; exit 2; }

ROOT=$(git rev-parse --show-toplevel) || { echo "land.sh: not in a git repo" >&2; exit 2; }
cd "$ROOT"

say()  { printf '  %s\n' "$*"; }
fail() { printf '\n  FAIL: %s\n' "$*" >&2; exit 1; }

# newline-delimited, not an array: bash 3.2 (macOS default) errors on an empty
# array expansion under `set -u`, and this script must run on a stock Mac.
SKIPPED=""
skip() { SKIPPED="$SKIPPED$1: $2\n"; printf '  %s: %s — SKIPPED (say so in the review)\n' "$1" "$2"; }

LOGDIR=$(mktemp -d)
trap 'rm -rf "$LOGDIR"' EXIT

# ── 1. the PR must still be open ────────────────────────────────────────────
META=$(gh pr view "$PR" --json state,isDraft,baseRefName,headRefName,mergeable,author \
  --jq '[.state,.isDraft,.baseRefName,.headRefName,.mergeable,.author.login] | @tsv')
IFS=$'\t' read -r STATE DRAFT BASE HEAD MERGEABLE AUTHOR <<<"$META"

printf '\n── landing #%s (%s by %s) ──\n' "$PR" "$HEAD" "$AUTHOR"
[ "$STATE" = "OPEN" ]  || fail "PR is $STATE, not OPEN — nothing to land"
[ "$DRAFT" = "false" ] || fail "PR is a draft"
[ "$MERGEABLE" != "CONFLICTING" ] || fail "PR conflicts with $BASE — the author needs to resolve it"

git fetch -q origin

# ── 2. a disposable worktree, never your working tree ───────────────────────
WT="${TMPDIR:-/tmp}/land-pr-$PR"
cleanup() {
  cd "$ROOT" 2>/dev/null || return 0
  # Unlink linked dependency directories BEFORE removing the worktree, so the
  # removal cannot recurse into the main checkout. rmdir unlinks without
  # descending.
  for d in node_modules vendor .venv target; do
    [ -L "$WT/$d" ] && rm -f "$WT/$d" 2>/dev/null || true
    [ -d "$WT/$d" ] && rmdir "$WT/$d" 2>/dev/null || true
  done
  git worktree remove --force "$WT" 2>/dev/null || true
  git worktree prune 2>/dev/null || true
}
trap 'cleanup; rm -rf "$LOGDIR"' EXIT

rm -rf "$WT" 2>/dev/null || true
git worktree prune
git worktree add -q --detach "$WT" "origin/$HEAD" || fail "cannot check out origin/$HEAD"
cd "$WT"

say "head $(git rev-parse --short HEAD), behind $BASE by $(git rev-list --count "HEAD..origin/$BASE")"

# ── 3. bring the base in ────────────────────────────────────────────────────
if ! git merge --no-ff --no-edit "origin/$BASE" >/dev/null 2>&1; then
  printf '  CONFLICT with %s:\n' "$BASE"
  git diff --name-only --diff-filter=U | sed 's/^/      /'
  git merge --abort || true
  fail "merge conflict — the author needs to resolve it"
fi
say "merged $BASE -> $(git rev-parse --short HEAD)"

# Does the PR head carry CI config? If so, "no checks reported" right after the
# push means the new run has not registered yet, not that the repo has no CI.
CI_CONFIGURED=0
for f in .github/workflows/*.yml .github/workflows/*.yaml .circleci/config.yml \
         .travis.yml Jenkinsfile azure-pipelines.yml .buildkite/pipeline.yml; do
  [ -e "$f" ] && CI_CONFIGURED=1
done

# ── 4. the gate ─────────────────────────────────────────────────────────────
# run <label> <command…> — blocking. On failure prints the tail and stops.
run() {
  local label=$1; shift
  local log="$LOGDIR/$label.log"
  if "$@" >"$log" 2>&1; then
    say "$label ok  ($*)"
  else
    sed -e 's/\x1b\[[0-9;]*m//g' "$log" | tail -20 | sed 's/^/      /'
    fail "$label — against the post-merge tree. NOT landable."
  fi
}

have()      { command -v "$1" >/dev/null 2>&1; }
npm_script() { node -e "process.exit(require('./package.json').scripts?.['$1']?0:1)" 2>/dev/null; }
make_target() { grep -qE "^$1:" Makefile 2>/dev/null; }
just_recipe() { just --summary 2>/dev/null | tr ' ' '\n' | grep -qx "$1"; }

RUNNER=none

# --- just ---------------------------------------------------------------
if [ -f justfile ] || [ -f Justfile ] || [ -f .justfile ]; then
  if have just; then
    RUNNER=just
    say "runner: just"
    for pair in "types:typecheck types check" "lint:lint fmt-check clippy" "test:test tests" "build:build"; do
      label=${pair%%:*}; found=""
      for r in ${pair#*:}; do just_recipe "$r" && { found=$r; break; }; done
      [ -n "$found" ] && run "$label" just "$found" || skip "$label" "no just recipe"
    done
  else
    say "justfile present but 'just' is not installed"
  fi
fi

# --- make ---------------------------------------------------------------
if [ "$RUNNER" = none ] && [ -f Makefile ]; then
  RUNNER=make
  say "runner: make"
  for pair in "types:typecheck types check" "lint:lint fmt-check" "test:test tests check-test" "build:build all"; do
    label=${pair%%:*}; found=""
    for t in ${pair#*:}; do make_target "$t" && { found=$t; break; }; done
    [ -n "$found" ] && run "$label" make "$found" || skip "$label" "no make target"
  done
fi

# --- node ---------------------------------------------------------------
if [ "$RUNNER" = none ] && [ -f package.json ]; then
  RUNNER=node
  if   [ -f pnpm-lock.yaml ] && have pnpm; then PM=pnpm
  elif [ -f yarn.lock ]      && have yarn; then PM=yarn
  elif [ -f bun.lockb ]      && have bun;  then PM=bun
  else PM=npm; fi
  say "runner: $PM"
  have "$PM" || fail "$PM not installed"
  say "installing…"
  case $PM in
    npm)  npm install --silent  >"$LOGDIR/install.log" 2>&1 || { tail -20 "$LOGDIR/install.log" | sed 's/^/      /'; fail "install"; } ;;
    *)    "$PM" install         >"$LOGDIR/install.log" 2>&1 || { tail -20 "$LOGDIR/install.log" | sed 's/^/      /'; fail "install"; } ;;
  esac
  for pair in "types:typecheck type-check tsc" "lint:lint" "test:test" "build:build"; do
    label=${pair%%:*}; found=""
    for s in ${pair#*:}; do npm_script "$s" && { found=$s; break; }; done
    if [ -n "$found" ]; then
      case $PM in npm) run "$label" npm run "$found" ;; *) run "$label" "$PM" run "$found" ;; esac
    else
      skip "$label" "no such package.json script"
    fi
  done
fi

# --- rust ---------------------------------------------------------------
if [ "$RUNNER" = none ] && [ -f Cargo.toml ]; then
  RUNNER=cargo
  say "runner: cargo"
  have cargo || fail "cargo not installed"
  run  types cargo check --all-targets
  if cargo clippy --version >/dev/null 2>&1; then run lint cargo clippy --all-targets -- -D warnings
  else skip lint "clippy not installed"; fi
  run  test  cargo test
  run  build cargo build --release
fi

# --- go -----------------------------------------------------------------
if [ "$RUNNER" = none ] && [ -f go.mod ]; then
  RUNNER=go
  say "runner: go"
  have go || fail "go not installed"
  run  types go build ./...
  run  lint  go vet ./...
  run  test  go test ./...
  skip build "covered by 'go build ./...' above"
fi

# --- python -------------------------------------------------------------
if [ "$RUNNER" = none ] && { [ -f pyproject.toml ] || [ -f setup.py ] || [ -f requirements.txt ] || [ -f tox.ini ]; }; then
  RUNNER=python
  say "runner: python"
  if   have uv     && [ -f uv.lock ];       then PY="uv run"; uv sync --quiet >"$LOGDIR/install.log" 2>&1 || true
  elif have poetry && [ -f poetry.lock ];   then PY="poetry run"; poetry install --quiet >"$LOGDIR/install.log" 2>&1 || true
  else PY=""; fi
  pyrun() { if [ -n "$PY" ]; then $PY "$@"; else "$@"; fi; }
  if   ( [ -n "$PY" ] && $PY mypy --version >/dev/null 2>&1 ) || have mypy; then run types pyrun mypy .
  else skip types "no mypy"; fi
  if   ( [ -n "$PY" ] && $PY ruff --version >/dev/null 2>&1 ) || have ruff; then run lint pyrun ruff check .
  elif have flake8; then run lint pyrun flake8
  else skip lint "no ruff or flake8"; fi
  if   [ -f tox.ini ] && have tox; then run test tox
  elif ( [ -n "$PY" ] && $PY pytest --version >/dev/null 2>&1 ) || have pytest; then run test pyrun pytest -q
  else skip test "no pytest or tox"; fi
  skip build "no packaging step detected"
fi

# --- elixir -------------------------------------------------------------
if [ "$RUNNER" = none ] && [ -f mix.exs ]; then
  RUNNER=mix
  say "runner: mix"
  have mix || fail "mix not installed"
  mix deps.get >"$LOGDIR/install.log" 2>&1 || fail "mix deps.get"
  run  types mix compile --warnings-as-errors
  run  lint  mix format --check-formatted
  run  test  mix test
  skip build "covered by 'mix compile' above"
fi

# --- gradle -------------------------------------------------------------
if [ "$RUNNER" = none ] && { [ -f gradlew ] || [ -f build.gradle ] || [ -f build.gradle.kts ]; }; then
  RUNNER=gradle
  say "runner: gradle"
  G=./gradlew; [ -x "$G" ] || G=gradle
  have "${G#./}" || [ -x "$G" ] || fail "gradle not available"
  run test  "$G" test
  run build "$G" build -x test
  skip types "covered by the gradle build"
  skip lint  "covered by the gradle build"
fi

if [ "$RUNNER" = none ]; then
  say "no recognised gate runner — NO LOCAL GATES RAN. Say exactly that in the review."
  SKIPPED="${SKIPPED}all local gates: no recognised runner\n"
fi

# ── 5. push the merge commit ────────────────────────────────────────────────
git push -q origin "HEAD:$HEAD" || fail "push rejected — someone else moved the branch; re-run"
say "pushed $(git rev-parse --short HEAD)"

cd "$ROOT"
cleanup
trap 'rm -rf "$LOGDIR"' EXIT

# ── 6. NOW wait for CI, and only then report ────────────────────────────────
# The CI check MUST come after the push. Reading it before is worse than not
# reading it at all: the push above moves HEAD, so a pre-push green describes a
# commit that is no longer the tip, and the run you verified is superseded.
# Note: mergeStateStatus can read UNSTABLE while the new run has not yet
# started or finished, even if every earlier leg was green; wait for the new run.
#
# A green bar is still not evidence a gate ran: when an early step fails, every
# later step on that leg is silently skipped. So the script only prints the job
# count (and any failing jobs); the reviewer compares `gh pr checks` with the
# gates the repo is supposed to run; a green leg that skipped later steps is not green.
#
# Checks for a freshly pushed commit take a moment to register: for a couple of
# seconds `gh pr checks` reports none at all. Reading that as "this repo has no
# CI" would report LANDABLE (or merge, with LAND_MERGE=1) before CI has started.
# So wait for checks to appear before concluding there are none.
CI_UNSEEN=0
if [ "${LAND_SKIP_CI:-0}" = "1" ]; then
  skip CI "LAND_SKIP_CI=1"
else
  WAITED=0
  APPEAR=0
  if   [ -n "${CI_START_SECONDS:-}" ]; then START_GRACE=$CI_START_SECONDS
  elif [ "$CI_CONFIGURED" = 1 ];       then START_GRACE=90
  else                                      START_GRACE=10; fi
  while :; do
    CHECKS=$(gh pr checks "$PR" 2>/dev/null || true)
    if [ -z "$CHECKS" ]; then
      if [ "$APPEAR" -lt "$START_GRACE" ]; then
        [ "$APPEAR" -eq 0 ] && say "CI: no checks on the pushed commit yet — waiting up to ${START_GRACE}s for them to appear…"
        sleep 3
        APPEAR=$((APPEAR + 3))
        continue
      fi
      skip CI "no checks reported within ${START_GRACE}s"
      [ "$CI_CONFIGURED" = 1 ] && CI_UNSEEN=1
      break
    fi
    TOTAL=$(printf '%s\n' "$CHECKS" | grep -c . || true)
    # Read the STATE column (tab-separated: name, state, elapsed, url), never the
    # whole line: a check NAMED "no-fail-fast" or "pending-migrations" must not
    # read as red or pending. A cancelled job is not green either — gh reports
    # it as "cancel", and it ran nothing.
    PENDING=$(printf '%s\n' "$CHECKS" | awk -F'\t' '$2=="pending"' | grep -c . || true)
    BADCHECKS=$(printf '%s\n' "$CHECKS" | awk -F'\t' '$2=="fail" || $2=="cancel"')
    FAILING=$(printf '%s' "$BADCHECKS" | grep -c . || true)

    [ "$FAILING" -eq 0 ] || { printf '%s\n' "$BADCHECKS" | sed 's/^/      /'; fail "CI red or cancelled on the merge commit"; }

    if [ "$PENDING" -eq 0 ]; then
      say "CI: $TOTAL jobs, all green on the merge commit"
      break
    fi

    [ "$WAITED" -lt "${CI_WAIT_SECONDS:-900}" ] || fail "CI still pending after ${WAITED}s — re-run land.sh when it settles"
    [ "$WAITED" -eq 0 ] && say "CI: $PENDING of $TOTAL pending on the new commit — waiting…"
    sleep 20
    WAITED=$((WAITED + 20))
  done
fi

# ── 7. stop here. The merge is a human act. ─────────────────────────────────
#
# Every check above blocks, and all of them have now passed against the real
# post-merge tree with CI green on the merge commit. That is the reviewer's
# whole job, and it ends here.
#
# The reviewer stops before `gh pr merge`. Most repos with this workflow state
# plainly that the landing gate is the operator's step alone and that every
# merge is manual. A script that merges on the reviewer's behalf is not a faster
# reviewer; it is the check and the merge authored by the same party, which is
# exactly a guard whose evidence the guarded party can author.
#
# The capability is kept, not deleted — someone with the authority to merge can
# still ask for it explicitly — but it is opt-in, so the default cannot merge by
# omission.
if [ -n "$SKIPPED" ]; then
  printf '\n  SKIPPED (quote these in the review):\n'
  printf '%b' "$SKIPPED" | sed '/^$/d; s/^/      - /'
fi

if [ "${LAND_MERGE:-0}" = "1" ]; then
  [ "$CI_UNSEEN" = "0" ] \
    || fail "refusing to merge: this repo has CI config but no checks appeared on the pushed commit. Wait and re-run, or set LAND_SKIP_CI=1 to merge without CI."
  gh pr merge "$PR" --merge || fail "gh pr merge refused — check approvals"
  printf '\n  MERGED #%s (LAND_MERGE=1 was set explicitly)\n\n' "$PR"
  exit 0
fi

printf '\n  LANDABLE #%s — every check that exists here is green against the post-merge tree.\n' "$PR"
printf '  The merge itself is the operator'"'"'s: merge it on GitHub.\n'
printf '  (LAND_MERGE=1 re-enables merging here, for whoever has that authority.)\n\n'
