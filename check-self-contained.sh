#!/usr/bin/env bash
# check-self-contained.sh — prove this pack references nothing outside itself.
#
# Run from the pack root. Exits non-zero on any violation, so it can gate a
# commit. It is a maintenance tool for the pack and is NOT installed into a
# project: the install loop copies directories, and this file is not one.
#
# Five checks:
#   1. every /slash-skill referenced is a directory in this folder
#   2. no file points outside the folder (home dirs, absolute user paths)
#   3. no skill defers to a user-level, personal or plugin skill
#   4. every skill directory has a SKILL.md whose `name` matches the directory
#   5. every skill is reachable — referenced from a document outside its own
#      directory. Checks 1 and 5 are opposite directions: 1 catches a reference
#      to a skill that does not exist, 5 catches a skill nothing points at.
#
# Check 5 matches only BACKTICKED references (`name` or `/name`), never bare
# words. Half the skills are named after ordinary verbs — build, plan, fix,
# document, release — so a bare-word search passes on prose like "build the
# artifact" and proves nothing. A check that cannot fail is worse than no check.
#
# Portable: bash 3.2, grep, find. Nothing else.
set -uo pipefail
cd "$(dirname "$0")"

fail=0
ok()  { printf '  ok    %s\n' "$*"; }
bad() { printf '  FAIL  %s\n' "$*"; fail=1; }

# Claude Code built-ins that are not skills and are allowed to appear.
BUILTINS="clear context"

printf '\n── self-containment: %s ──\n' "$PWD"

# ── 1. referenced skills all live here ──────────────────────────────────────
printf '\n[1] referenced skills\n'
refs=$(grep -rhoE '`/[a-z][a-z-]+`' --include='*.md' . | tr -d '`/' | sort -u)
for n in $refs; do
  case " $BUILTINS " in *" $n "*) continue;; esac
  if [ -d "$n" ]; then ok "/$n"
  else bad "/$n is referenced but is not a directory in this folder"; fi
done

# ── 2. no paths outside the folder ──────────────────────────────────────────
# Excludes this script, which necessarily contains the patterns it searches for.
printf '\n[2] external paths\n'
hits=$(grep -rnE '~/|/Users/|/home/[a-z]|\$HOME' --include='*.md' --include='*.sh' --include='*.txt' . \
  | grep -v '^\./check-self-contained\.sh:' \
  | grep -v '/home/operator' || true)   # the documented synthetic placeholder
if [ -n "$hits" ]; then
  printf '%s\n' "$hits" | sed 's/^/        /'
  bad "the above point outside this folder"
else
  ok "no external path references"
fi

# ── 3. no deferral to skills that are not here ──────────────────────────────
printf '\n[3] external skill deferral\n'
defer=$(grep -rniE 'user-level skill|personal skills directory|if (this session|you) (has|have) a .*skill' \
  --include='*.md' . | grep -v '^\./README\.md:' || true)
if [ -n "$defer" ]; then
  printf '%s\n' "$defer" | sed 's/^/        /'
  bad "a skill defers to something outside this folder"
else
  ok "no skill defers outside the pack"
fi

# ── 4. skill directories are well formed ────────────────────────────────────
printf '\n[4] skill directories\n'
count=0
for d in */; do
  n=${d%/}
  if [ ! -f "$n/SKILL.md" ]; then bad "$n has no SKILL.md"; continue; fi
  fm=$(awk 'NR>1 && /^name:/{print $2; exit}' "$n/SKILL.md")
  if [ "$fm" != "$n" ]; then bad "$n/SKILL.md declares name: $fm"; continue; fi
  grep -q '^description:' "$n/SKILL.md" || { bad "$n/SKILL.md has no description"; continue; }
  count=$((count + 1))
done
ok "$count skill directories well formed"

# ── 5. every skill is reachable from outside its own directory ──────────────
# A deliberate cross-reference in this pack is always backticked: `name` or
# `/name`. Bare words are excluded on purpose — see the header.
printf '\n[5] skill reachability\n'
for d in */; do
  n=${d%/}
  [ -f "$n/SKILL.md" ] || continue
  refs=$(grep -rlE '`/?'"$n"'`' --include='*.md' . 2>/dev/null | grep -v "^\./$n/" | sed 's|^\./||')
  if [ -n "$refs" ]; then
    first=$(printf '%s\n' "$refs" | head -2 | tr '\n' ' ')
    more=$(printf '%s\n' "$refs" | grep -c .)
    ok "$n  <- $first$( [ "$more" -gt 2 ] && printf '(+%s more)' "$((more - 2))" )"
  else
    bad "$n is referenced by nothing outside its own directory — it is unreachable"
    printf '        Name it (backticked) from AGENTS.md, README.md, or the skill that hands off to it.\n'
  fi
done

printf '\n──\n'
if [ "$fail" = "0" ]; then printf 'self-contained: PASS\n\n'; exit 0; fi
printf 'self-contained: FAIL\n\n'; exit 1
