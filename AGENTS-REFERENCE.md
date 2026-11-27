# Working agreement — the reference

**Why each rule in [`AGENTS.md`](AGENTS.md) exists.** This file is not loaded by
default and must not be `@`-imported: the split exists so the long-form material
costs nothing until something asks for it.

Read it when a rule looks arbitrary, when you are about to argue with one, or
when you are adding one — a rule without its cost gets argued with and ignored.

**Entries describe failure shapes, not particular projects.** Measure your own
numbers before leaning on any claim about size or time. When you add an entry,
keep the shape: **what goes wrong, why it happens, what to run instead.**

---

## The queue toll — why bundling is the whole agreement

The premise of the agreement is a claim about where PR time goes:

- Assume most of a PR's cycle time is **waiting for the first review**; measure
  your own before relying on it.
- Assume that once a reviewer looks, the work lands comparatively quickly.
- Most PRs close exactly one issue, so a per-issue PR pays the toll once per
  issue.

Review queue time tends to dominate cycle time and does not track PR size: a
small PR can wait far longer than a large one that happens to be picked up
immediately. PR *size* therefore cannot predict cycle time — the dominant term
is per-PR, not per-line.

On that premise, **the cost is the looking.** Hence both
halves of the agreement: bundle by wave so the toll is paid once, and give the
reviewer a fix mandate so a look ends in a landing rather than a round trip.

> **If the fix is smaller than the comment explaining it, write the fix.**

---

## The two PR-body questions — the defect shapes behind them

### "What is the sibling case?"

Many defects found in review are **a fix that correctly handles the
case its author considered and misses a structurally identical sibling**:

- an error path that closes a handle beside one that does not;
- a guarded error report beside an unguarded one a screen away.

The question costs a sentence at authoring time and catches the whole class.

### "What mutation would this test survive?"

The second-worst defect shape is **a test that cannot fail for the reason it
claims**:

- boundary assertions on either side of a constant that pass at any value of
  that constant;
- a test passing a parameter explicitly, so it never exercised the default it
  existed to protect;
- `expect(actual).not.toBe(unrelated)` — a weak assertion: the evidence string
  can be replaced with garbage while the test stays green.

Assert a specific derived value, never non-emptiness or mere difference from
something unrelated. A rule stated at plan time and left unexecuted at build time
surfaces only at verify time, when fixing it is most expensive; the specific
assertion is the executed form of the rule.

**A prose answer to the mutation question is not an answer.** Run the mutation:
break the thing, watch the test go red, put the source back, record what
reddened. The reason is the same one that governs PR conditions below — a guard
whose evidence the guarded party can author is not a guard.

---

## "Evidence you authored yourself is not evidence"

Layers that all derive from one recorded signal are one check, not several. If a
single recorded flag (say, one meaning "reviewed") feeds every downstream layer,
they all report the same result, and they look independent while sharing a
single source.

The general form: every gate a repository ships validates an **artefact** — a
tree, a diff, a suite result. The two steps that produce no artefact are
*running an independent review* and *asking the operator*, and those are exactly
the two that go missing. So nothing you can run yourself is evidence that either
happened, and a gate's own green is not the gap it leaves.

The honest move is to write the gap into the PR body, where a reviewer sees it,
rather than to record it away.

**And the paragraph is not the enforcement.** A rule written in a runbook does
not stop a PR from being opened against it. Enforcement is a hook or a person. A
fresh clone has the runbook and a reviewer, and nothing else.

### The related failure: a condition nobody can satisfy

A verification step that depends on a command or script only one person has is
not a team gate. If a condition is stated as a **command** that only one
person's machine can run, it is unsatisfiable as written for everyone else.

A shared runbook demanding a command its reader cannot obtain is the runbook
inverted. **State what must be true; leave how any one operator's tooling
establishes it with that tooling.**

---

## Landing — why the merge is the operator's step, and nobody else's

A landing script that merges and then pushes should run a series of checks —
rebase, ancestry, fences, suite, typecheck and others — every one exiting
non-zero on failure, and then, once green, merge the branch into the local
trunk, rebuild against the merged result, and push that trunk to the remote.

Exactly one step should be deliberately non-fatal: **the final push**. That
matters because *what* a failure holds moves with the merge. A check failing
**before** the merge holds the merge — nothing landed, the lane still has the
work. A check running **after** it holds only the *push* — the trunk already
carries the merge and the lane's branch and worktree are already gone, so
recovery is to fix forward, never to go back to the lane. The push alone may
fail loudly and let the landing stand, because an offline operator must still be
able to land.

**Do not read that exemption as license to treat the rest of the gate as
advisory.** It belongs to the push, and only the push.

The reviewer stops before the merge. The merge and push are the operator's step.

### A lane that follows a "run this before pushing" heading

A lane that reads a heading like *"the thing you run before pushing"* may do
exactly what it says: run the command, supply the arguments it asks for, and
push. If that command is the landing script, running it lands the work without
review. A lane following the file's own wording is not being careless; if the
file misleads it, the file must name which commands are safe to run and which
are the operator's.

