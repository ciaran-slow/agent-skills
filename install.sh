#!/usr/bin/env bash
# install.sh [-n] [--stage-agents] [--agents-untracked] <target-repo>
#
# Install this pack into a project and initialise it correctly:
#
#   1. copy the skill directories into <target>/.claude/skills/  (replace, not merge),
#      plus GLOSSARY.md beside them
#   2. copy AGENTS.md and AGENTS-REFERENCE.md to the repo root   (never overwrite)
#   3. add .claude/ to .git/info/exclude                          (per-clone, untracked)
#   4. report what is left for a human to decide
#
# Step 3 is the one people miss, and it is not cosmetic: without it the pack's
# own files leave the tree dirty, and .claude/skills/build/scripts/lane-guard.sh refuses every
# lane until you deal with them.
#
# It writes to .git/info/exclude, never to .gitignore. .gitignore is tracked and
# shared, so putting a personal toolkit's path in it imposes your setup on
# everyone — the same rule the pack states about tracked files describing the
# repo rather than your laptop.
#
# Idempotent: safe to re-run to update an installed copy. Re-running removes and
# replaces each skill directory, so a file deleted from the pack is deleted from
# the project too. Skills in the target that this pack does not ship are left
# alone.
#
#   -n, --dry-run       print what would happen, change nothing
#   --stage-agents      `git add` the two root docs (stages; does not commit)
#   --agents-untracked  exclude the two root docs too — the whole pack is yours
#                       alone, nothing is shared with collaborators
#   -h, --help
#
# The two root docs leave the tree dirty until you decide about them, and
# lane-guard refuses a dirty tree. Pick one: commit them (the runbook is the
# team's), or --agents-untracked (the toolkit is entirely yours). The script
# says which state you are in and will not leave you silently blocked.
#
# Portable: bash 3.2, git. Nothing else.
# Exit: 0 installed · 1 refused or a step failed · 2 usage/environment error
set -uo pipefail

DRY=0; ADD_AGENTS=0; UNTRACKED_AGENTS=0; TARGET=""
while [ $# -gt 0 ]; do
  case "$1" in
    -n|--dry-run) DRY=1 ;;
    --stage-agents) ADD_AGENTS=1 ;;
    --agents-untracked) UNTRACKED_AGENTS=1 ;;
    -h|--help) sed -n '2,/^[^#]/{/^#/p;}' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "install.sh: unknown option $1" >&2; exit 2 ;;
    *) [ -z "$TARGET" ] && TARGET=$1 || { echo "install.sh: one target only" >&2; exit 2; } ;;
  esac
  shift
done
[ -n "$TARGET" ] || { echo "usage: install.sh [-n] [--stage-agents] [--agents-untracked] <target-repo>" >&2; exit 2; }

