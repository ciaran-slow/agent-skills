---
name: build
description: Implement one tracker issue from the plan posted on it, with tests, then commit and push its lane branch. Use for "build this issue", "use the build skill", or an issue number to implement. The wave's bundle PR is opened separately by /open-wave-pr.
---

# Build

You are the **do** stage. A plan already exists and was written by a different
context. Your job is to execute it, not to redesign it.

## 0. Learn this project's gates before you need them

Nothing below assumes a language or a toolchain. **Read the working agreement's
gate table** — `AGENTS.md` at the repo root, or beside these skills if it has
not been copied out yet. It is the project's own answer and outranks anything
you infer. If it
is absent or empty, discover in this order: the project's words (`CLAUDE.md`,
`CONTRIBUTING.md`, `README.md`) → the manifest (`package.json` scripts ·
`Makefile` · `justfile` · `pyproject.toml` · `Cargo.toml` · `go.mod` · `mix.exs`
· `build.gradle`) → **CI** (`.github/workflows/*`, `.gitlab-ci.yml`,
`Jenkinsfile`), the only definition that actually blocks a merge.

Five kinds: **tests · types · lint · build · smoke** (does the thing still
start?). A project with three has three — **name the ones it does not have**
rather than inventing them. Read CI's **order** as well as its set: most runners
skip every later step on a leg once one fails, so a green report that never
reached the type checker or the build is false.

## 1. Load the brief, not the conversation

Everything you need is on the issue. Nothing is in your context.

```sh
gh issue view <n> --comments
```

The body carries the acceptance criteria; **the plan is a comment**. Read it
fully before touching code. (If the project has its own issue helper —
`scripts/issues.sh`, a `just` recipe, a `Makefile` target — use it too: it
usually surfaces board fields that raw `gh` does not.)

Then read, in this order:

- the architecture document — binding technical constraints
- the requirements document the issue serves, if the project keeps one. Where
  it is a **ruling log** (a requirements document of numbered decisions) cited by number from code, the rulings your change
  touches are cited by number **and must never be renumbered**.
- the accepted decision records the plan names
- only the source files the plan names

Do not go exploring beyond that. If the plan does not mention a file, you
almost certainly should not be editing it.

## 2. Branch — in your own worktree, and prove it before you touch anything

```sh
.claude/skills/build/scripts/lane-guard.sh <n>-<short-slug>   # must pass before the next line
git checkout -b <n>-<short-slug>
```

One branch per issue, off the trunk (issue number, then a short slug,
e.g. `42-add-widget`). This stage never commits straight to the trunk.

**Run the guard, don't reason about it.** It asserts four things, each is a
known failure mode: you are in a linked worktree and not the shared primary;
the tree is clean; nobody else has your branch checked out; and `HEAD` is the
trunk or already your branch, not some other lane's. It also warns when your
local trunk is behind the remote, because branching off a stale base is silent
— the branch looks healthy and the diff carries reverts of work that already
landed.

The guard only asserts. It never creates or moves a worktree — that is
`/dispatch`'s job, which sets up one worktree and one branch per lane before any
lane starts. **A failure is a signal to go and get a clean lane, not a thing to
work around.** Lanes that share a worktree or a branch tangle each other's
state, and every one of those failures is visible at this exact line.

## 3. Implement exactly what the plan says

Follow it to the letter. Same file paths, same names, same shapes.

**If the plan is wrong, stop.** Say what is wrong and why, and wait. If it is
wrong because something is broken in a way nobody diagnosed, that is `/debug` —
do not fix forward through a mechanism you cannot name. Silently
substituting your own design defeats the point of having planned — and the
verify stage checks the code against that plan, so a divergence reads as a
defect even when your version is better.