The trap is not the bare command: called without arguments, a landing script
would usually refuse and exit non-zero. The risk is *supplying the arguments it
asks for*, because that is the obliging next step. That is why the rule is "find
the landing script and do not run it", not "be careful with it".

---

## "A green gate on a branch whose base is not the trunk has landed nothing"

Merging into an integration branch that the trunk has not received lands
nothing. PRs whose base is an integration branch with no PR of its own can be
built, reviewed and merged cleanly while the commits sit off the trunk as the
trunk moves on.

**Nothing is mis-recorded and nothing is lost.** The work reads as done while
none of it is on the trunk. Every check passes against an integration branch.
The branch merges. A green gate on such a branch proves nothing about the
trunk. Issues must not be closed against such merges — a comment saying the work
landed in a merged PR is accurate about the PR and false about the trunk. Only
the ancestry check answers the question.

Recovery is to re-land onto the trunk (for example by cherry-picking the commits
onto the current trunk), but every stretch of review-queue time spent on the wrong
base is paid for nothing.

---

## Automated review is a finding generator, not a reviewer

When several reviewers unanimously request changes, re-verify each finding by
running it; findings can rest on wrong inputs. Unanimity under a refute-first
mandate can collapse to a split on verification.

Typical collapses of "blocking" findings:

- a count computed from the wrong inputs against a test that used different
  ones — an arithmetic slip, and the defect does not exist;
- a PR held to a criterion the issue never set, which makes it the groomer's
  fault, not the author's.

**A unanimous verdict is the tell.** A reviewer under a refute-first mandate
tends to produce a finding rather than return nothing. Good generators, bad judges —
so nothing from an automated reviewer may be posted unverified, and every posted
finding is labelled `EXECUTED` or `REASONED`.

---

## Concurrency: why a quiet-machine green is not a green

A suite that passes on a quiet machine can fail under concurrent load, and a
suite that passes repeatedly when quiet can still fail occasionally beside real
load.

So run the suite a few times concurrently with bounded workers — each run's
worker pool bounded, so the probe measures the suite and not the scheduler — and
then run timing-sensitive tests alone, serially, once: the only condition under
which a wall-clock assertion means anything.

Two consequences for a lane:

- **If you touched test-heavy code, run a few suites concurrently before you
  call it done.**
- **Never fix a flake by widening a timeout.** Remove the race. A widened
  timeout converts a reproducible failure into an unreproducible one.

Derive a timing set by a marker or a filename pattern, never by a hand-listed
set of files, and **fail loudly when the pattern matches zero files** — the
failure it exists to prevent is a renamed timing test dropping out of the serial
pass and running under load with nothing going red.

---

## Unbounded followers: the background task nobody can account for

`tail -f` does not exit when its target is deleted. A gate's output **is** a temp
file, so a follower started to watch a long run outlives its target forever.

An orphaned follower looks to the operator like a hung background task, and the
cause lies in the lane's own improvised idiom, not in anything wrong with the
repo.

Follow a long run with something that **cannot outlive a deadline**: poll on an
interval against a fixed end time, exiting on a terminal marker or the deadline,
whichever comes first.

---

## Sanitising a captured fixture without disarming its test

Verification-by-capture (generating a test fixture by capturing real tool output) emits your paths by construction, so a capture is not
exempt from the no-real-machines rule — it is the main source. Substitute
**after** the capture and **before** the commit, move the test's expected values
in the same edit, and re-run the suite to prove the fixture still exercises what
it claims. A capture whose test still expects the old bytes has stopped being
evidence.

Two failure shapes to know:

- **A path and its encoding are one edit.** `/home/operator/repo` and its
  slugged form `-home-operator-repo` are the same fact written twice; changing
  one leaves a test that passes while no longer testing the encoding.
  **Re-derive the second rather than retyping it.**
- **A guard scoped by a naming convention misses files that do not follow it.**
  A check that matches a filename prefix never sees fixtures named any other way,
  and asserts — truthfully and uselessly — that no fixture carries a home path. **Scope a guard by what a file *is*, not by what it is called.**

---

## Citing CI, and why line numbers rot

**Cite CI by job and step name, never by line number.** A line-number citation
rots two ways: it drifts off its target, or it is wrong and then **drifts back
into correctness** when an unrelated PR moves the file — the worse failure,
because spot-checking it says "fine".

The same holds for a coupling map: a registry entry pinned to a number, for a
file that moves, rots by construction.

Read a step's own `if:` condition before concluding it did or did not run. A
step gated on `!cancelled()` still leaves evidence behind a failed run; a step
set to `always()` can report green after an earlier step failed, having verified
nothing.

### The stale figure under an instruction not to check it

A runbook that states a CI duration goes stale as CI changes, and if the next
sentence tells the reader not to go and look, nothing corrects it. That is the
line-number failure in its most expensive form: **a wrong number under an
instruction not to check it.**

A stated figure must carry the command that re-derives it.

---

## "A wrong pointer to a real command is worse than no pointer"

Two shapes, same cause:

- **A check that does not read the thing it claims to check.** If a runbook says
  a check finds issues with no milestone, but the script actually compares
  something else (board membership, say) and never reads the milestone, then
  running the named check answers a different question and prints a success
  message. The rule reads as enforced while nothing enforces it, and the gap goes
  unnoticed.
