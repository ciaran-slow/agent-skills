---
name: dispatch
description: Run a groomed wave — one issue per lane, one worktree per lane, each taken through plan, build and verify in fresh contexts, then handed to /open-wave-pr. Use for "dispatch the wave", "run wave N", "start the fleet", or a set of issue numbers to build. Refuses an ungroomed or unlinted wave; never merges.
---

# dispatch

Input: **a groomed, fence-linted wave** — a set of issue numbers that can all be
built at once. Output: **every lane built and verified**, each on its own branch,
ready for `/open-wave-pr` to bundle.

Upstream: `/issue-groom` produces the wave. Downstream: `/open-wave-pr` assembles
the PR. This stage owns the middle: turning a list of issues into a set of
finished, independently-verified lanes.

**This stage never merges, never lands, and never opens a PR.** It starts lanes,
watches them, and stops.

## 0. Refuse to dispatch a wave that is not ready

Four preconditions. Skipping any of these can cost a wave:

| precondition | how to check | if it fails |
|---|---|---|
| every issue carries a **fence** and a **milestone** | read the issue bodies | back to `/issue-groom` |
| **fence lint passes** over the whole wave | `scripts/fence-lint.sh <issues>` | regroom — a vague or overlapping fence is a rebase conflict already scheduled |
| **nothing in the wave depends on anything else in it** | read each `## Blocked by` | it is a stack, not a wave: split it, or ship in order |
| the wave's **blockers have landed** | ancestry check (§5), not "the PR says merged" | wait; wave *N+1* does not start until wave *N* is on the trunk |

**Read the lint's output, not just its exit code.** A passing lint that parsed
nothing is worse than no lint — confirm it extracted paths for every issue.

If the repo has no `fence-lint.sh`, install it from the `issue-groom` skill's
`reference/` directory first. It needs only bash, git and `gh`.

## 1. One worktree per lane, and prove it before anything starts

Lanes that share a checkout are not lanes. Each issue gets its own linked
worktree and its own branch:

```sh
git fetch origin
git worktree add ../<n>-<slug> -b <n>-<slug> origin/<trunk>
```

Then, **in that worktree**, run the guard that ships with the `build` skill
(`.claude/skills/build/scripts/lane-guard.sh <n>-<slug>`) before a single edit. It asserts you
are in a linked worktree and not the shared primary, the tree is clean, nobody
else holds the branch, and `HEAD` is the trunk — and it warns when the local
trunk is behind its remote, because branching off a stale base is silent: the
branch looks healthy and the diff carries reverts of work that already landed.

**A guard failure is a signal to get a clean lane, not a thing to work around.**
Lanes that share a worktree or a branch tangle each other's state, and every
one of those failures is visible at the moment of branching.

## 2. The per-lane sequence — three contexts, not one

Each lane runs the same three stages, and **each is a fresh context**:

```
/plan <n>     →  posts the plan as a comment on the issue
   ⟂ fresh context
/build <n>    →  reads the issue cold, commits, pushes, posts a build report
   ⟂ fresh context, different model
/verify <n>   →  reads the diff against the plan, posts a verdict
```

The separations are the point, not ceremony:

- **`plan` → `build`.** The builder must execute the plan cold. If the planner
  builds, the plan stops being a contract and becomes a memory, and nothing can
  check the code against it afterwards.
- **`build` → `verify`, on a different model.** To the author, the code and the
  plan are the same thought. A clean context stops self-defence; a different
  model has different blind spots. `build` writes a
  `Co-Authored-By: Claude <model>` trailer so the verifier can report which model
  built — **choosing a different one is your job here**, because a model cannot
  reliably check its own identity.

**Everything each stage needs is on the issue.** That is what makes the
separation affordable: the plan is a comment, the build report is a comment, the
verdict is a comment. Nothing is carried in a session.

### What actually creates a fresh context

This pack does not ship a mechanism, and does not need to — several work, and
which one you have is a property of your setup, not of the pipeline:

| mechanism | fresh context is | note |
|---|---|---|
| **a subagent per stage** | a spawned agent with its own context | simplest where the harness offers it; the parent must pass only the issue number |
| **a separate session per lane** | a new session in that lane's worktree | what a terminal multiplexer or a second window gives you |
| **`/clear` between stages** | the same session, cleared | works solo; relies on you actually clearing |
| **the operator running each stage** | a human invoking the next skill | always available, and correct |

**The test is the same whatever you use: nothing may cross the boundary except
what is written on the issue.** A "fresh context" that inherits the planner's
reasoning is not fresh — it is the same thought with a new prompt, and the plan
stops being a contract the moment the builder already knows what it says.

Two consequences worth stating, because they are what people get wrong:

- **Passing the plan text into the builder defeats the separation.** Pass the
  issue number. If the builder cannot read the plan off the issue, the plan was
  never posted properly and that is the bug to fix.
- **The different-model requirement is yours to satisfy at this boundary.**
  Whatever spawns the verify stage chooses the model; nothing downstream can
  check it, because a model cannot reliably identify itself.

## 3. Parallel is the default; sequential is a first-class fallback

A wave is *defined* as the set of issues that can all be built at once, so lanes
may run concurrently — that is the whole reason for grooming one.

**Run them sequentially instead whenever you cannot give each lane its own
worktree and its own session.** One lane at a time, `plan` → `build` → `verify`,
then the next. It is slower and it is correct. A fleet sharing a checkout is not
faster; it is one tangled branch and an afternoon of untangling.

Whatever the concurrency, **the wave's rules do not move**: no lane touches a
file outside its fence, no lane depends on a sibling, and no lane lands
anything.

