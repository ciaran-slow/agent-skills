#!/usr/bin/env bash
# lane-guard.sh <branch-name> — assert this is a clean lane before you branch.
#
# Four assertions, each is a known failure mode on a multi-agent repo:
#
#   1. PRIMARY   you are in the shared primary checkout, not your own linked
#                worktree -> your edits land in someone else's window.
#   2. DIRTY     the tree has uncommitted changes -> they are either someone
#                else's work or yours from another issue, and either way they
#                end up in your commit.
#   3. TAKEN     another worktree already has this branch checked out -> git
#                will refuse the checkout later, or you will work in the wrong
#                one.
#   4. WRONG-BASE  HEAD is neither the trunk nor already your branch -> you are
#                about to branch off another lane and carry its diff.
#
# Plus one WARNING that is not fatal but is always worth reading: the local
# trunk is behind its remote. Branching off a stale base is silent — the branch
# looks healthy and the diff carries reverts of work that already landed.
#
# The guard only ASSERTS. It never creates or moves a worktree, never fetches
# destructively, never touches your config. A failure is a signal to go and get
# a clean lane, not a thing to work around.
#
# Portable on purpose: git only. No language runtime, no project tooling.
#
# Exit: 0 pass · 1 assertion failed · 2 usage/environment error
#
# Override the trunk name with TRUNK=develop lane-guard.sh <branch>
set -uo pipefail

BRANCH=${1:-}
[ -n "$BRANCH" ] || { echo "usage: lane-guard.sh <branch-name>" >&2; exit 2; }

command -v git >/dev/null || { echo "lane-guard: needs git" >&2; exit 2; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "lane-guard: not in a git repo" >&2; exit 2; }

fail=0
ok()   { printf '  ok    %s\n' "$*"; }
bad()  { printf '  FAIL  %s\n' "$*"; fail=1; }
warn() { printf '  warn  %s\n' "$*"; }

# ── the trunk: honour $TRUNK, else the remote's default branch, else main ────
if [ -n "${TRUNK:-}" ]; then
  trunk=$TRUNK
elif trunk_ref=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null); then
  trunk=${trunk_ref#origin/}
elif git show-ref -q --verify refs/heads/main; then
  trunk=main
elif git show-ref -q --verify refs/heads/master; then
  trunk=master
else
  trunk=main
fi

head_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo DETACHED)
printf '\n── lane guard: %s (trunk: %s) ──\n' "$BRANCH" "$trunk"

# ── 1. linked worktree, not the shared primary ──────────────────────────────
# A linked worktree's .git is a FILE pointing at the primary's gitdir; the
# primary's is a directory. That is the only check that does not depend on
# naming conventions or on any particular worktree tool.
common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null || git rev-parse --git-common-dir)
this=$(git rev-parse --path-format=absolute --git-dir 2>/dev/null || git rev-parse --git-dir)
if [ "$(git rev-list --count --all 2>/dev/null || echo 0)" = "0" ]; then
  warn "empty repository — skipping worktree checks"
elif [ "$common" = "$this" ]; then
  if [ "$(git worktree list | grep -c .)" -gt 1 ]; then
    bad "you are in the PRIMARY checkout ($(git rev-parse --show-toplevel)) while linked worktrees exist."
    printf '        Other sessions share this directory. Work in your own worktree:\n'
    printf '          git worktree add ../%s -b %s %s\n' "$BRANCH" "$BRANCH" "$trunk"
  else
    warn "single checkout (no linked worktrees) — fine solo, unsafe with concurrent lanes"
  fi
else
  ok "linked worktree $(git rev-parse --show-toplevel)"
fi

# ── 2. clean tree ───────────────────────────────────────────────────────────
if [ -n "$(git status --porcelain)" ]; then
  bad "working tree is DIRTY — commit, stash or discard before branching:"
  git status --porcelain | head -20 | sed 's/^/        /'
  [ "$(git status --porcelain | grep -c .)" -gt 20 ] && printf '        …\n'
else
  ok "tree clean"
fi

# ── 3. nobody else holds this branch ────────────────────────────────────────
holder=$(git worktree list --porcelain \
  | awk -v b="refs/heads/$BRANCH" '/^worktree /{w=substr($0,10)} /^branch /{if ($2==b) print w}')
if [ -n "$holder" ] && [ "$holder" != "$(git rev-parse --show-toplevel)" ]; then
  bad "branch $BRANCH is already checked out in $holder"
elif [ -n "$holder" ]; then
  ok "you already hold $BRANCH"
else
  ok "$BRANCH is free"
fi

# ── 4. base is the trunk, or already your branch ────────────────────────────
case "$head_branch" in
  "$trunk"|"$BRANCH") ok "HEAD is $head_branch" ;;
  DETACHED)           bad "HEAD is detached — check out $trunk before branching" ;;
  *)                  bad "HEAD is $head_branch — another lane's branch. Check out $trunk first;"
                      printf '        branching here would carry %s'"'"'s diff into yours.\n' "$head_branch" ;;
esac

# ── warning: stale base ─────────────────────────────────────────────────────
if git show-ref -q --verify "refs/remotes/origin/$trunk"; then
  behind=$(git rev-list --count "$trunk..origin/$trunk" 2>/dev/null || echo 0)
  if [ "${behind:-0}" -gt 0 ]; then
    warn "local $trunk is $behind commit(s) behind origin/$trunk — 'git fetch && git merge --ff-only origin/$trunk' first."
    printf '        Branching off a stale base is silent: the diff will carry reverts of work that already landed.\n'
  else
    ok "$trunk is up to date with origin"
  fi
else
  warn "no origin/$trunk — cannot check whether your base is stale"
fi

printf '──\n'
if [ "$fail" = "0" ]; then
  printf 'lane guard PASSED — safe to: git checkout -b %s\n\n' "$BRANCH"
  exit 0
fi
printf 'lane guard FAILED — get a clean lane. Do NOT work around this.\n\n'
exit 1