PACK=$(cd "$(dirname "$0")" && pwd)
say()  { printf '  %s\n' "$*"; }
act()  { if [ "$DRY" = 1 ]; then printf '  would: %s\n' "$*"; else printf '  %s\n' "$*"; fi; }
warn() { printf '  warn  %s\n' "$*"; }
fail() { printf '\n  FAIL: %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null || { echo "install.sh: needs git" >&2; exit 2; }

# ── the pack must look like a pack ──────────────────────────────────────────
[ -f "$PACK/AGENTS.md" ] || fail "no AGENTS.md beside install.sh — is this the pack root?"
SKILLS=""
COUNT=0
for d in "$PACK"/*/; do
  n=$(basename "$d")
  [ -f "$d/SKILL.md" ] || continue
  SKILLS="$SKILLS $n"; COUNT=$((COUNT + 1))
done
[ "$COUNT" -gt 0 ] || fail "no skill directories found in $PACK"

# ── the target must be a git repo, and must not be the pack ─────────────────
[ -d "$TARGET" ] || fail "$TARGET is not a directory"
TARGET=$(cd "$TARGET" && pwd)
[ "$TARGET" != "$PACK" ] || fail "target is the pack itself"
ROOT=$(cd "$TARGET" && git rev-parse --show-toplevel 2>/dev/null) \
  || fail "$TARGET is not inside a git repository"
[ "$ROOT" != "$PACK" ] || fail "target resolves to the pack itself"

printf '\n── installing %s skills into %s ──\n' "$COUNT" "$ROOT"
[ "$DRY" = 1 ] && say "(dry run — nothing will be written)"

# ── 1. skills ───────────────────────────────────────────────────────────────
printf '\n[1] skills\n'
DEST="$ROOT/.claude/skills"
[ "$DRY" = 1 ] || mkdir -p "$DEST" || fail "cannot create $DEST"
replaced=0; added=0
for n in $SKILLS; do
  if [ -e "$DEST/$n" ]; then replaced=$((replaced + 1)); else added=$((added + 1)); fi
  if [ "$DRY" = 0 ]; then
    rm -rf "$DEST/$n" && cp -R "$PACK/$n" "$DEST/" || fail "copying $n"
  fi
done
act "$added added, $replaced replaced  ->  .claude/skills/"

# the skill READMEs link to ../GLOSSARY.md, so the glossary sits beside the skill folders
if [ -f "$PACK/GLOSSARY.md" ]; then
  [ "$DRY" = 0 ] && { cp "$PACK/GLOSSARY.md" "$DEST/GLOSSARY.md" || fail "copying GLOSSARY.md"; }
  act "GLOSSARY.md  ->  .claude/skills/  (the skill READMEs link to it)"
fi

# skills already there that this pack does not ship are NOT touched
foreign=""
if [ -d "$DEST" ]; then
  for d in "$DEST"/*/; do
    [ -d "$d" ] || continue
    n=$(basename "$d"); keep=0
    for s in $SKILLS; do [ "$s" = "$n" ] && keep=1; done
    [ "$keep" = 0 ] && foreign="$foreign $n"
  done
fi
if [ -n "$foreign" ]; then
  warn "left alone (not shipped by this pack):$foreign"
  warn "a same-named skill elsewhere is not consulted or merged with — decide which you want"
fi

# ── 2. the working agreement ────────────────────────────────────────────────
printf '\n[2] working agreement\n'
for f in AGENTS.md AGENTS-REFERENCE.md; do
  if [ -e "$ROOT/$f" ]; then
    if cmp -s "$PACK/$f" "$ROOT/$f"; then
      say "$f already present and identical — left as is"
    else
      warn "$f EXISTS and differs — NOT overwritten."
      warn "      diff it yourself:  diff \"$ROOT/$f\" \"$PACK/$f\""
    fi
  else
    [ "$DRY" = 0 ] && { cp "$PACK/$f" "$ROOT/$f" || fail "copying $f"; }
    act "$f -> repo root"
    [ "$ADD_AGENTS" = 1 ] && [ "$DRY" = 0 ] && ( cd "$ROOT" && git add "$f" ) && say "  staged (not committed)"
  fi
done

# ── 3. the ignore rule — the step people miss ───────────────────────────────
printf '\n[3] ignore rule\n'
EXCL="$(cd "$ROOT" && git rev-parse --git-dir)/info/exclude"
case "$EXCL" in /*) ;; *) EXCL="$ROOT/$EXCL" ;; esac
if ( cd "$ROOT" && git check-ignore -q .claude 2>/dev/null ); then
  say ".claude/ is already ignored — nothing to add"
elif grep -qxF '.claude/' "$EXCL" 2>/dev/null; then
  say ".claude/ already listed in .git/info/exclude"
else
  if [ "$DRY" = 0 ]; then
    mkdir -p "$(dirname "$EXCL")"
    printf '\n# personal agent toolkit — untracked, per-clone (added by install.sh)\n.claude/\n' >> "$EXCL" \
      || fail "cannot write $EXCL"
  fi
  act "added .claude/ to .git/info/exclude  (per-clone, untracked, not shared)"
fi
if [ "$UNTRACKED_AGENTS" = 1 ]; then
  for f in AGENTS.md AGENTS-REFERENCE.md; do
    if grep -qxF "/$f" "$EXCL" 2>/dev/null; then
      say "/$f already listed in .git/info/exclude"
    else
      [ "$DRY" = 0 ] && printf '/%s\n' "$f" >> "$EXCL"
      act "added /$f to .git/info/exclude"
    fi
  done
fi
say "note: .gitignore is never touched — it is tracked and shared"

# ── 4. what is left for a human ─────────────────────────────────────────────
printf '\n[4] left for you\n'

# check whichever AGENTS.md will actually be in play: the target's if it exists,
# otherwise the one this run is about to copy (so a dry run tells the truth).
GATEDOC="$ROOT/AGENTS.md"; [ -f "$GATEDOC" ] || GATEDOC="$PACK/AGENTS.md"
if grep -q '^| tests | |' "$GATEDOC" 2>/dev/null; then
  warn "AGENTS.md's gate table is EMPTY — fill it in. Every skill reads it first."
  printf '\n      detected in this repo (verify before pasting — a wrong gate is worse than a named-missing one):\n'
  d="$ROOT"
  if   [ -f "$d/justfile" ] || [ -f "$d/Justfile" ]; then printf '        runner: just\n'
  elif [ -f "$d/Makefile" ];        then printf '        runner: make      targets: %s\n' "$(grep -oE '^(test|lint|build|check|typecheck|fmt)[a-z-]*:' "$d/Makefile" 2>/dev/null | tr -d ':' | tr '\n' ' ')"
  elif [ -f "$d/package.json" ];    then printf '        runner: node      scripts: %s\n' "$(grep -oE '"(test|lint|build|typecheck|type-check|start)"[[:space:]]*:' "$d/package.json" 2>/dev/null | tr -d '":' | tr '\n' ' ')"
  elif [ -f "$d/Cargo.toml" ];      then printf '        runner: cargo     (test / clippy / build)\n'
  elif [ -f "$d/go.mod" ];          then printf '        runner: go        (test ./... / vet ./... / build ./...)\n'
  elif [ -f "$d/pyproject.toml" ] || [ -f "$d/tox.ini" ]; then printf '        runner: python    (pytest / ruff / mypy)\n'
  elif [ -f "$d/mix.exs" ];         then printf '        runner: mix       (test / format --check-formatted / compile)\n'
  else printf '        no runner detected — say so in the table rather than inventing one\n'; fi
  ls "$d"/.github/workflows/*.y*ml >/dev/null 2>&1 \
    && printf '        CI: %s — read the ORDER, not just the set\n' "$(ls "$d"/.github/workflows/*.y*ml | xargs -n1 basename | tr '\n' ' ')"
  printf '\n'
else
  say "gate table: already filled in"
fi

# The tree must be clean or lane-guard refuses every lane. Say exactly where
# this repo stands rather than leaving it to be discovered at the first branch.
if [ "$DRY" = 0 ] && [ -f "$ROOT/AGENTS.md" ]; then
  dirty=$( cd "$ROOT" && git status --porcelain 2>/dev/null | grep -c 'AGENTS' )
  if [ "${dirty:-0}" -gt 0 ]; then
    warn "AGENTS.md / AGENTS-REFERENCE.md are UNCOMMITTED, so the tree is dirty and"
    warn "      lane-guard will refuse every lane until you choose one:"
    warn "        (cd $ROOT && git add AGENTS.md AGENTS-REFERENCE.md && git commit -m 'docs: working agreement')"
    warn "        ...or re-run:  install.sh --agents-untracked <repo>"
  else
    say "working agreement: tracked or excluded — tree is clean, lanes can start"
  fi
fi

say "seeds are NOT installed here — the skills install them when they run:"
# .swarm/ is the directory where this pack keeps its per-repo coupling list
# (the files that must change together), seeded by /issue-groom.
[ -e "$ROOT/scripts/fence-lint.sh" ] || say "    /issue-groom  -> scripts/fence-lint.sh + .swarm/coupling.txt"
[ -d "$ROOT/docs/adr" ]   || say "    /adr          -> docs/adr/README.md"
[ -d "$ROOT/docs/prds" ]  || say "    /prd-groom    -> docs/prds/README.md"
ls "$ROOT"/docs/architecture.md "$ROOT"/ARCHITECTURE.md >/dev/null 2>&1 \
  || say "    /document     -> the architecture document (several skills read it)"

printf '\n──\n'
if [ "$DRY" = 1 ]; then printf 'dry run complete — nothing was written\n\n'; else printf 'installed\n\n'; fi
