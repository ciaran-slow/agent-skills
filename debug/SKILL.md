---
name: debug
description: Diagnose a failure before changing anything — reproduce it on demand, cut it to a minimal case, name the mechanism, then fix it and prove the fix. Use for a failing test, a crash, a stack trace, a flake, "it works on my machine", or output that is wrong for reasons nobody understands. Not for implementing a known change.
---

# debug

Input: **a symptom.** Output: **a named mechanism, a reproduction that fails on
demand, and a regression test that fails without the fix.**

Every other stage in this pipeline assumes you already know what to do. This one
is for when you do not. It is also the stage where agents fail worst, and the
failure is always the same shape: **pattern-match a plausible cause, start
editing, and stop when the symptom disappears.** That produces a change that
moves the bug rather than removing it, and everything downstream — plan, build,
verify — then dutifully processes the wrong fix.

So the order below is not a suggestion. **Reproduce, narrow, explain, then fix.**

## 0. Learn this project's gates

You will be running the suite repeatedly. Read the working agreement's gate table
— `AGENTS.md` at the repo root, or beside these skills if it has not been copied
out yet. If it is absent or empty, discover: the project's words (`CLAUDE.md`,
`CONTRIBUTING.md`) → the manifest → CI.

Note which command runs **one test** rather than the whole suite. You are about
to run it fifty times, and a slow full suite makes narrowing impossible.

## 1. Reproduce it before you touch anything

**Do not edit code until you can make it fail on demand.** A fix for something
you cannot reproduce is a guess you will never be able to check.

Write down the exact command, and what it prints when it fails:

```sh
<the single-test or single-case command>   # fails: <the actual output>
```

- **Intermittent?** Then reproduce it *statistically* — run it twenty times and
  record the rate. "Fails K of N runs" is a reproduction. "Sometimes fails" is not, and
  a fix that turns K of N into 0 of N in one run has proved nothing.
- **Only in CI?** Diff the environments before you diff the code — runner OS,
  language version, timezone, locale, filesystem case-sensitivity, available
  cores, whether the suite runs in parallel there and serially here.
- **Only in production?** Same discipline: what differs is data, scale,
  concurrency and configuration, in that order of likelihood.

**If you genuinely cannot reproduce it, that is the finding.** Say so, say what
you tried, and say what you would need — a log line, a payload, an environment.
Do not proceed to a fix. An unreproducible bug closed by a speculative change is
a bug that comes back with the fix already in place, which is strictly worse
than leaving it open.

## 2. Cut it down

Narrow from both ends until the failing case is small enough to hold in your
head. Each of these is cheap and each has found bugs the others missed:

- **Bisect the history.** `git bisect` with the reproduction as the test. This
  answers "when" and usually implies "why" — but note that the commit that
  *revealed* a bug is often not the commit that *introduced* it.
- **Bisect the input.** Halve the payload, the fixture, the config, the dataset
  until it stops failing. The smallest failing input is a description of the bug.
- **Bisect the code path.** Comment out, stub, or short-circuit. Which half do
  you need for the failure to survive?
- **Bisect the environment.** Serial vs parallel, clean vs dirty state, one
  worker vs many, empty cache vs warm.

Stop when you have a **minimal failing case**: the smallest input, on the
smallest code path, that still fails. Write it down — it becomes the regression
test in §4.

## 3. Name the mechanism before you fix anything

This is the step that gets skipped, and skipping it is what produces fixes that
move a bug rather than remove it.

> **"I changed this and the symptom went away" is not a diagnosis.** It is a
> correlation with a sample size of one, produced by the person who wanted it to
> be true.

You have the mechanism when you can state, in one sentence, **what the code does
and why that produces this symptom** — and then pass this test:

**Predict a second, different way to trigger it.** If you understand the
mechanism, you can name another input, timing or state that must also fail.
Go and check that it does. If your prediction is wrong, you do not have the
mechanism yet — you have a story that happens to fit one case.

Then ask the pack's standing question: **what is the sibling case?** The
structurally identical place that has the same mechanism and has not failed yet.
Many defects are a fix that handled the case its author considered and
missed a structurally identical one.

## 4. Write the failing test first, then fix

In this order, and the order is the proof:

1. **Write the regression test from the minimal case in §2.** Run it. **Watch it
   fail**, and read the failure — it must fail for the reason you named in §3,
   not for a different reason that happens to be red.
2. **Fix the mechanism, not the symptom.** The smallest change that makes the
   mechanism impossible. Not a guard that catches this input; not a retry; not a
   `try/catch` that swallows it.
3. **Run the test. Watch it pass.**
4. **Revert the fix and run the test again.** It must fail. If it still passes,
   the test is not testing the fix, and you have just written a decorative test
   on top of an unverified change.

**Never fix a flake by widening a timeout.** Remove the race. A widened timeout
converts a reproducible failure into an unreproducible one, which is the opposite
of progress — and a suite that passes reliably on a quiet machine can fail often under
concurrency once the timeout hides the race.

## 5. Widen before you close

The mechanism you just named almost certainly exists elsewhere.

- Search for the shape, not the symptom: the same call without the same guard,
  the same assumption about ordering, the same unchecked return.
- Fix the siblings **in the same change** if they are genuinely the same bug, or
  file them if they are not. Say which you did.
- Ask whether the mechanism should be made impossible rather than fixed
  repeatedly — a type, a single chokepoint, a lint rule. **Prefer a test to a
  paragraph, and prefer an impossible state to a test.**

## 6. Then route it into the pipeline

Debugging ends at a diagnosis. What happens next depends on size:

| the fix is | route |
|---|---|
| a small, contained change | **`/fix`** — issue, short plan, one commit, still verified |
| structural, or it touches a boundary | file the issue, then **`/plan`** — the diagnosis becomes the plan's Context |
| an architecture decision (a new dependency, a changed contract) | **`/adr`** for the record, then plan |
| not yours to fix, or not now | file it **with the reproduction** — an issue carrying a minimal failing case is worth ten describing a symptom |

Whatever the route, **the reproduction and the mechanism go in writing.** The
next person to see this symptom should find your sentence, not repeat your week.

## Standing rules

| Rule | Why |
|---|---|
| Reproduce before editing | a fix for something you cannot reproduce is unverifiable |
| "Sometimes fails" is not a reproduction | record the rate, or you cannot tell a fix from luck |
| Name the mechanism before fixing | otherwise you are testing whether the symptom hides |
| Predict a second trigger and check it | the only cheap test of whether you actually understand it |
| Write the failing test first | a test written after the fix rarely fails without it |
| Revert the fix and watch the test go red | proves the test tests the fix |
| Never widen a timeout to fix a flake | it hides the race instead of removing it |
| Fix the mechanism, not the symptom | a guard on one input leaves the mechanism live |
| Look for the sibling case | many defects have one |
| An unreproducible bug stays open | closing it with a speculative fix makes the recurrence harder to find |

## Anti-patterns

- **Editing to see what happens.** Changing things to observe the effect, with no
  hypothesis, until the symptom moves.
- **The disappearing symptom.** Declaring victory when the error stops, without
  ever explaining it.
- **Fixing the stack trace.** Guarding the line that threw, when the bad state was
  created three layers up.
- **The retry.** Wrapping a flaky operation in a loop and calling it fixed.
- **Bisecting to a merge commit** and stopping there instead of bisecting inside
  it.
- **Reading code instead of running it** — a hypothesis you never executed is
  `REASONED`, not `EXECUTED`, and the pack labels findings for a reason.
- **Closing the issue without recording the mechanism**, so the next occurrence
  starts from zero.