### There is no fixed cap on lanes

**This pack sets no maximum number of concurrent lanes, and none may be
inherited into it.** The wave's size is set by grooming — how many issues are
genuinely independent — not by a number written down somewhere.

The real bound is the machine, and it is a property of *your* machine on *this*
day: cores, memory, and how heavy this project's gates are. If you hit it, you
will know, and the answer is to run fewer lanes right now — not to write a
constant into a skill.

If you do impose a cap, it must be:

- **measured on the machine you are on**, not carried over from another one;
- **dated and stated with the measurement** that produced it, so the next reader
  can re-derive it rather than inherit it;
- **kept out of this pack** — it belongs in that machine's own notes. A number
  that was true for one box silently throttles every other one, and nothing in a
  skill file will tell the reader it no longer applies.

## 4. What this stage does not do

- **Does not merge, land, or run the landing gate.** In most repos with this
  workflow there is a script that is not a check — running it *is* the landing.
  The landing gate is the operator's step, and nobody else's.
- **Does not open a PR per issue.** The wave lands as one PR; that is the whole
  point of grooming into waves. A single-issue PR pays the full review-queue toll
  — a flat per-PR cost, assumed to dominate cycle time — for one issue.
- **Does not widen a fence on a lane's behalf.** A lane that needs a file outside
  its fence **stops**. You either widen the fence and **record it on the PR
  before the change**, or re-scope the issue to a later wave.
- **Does not resolve a cross-lane collision by editing.** Two lanes wanting the
  same file is a grooming failure. Stop both, name the two issues, and regroom.

## 5. Watching, without leaving anything hung behind you

Watch lanes with something **bounded by construction**. Never a `tail -f` on a
lane's log and never an `until` / `while !` loop without a deadline — `tail -f`
does not exit when its target is deleted, and a log is often a temp file, so the
follower outlives it forever and becomes a background task nobody can account
for. The leftover reaches the operator as an unexplained hung
background task.

```sh
deadline=$(( $(date +%s) + 1800 ))
while [ "$(date +%s)" -lt "$deadline" ]; do
  <the check>; sleep 30
done
```

**When the wave is blocked on a merge, find out yourself rather than waiting to
be told:**

```sh
gh pr view <pr> --json state,mergeCommit --jq '[.state, .mergeCommit.oid] | @tsv'
git fetch -q origin && git merge-base --is-ancestor <merge-sha> origin/HEAD \
  && echo "on trunk" || echo "MERGED BUT NOT ON TRUNK"
```

That second line is the fact that matters. **"The PR says merged" does not
answer it** — a merge into an integration branch the trunk never heard about has
landed nothing.

Relaying a bare merge fact by hand adds latency. Stopping is correct. Going
mute is not.

## 6. When a lane stops — regroom, don't improvise

| what happened | what it means | what to do |
|---|---|---|
| lane needs a file outside its fence | the groom missed a coupling point | widen and record on the PR **before** the change, or re-scope to a later wave |
| lane discovers it depends on a sibling | it was a stack wearing a bundle's clothes | it **leaves the wave** |
| two lanes want the same file | fence overlap the lint missed | stop both, add the file to the coupling map **with a reason**, regroom |
| the plan is wrong | planning failure, not a build failure | the lane stops and says so; re-plan on a fresh context |
| verify returns must-fix findings | working as designed | back to `build` on that lane; a finding is answered by a fix with a named sha or a rebuttal with evidence |

A new shared-file discovery is added to the coupling map the same session, with
a reason. **An entry with no reason is worse than no entry.**

## 7. Hand off when — and only when — every lane is verified

The wave is ready for `/open-wave-pr` when, for **every** issue:

- the lane branch is pushed, carrying **exactly one commit**;
- a build report is posted on the issue;
- a verify verdict is posted, from a different model, with every must-fix
  finding answered.

**A wave with one unbuilt or unverified issue is not ready.** Say which issue
blocks and stop — do not bundle the rest "for now". Bundling across a partial
wave is how a PR ends up closing issues whose work is not in it.

Then hand over: `/open-wave-pr` cherry-picks each lane's commit onto a wave
branch, gates the assembled result, and opens the single PR that closes the
whole wave. Leave the lane branches and worktrees in place until that PR merges
— they are the provenance of each commit.

## Standing rules

| Rule | Why |
|---|---|
| Refuse an unlinted wave | a vague or overlapping fence is a rebase conflict already scheduled |
| One worktree per lane, guarded before the first edit | concurrent lanes sharing a checkout can leave stray branches and another session's uncommitted edits; use one worktree per lane |
| Three contexts per lane, different model for verify | the plan must stay a contract; the author cannot review themselves |
| Sequential when you cannot isolate | a fleet sharing a checkout is not faster |
| Never widen a fence silently | record it on the PR before the change |
| Never merge, land, or run the landing gate | that is the operator's step |
| Never bundle a partial wave | the PR would close issues whose work is not in it |
| Bounded watchers only | an unbounded follower outlives its target forever |
| Ancestry, not "merged" | a merge the trunk never heard about landed nothing |

## Anti-patterns

- Dispatching a wave nobody signed off, or one the lint never parsed.
- Running two lanes in one checkout because worktrees felt like overhead.
- Planning and building a lane in the same context to "save a round trip" — it
  removes the only check on the plan.
- Verifying on the same model that built, and reporting the check as passed.
- Fixing a cross-lane collision by editing the file, instead of regrooming.
- Opening a PR per issue because the wave is taking a while.
- Backgrounding a follower to watch a long run.