- **A pointer that does not resolve from where the reader stands.** A skill that
  says to run `scripts/land.sh <N>` resolves from the repo root to nothing if the
  script lives beside the skill. A pointer to a command must resolve from the
  reader's working directory.

The reader trusts the pointer, so a wrong one is worse than an absent one. If a
command in the runbook does not do what the prose claims, fixing it is part of
whatever task found it.

---

## Fences: the three failure shapes the lint checks

- **VAGUE** — a fence that delegates its boundary to the worker ("touch the
  minimum shared surface", "if needed"). The worker edits a shared file nobody
  fenced, and the landing gate rejects work that was actually correct. **Hard
  fail.**
- **OVERLAP** — two issues claiming the same path. A rebase conflict already
  scheduled. **Hard fail.**
- **GAP** — a known coupling point no fence owns. **Warn**, because whether any
  issue in this wave can reach it is a judgement call.

Two more shapes appear once the lint exists:

- **A passing lint that parsed nothing is worse than no lint.** A lint that
  parses an empty section as passing hides missing fences — for example when a
  heading form it does not recognise yields zero extracted paths. Test parsers
  against the empty and malformed forms, hard-fail on "no paths extracted", and
  confirm yours does by reading its output, not its exit code.
- **Prohibitions are not claims.** A fence line reading "do NOT touch `x/`" is
  parsed as *claiming* `x/` and reports a phantom overlap with the lane that
  really owns it, unless the lint drops exclusion lines. The grooming rule is
  that prohibitions belong under `## Blocked by`.

**At most one dependency-adding issue per wave.** Two lanes touching the
lockfile collide at landing even with perfectly disjoint fences.

**Behaviour-changing issues fence the tests that encode the old behaviour, up
front.** Grep the suite for the old constant, copy string or count and fence
those files with a "minimal reconciliation only" note. Otherwise the gate holds
the wave on tests that encode the old behaviour.

---

## Worktree discipline

Concurrent lanes sharing a primary checkout can drift: stray branches pile up, a
primary worktree ends up holding another session's uncommitted edit, and the
untangling it can stall every lane. Hence one worktree per lane and a
lane guard.

Each of those failures is visible at the moment of branching, which is what
`lane-guard.sh` asserts: you are in a linked worktree and not the shared
primary · the tree is clean · nobody else has your branch checked out · `HEAD`
is the trunk or already your branch.

Plus one warning that is not fatal and is always worth reading: **the local
trunk is behind its remote.** Branching off a stale base is silent — the branch
looks healthy and the diff carries reverts of work that already landed.

**A guard failure is a signal to go and get a clean lane, not a thing to work
around.**

---

## Ruling numbers, and why they are never reused

Citations to rulings (numbered decisions in a requirements document) spread across doc comments and test names, in a form like
`prd-NN ruling N` (a placeholder format), and the count only grows. A comment
citing a ruling by number has **no compiler** to catch it if that ruling moves
or changes meaning, so the citations become load-bearing; compile them into the
document that defines the rulings.

Everything else about the format follows from making those citations safe
forever. A number with no document at all may still be cited as live territory:
**a gap is permanent; a number is an identity, not a slot.**

### And a document not on the trunk does not exist

A document finished on a side branch can be reported as never written by
anything that searches only the trunk — the spec is real and invisible.

The same blindness bites on the numbering side, where it is worse: numbering
from a checkout one merge behind the trunk can offer a "next" number that
already exists. On the reading side it hides a spec; on the numbering side it
**mints a collision**. Count on the trunk, the completed-documents directory
(where finished requirements documents are filed) included.

---

## Reviewing from stale data

A PR list fetched earlier can be stale, and change-requests posted from it can
land on PRs that have already closed. Re-check state before posting.

Anything you cached is already stale. Refuse immediately if `state` is not
`OPEN`, and work out who the PR is actually waiting on from live data — compare
the last commit's date with the last review's:

- **last commit newer than last review** → the author responded and nobody has
  looked. Pure queue; highest value.
- **last review newer than last commit** → changes were requested and the author
  has not responded. Under the fix mandate this is where you *make the fix*. An
  author with several open changes-requested PRs cannot answer every thread
  quickly, and all of them sit until someone helps.

---

## Reporting a check without honouring it

A check that reports without blocking is a shape to avoid — for example a gate
that prints `RED` and merges anyway.

This is why every check in `land.sh` exits non-zero, why the `LANDABLE` verdict
sits behind all of them, and why the merge itself is opt-in behind
`LAND_MERGE=1` rather than the default. A script that merges on the reviewer's
behalf is not a faster reviewer; it is the check and the merge authored by the
same party.

---

## Stopping without going mute

Relaying merge facts by hand costs the operator idle time: messages that carry
nothing but a merge fact, and lanes that unblock only when the operator reads
down a list.

`gh` already knows.

Stopping is correct: wave *N+1* does not start until wave *N* has landed, and
merges are performed by a human. What is not correct is going mute — a held lane
checks for itself, with a bounded, report-only merge watcher that never learns
how to merge anything.