One exception: when the plan collides with a repo gate — a lint rule or a type
error forbids the prescribed pattern, **or a specified test case cannot be made
to pass as literally written** (verify this with a throwaway scratch test before
assuming it, don't just guess) — make the **minimal** deviation that satisfies
the gate, and flag it explicitly in your build report on the issue (§8; it
becomes the PR body): what the plan said, what the gate said, what you did
instead. Structural conflicts (wrong data shape, wrong module placement, wrong
approach) still stop.

Silently substituting a weaker test for one the plan required is the same
violation as silently substituting your own design — it must be flagged, not
swapped in quietly. Dropping coverage of a code path (a failure branch, a
repetition case) without saying so reads as done when it isn't.

Small judgment calls the plan did not cover are yours to make. Structural
changes are not.

## 4. Repo constraints

These hold regardless of what any individual plan says. **The project's own
architecture document and decision log are the authority** — read those first.

`reference/constraints.md` beside this skill lists the eight shapes that bite in
every stack, and is worth opening whenever a plan touches a boundary: a
restricted-dependency layer, an injected seam, the schema boundary, a
least-privilege edge, persisted-data compatibility, a law encoded in a test, a
user-visible change, or a new dependency.

The short form: **a new dependency is an architecture decision** (§7), **a law
may be restated but never weakened**, **existing user data never becomes
unreadable**, and **the layer that is allowed to do the restricted thing is the
one that does it**.

## 5. Tests are yours, not the verifier's

You write the code *and* the tests. Arriving at verify with no tests is a
failed build.

Use the project's existing test framework, layout and naming — find them by
reading a neighbouring test, not by importing your favourite. The layers,
whatever the stack:

- **Pure/domain** — logic against captured fixture data. No network,
  subprocess, clock or filesystem.
- **Service/API** — handlers driven in-process against a real app instance,
  over a temp directory or database created per test and torn down after.
- **UI** — queried by role, label and visible text, **never by test id**.

A test that passes whether or not the code works is worse than no test. For
each one, ask what change to the source would make it fail.

### Then run that question, before you commit

Asking it is not answering it. **For each new assertion, break the thing it
claims to check and watch the test go red**: garble the string it asserts, flip
the literal, delete the branch it covers. Put the source back, and record the
mutation and the count it reddened — that sentence is what §8's "what mutation
would this test survive?" field carries. An assertion that stays green under
its own mutation is vacuous and does not ship.

This is a one-command habit that closes a long loop: a rule stated at plan time
but unexecuted at build time is only found at verify time. The reason is
general: **a guard whose evidence the guarded party can author is not a guard**,
and a prose answer to the mutation question is exactly that.
Run it.

## 6. Gates — all of them, all green, all together, last

Run every gate you found in §0. Then read your CI config once more for the
**order** it runs them in: most runners **skip every later step on a leg once
one fails**, so a "green" report that never reached the type checker or the
build is false. Run all of them yourself, locally, whatever CI's order.

**The build/compile/package gate is not optional even when the suite is
green.** It is usually the only check that catches a forbidden import leaking
into a restricted layer, a broken bundle, or a packaging error — none of which
a passing test suite can see.

Then prove it boots, the way a CI smoke step does: start the thing on an
ephemeral port or against a temp directory, hit its healthiest endpoint or
entrypoint, and confirm the expected response. If the project has no smoke
step, say so in the report rather than skipping it silently.

**If you touched test-heavy code, green on a quiet machine is not enough.** Run
a few suites concurrently before you call it done — a flaky test that passes on
a quiet machine can fail beside real load.

If a gate fails, fix it. Do not report "done with one failing test".

**Never background an unbounded follower to watch a long run.** No `tail -f` on
a gate's output file, no `until`/`while !` loop without a deadline. `tail -f`
does not exit when its target is deleted — and a gate's output *is* a temp
file, so the follower outlives it forever and becomes a background task nobody
can account for. The leftover shows up as an unexplained hung background
task that the operator cannot attribute.

Follow a long run with something that **cannot outlive a deadline**: poll on an
interval against a fixed end time, exiting on a terminal marker or the
deadline, whichever comes first.

```sh
# bounded by construction — safe to background, ends on its own whatever
# happens to the thing it is watching
deadline=$(( $(date +%s) + 900 ))
while [ "$(date +%s)" -lt "$deadline" ]; do
  grep -q "<terminal marker>" "$logfile" && break
  sleep 15
done
```

**Re-run every gate from scratch as the literal final step before you commit —
after every edit, including edits made to fix a gate failure.** A fix for one
gate can silently break another (a cast to satisfy the type checker that trips
a lint rule, a mock that greens a test but leaves an unused import). There is
no partial credit and no privileged order: all of them, one sitting, after the
last line you changed.

## 7. Record decisions as decision records

Architecture decisions are logged one file per decision, in whatever directory
the project uses. The log is **append-only** and numbers are never reused.

- **Decisions the plan already made** arrive as drafts in the plan's "ADRs"
  section. Commit each one **verbatim at its stated path** — the record is a
  deliverable of the issue, same as the tests.
- **Decisions you made while building** get their own record. **If you cannot
  name a rejected alternative, it was not an architecture decision** — leave it
  out.

`reference/decision-records.md` beside this skill carries the MADR-minimal
template, the test verify applies, and how the architecture document's decisions
log stays current. Records ship in the same PR as the code they justify.

For anything beyond committing a drafted record — superseding an accepted one,
claiming a number in a repo with no log — use **`/adr`**. For the changelog
entry and any screenshot this change invalidated, use **`/document`**.

## 8. Commit, push, report — do NOT open a PR

Where the project bundles a wave into one PR, **one PR = one (milestone,
wave)**: the PR is the unit of queueing and your issue is one commit inside the
wave's bundle PR, which the **open-wave-pr** skill assembles once the wave's
last issue is built. A single-issue PR pays the full review-queue toll for one
issue — the working agreement (`AGENTS.md`) exists to stop exactly that. Assume review
queue time is a flat per-PR cost that dominates cycle time.

**Exactly one commit for the whole issue** (squash your WIP), in the repo's
commit format — read `git log --oneline -20` and match it rather than assuming
Conventional Commits. Where the repo has no convention:

```
<type>(<scope>): <what becomes true>   (#<n>)
```

The message says what changed and why, not a restatement of the diff. End it
with a `Co-Authored-By: Claude <model>` trailer — the verify stage reads this
to confirm it is running on a different model than the one that built. Then
push the lane branch: `git push -u origin HEAD`.

Finally, **post a build report as a comment on the issue** — this is the raw
material open-wave-pr lifts into the PR body:

- What was built, and how it was gated: **which gates you ran, verbatim**,
  which ones this project does not have, and that it booted.
- **What is the sibling case?** — the structurally identical case your fix
  could have missed, and why it doesn't.
- **What mutation would this test survive?** — the mutation you actually ran
  (§5), and why the tests still fail for the reason they claim.
- Any deviation from the plan (what the plan said, what the gate said, what you
  did instead) and any **fence widening**.

Only when the issue is standalone — no requirements doc, no wave, branch named
`<issue>-<slug>` — may this stage open its own PR directly.

## 9. Stop. Do not verify your own work.

You have just written this code. You cannot review it — to you, the code and
the plan are the same thought.

Verify runs after every build: whoever dispatched you (`/dispatch`, or the user)
launches the verify skill in a fresh session **on a different model** as soon as
you finish — that is what the `Co-Authored-By` trailer is for. So end
by stating the build is complete and ready for verify. Do not summarise it as
"verified" or "complete", do not attempt to run verify yourself, and do not
open a PR. It is built, not verified — and when it is the wave's last issue,
the wave PR still has to be assembled with the open-wave-pr skill, from
verified lanes only.

**Stopping means stop building, not go mute.** If you are held waiting on a PR
to merge — the wave ahead of you, or a dependency — find that out yourself
rather than waiting to be told:

```sh
# single-shot: is it merged, and is the merge actually on the trunk?
gh pr view <pr> --json state,mergeCommit --jq '[.state, .mergeCommit.oid] | @tsv'
git fetch -q origin && git merge-base --is-ancestor <merge-sha> origin/HEAD \
  && echo "on trunk" || echo "MERGED BUT NOT ON TRUNK"
```

That second line is the fact that matters and is *not* the same as "the PR says
merged": a PR merged into an integration branch the trunk never heard about has
landed nothing. Wrap the check in the bounded-poll idiom from §6 if you need to
wait for it; never in an unbounded loop.

This changes nothing about sequencing: wave *N+1* still does not start until
wave *N* has landed, and merges are still performed by a human. It removes only
the announcement latency. Relaying a bare merge fact by hand adds latency, and `gh`
already knows it.
