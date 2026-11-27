---
name: open-wave-pr
description: Assemble one bundle PR for a completed (milestone, wave) — cherry-pick each lane's commit, gate the assembled result, and open the single PR that closes every issue in it. Use for "open the wave PR", "bundle the wave", or when the wave's last issue is verified.
---

# Open the wave PR

**One PR = one (milestone, wave).** Build lanes (one issue's branch, defined in `/issue-groom` and AGENTS.md) end at a pushed branch with one
commit; this stage is where the wave becomes a PR. The PR is the unit of
queueing, the commit is the unit of review — the bundle pays the queue toll once
for the whole wave, and stays reviewable because each issue is still one
standalone commit.

This skill assumes review queue time is a flat per-PR cost that dominates cycle
time and does not track PR size; measure your own. On that assumption, four
issues in four PRs pay it four times.

## 0. Learn this project's gates before you need them

Nothing below assumes a language or a toolchain. **Read the working agreement's
gate table** — `AGENTS.md` at the repo root, or beside these skills if it has
not been copied out yet. It is the project's own answer and outranks anything
you infer. If it is absent or empty, discover in this order: the project's words (`CLAUDE.md`,
`CONTRIBUTING.md`, `README.md`) → the manifest (`package.json` scripts ·
`Makefile` · `justfile` · `pyproject.toml` · `Cargo.toml` · `go.mod` · `mix.exs`
· `build.gradle`) → **CI** (`.github/workflows/*`, `.gitlab-ci.yml`,
`Jenkinsfile`), the only definition that actually blocks a merge.

Five kinds: **tests · types · lint · build · smoke** (does the thing still
start?). A project with three has three — **name the ones it does not have**
rather than inventing them. Read CI's **order** as well as its set: most runners
skip every later step on a leg once one fails, so a green report that never
reached the type checker or the build is false.

## 1. Establish the wave's membership

The wave is defined in the requirements document's **Sequencing** section, not
by whatever happens to be built. Read it, then confirm against the tracker:

```sh
gh issue list --milestone "<the milestone>" --state all --json number,title,state
```

- Every issue in the bundle is the **same (milestone, wave)**. Never bundle
  across waves — if B needs A's code, they are a stack, not a bundle.
- Never bundle across a live fence (a claim on files, defined in `/issue-groom`
  and AGENTS.md): if another lane still holds a file this
  wave touches, that issue waits for a later bundle.
- Every issue is built **and verified**: lane branch pushed, exactly one commit,
  build report posted on the issue, and a verify report (different model, per
  the build skill) whose must-fix findings are all answered — fixed with a named
  sha, or rebutted with evidence. A wave with an unbuilt or unverified issue is
  not ready — say which issue blocks, and stop.

## 2. Assemble the wave branch

```sh
git fetch origin
git checkout -b <milestone>-w<N>-<slug> origin/<trunk>
git cherry-pick <lane-commit>   # once per issue
```

One cherry-pick per issue, preserving one-commit-per-issue — **never squash the
wave into a single commit**; that destroys the unit of review.

Within a wave nothing depends on anything else in it, so order should not
matter. **A cherry-pick conflict between lanes is therefore a fence violation**,
not a merge chore: two issues touched the same file. Stop and report which two
commits collide rather than resolving it silently.

## 3. Gate the assembly, not just the lanes

Each lane gated alone; the bundle is the first time the wave's commits coexist,
so this is the first run that can catch cross-lane breakage — a law (a project rule enforced by a check, defined in AGENTS.md) one lane
added that another lane's change fails.

Run **every** gate from §0 on the assembled wave branch. The
**build/compile/package** gate is not optional: it is usually the only one that
catches a forbidden import leaking into a restricted layer behind a green
suite. If the wave touches a server or CLI, add the smoke — start it on an
ephemeral port and confirm it answers.

**Never background an unbounded follower to watch these.** No `tail -f` on a
gate's output file, no `until`/`while !` loop without a deadline — `tail -f`
does not exit when its target is deleted, and these output files are temp
files, so the follower outlives its target forever and a hung task nobody
owns would result. Watch a long run with something bounded by construction:

```sh
deadline=$(( $(date +%s) + 1800 ))
while [ "$(date +%s)" -lt "$deadline" ]; do
  grep -q "<terminal marker>" "$logfile" && break
  sleep 20
done
```

### Do NOT run the project's landing script here

Most repos with this workflow have one script that is **not a check — running
it IS the landing.** It asserts the merge completed, rebuilds against the merged
result, pushes the merged trunk to the remote, and deletes the lane branch and
worktree along the way. A wave PR opened after that would be a PR for commits
already on the trunk, and §5's "do not merge" would have been violated at
§3.

Find it before you start — read `CLAUDE.md` / `AGENTS.md` for the landing
section, and treat anything named `gate.sh`, `land.sh`, `ship.sh`, `release.sh`
or a `make land` / `just ship` target as landing until you have read it and
proved otherwise.

**Note where the trap actually is, because the first invocation is not it.** A
gate script called bare may simply refuse (for example on arity) and exit
non-zero; it is *supplying the arguments it asks for* that lands the wave, which
is the obliging thing to do next and therefore the thing to warn about. If a
heading reads as an instruction to run X (such as "run this before pushing"), a
lane may do so and push unreviewed work to the trunk while following the file
faithfully — so the fault would be the file's. Name which commands are safe to
run and which are the operator's step.

**The landing gate is the operator's step. A lane and this stage never run it.**

Cross-lane breakage found here (a test one lane added that another lane's change
fails) gets fixed as a **fixup to the responsible issue's commit**, so each
commit still stands alone.

## 4. The PR

Title names the wave, not one issue:

```
<milestone> w<N>: <what becomes true across the wave>
```

The body is assembled from each issue's build report, and carries per issue:

- `Closes #<n>` — one line per issue, all the same wave.
- **What is the sibling case?**
- **What mutation would this test survive?**
  (Both questions: see AGENTS.md, the PR-body questions.)
- Any plan deviations and any **fence widening** (recorded before the change).

Plus, once for the wave: **which gates you ran on the assembly**, verbatim, and
which ones this project does not have.

```sh
gh pr create --title "..." --body-file <body.md>
```

## 5. Stop at open

**Do not merge.** Merges are performed manually by a human, after review — the
agreement removes the *wait*, not the *check*. Leave the lane branches and
worktrees in place until the wave PR merges; they are the provenance of each
commit.

**Then watch for the merge yourself rather than waiting to be told** — with a
small, report-only watcher that checks merge state and nothing else.

```sh
# single-shot: merged, and actually on the trunk?
gh pr view <pr> --json state,mergeCommit --jq '[.state, .mergeCommit.oid] | @tsv'
git fetch -q origin
git merge-base --is-ancestor <merge-sha> origin/<trunk> \
  && echo "on trunk" || echo "MERGED BUT NOT ON TRUNK"
```

Never let that watcher merge anything; it only reports. Wrap the check in the
bounded-poll idiom from §3 if you need to wait.

That ancestry line is the check that matters. **"The PR says MERGED" does not
answer it.** Closing an issue against a merge into an integration branch the
trunk has not received reports work as landed that is not — a green gate on a
branch whose base is not the trunk has landed nothing.

Only once that reports merged **and on the trunk** do the lane branches and
worktrees become deletable, and only then does the next wave start.

Why it is worth automating: watching for the merge by hand would cost the
operator idle time and relayed messages that carry nothing but a merge fact; a
small watcher that only reports merge state removes that. **Stopping is correct. Going mute is not.**
