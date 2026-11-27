---
name: refactor
description: Change the shape of code without changing what it does — pin the behaviour first, transform in steps, and treat any test that needs editing as proof behaviour moved. Use for "clean this up", "refactor", "extract", "rename", "split this file", "reduce duplication". Not for changing behaviour.
---

# refactor

Input: **code whose shape is wrong.** Output: **the same behaviour, a better
shape, and evidence that the behaviour did not move.**

Refactoring is not feature work with a different label. It has one contract that
feature work does not have, and everything below follows from it:

> **Behaviour must not change. The existing test suite is the specification.**

That makes the test suite the *evidence*, not the safety net — which is why the
rules here are stricter than `/build`'s, not looser.

## 0. Establish the gates and the baseline

Read the working agreement's gate table — `AGENTS.md` at the repo root, or beside
these skills. If it is absent or empty, discover: the project's words → the
manifest → CI.

Then **run every gate before you touch anything** and write down the result. A
suite that was already red, or a lint that already had warnings, is a baseline
you need — otherwise you will spend an hour attributing a pre-existing failure to
your change.

```sh
<every gate>   # record: pass/fail, counts, duration
```

If something is already failing, **say so and decide deliberately**: fix it first
as separate work, or note it as pre-existing and proceed. Do not fold a bug fix
into a refactor (§4).

## 1. Is the behaviour actually pinned?

The suite is your specification, so the first question is whether it specifies
anything.

**Find out what covers the code you are about to move.** Not the project's
overall coverage number — the tests that would fail if this specific code broke.
The reliable way is to break it on purpose:

```sh
# change a constant, invert a condition, delete a branch — then:
<the test command for that area>     # what went red?
```

Then one of two paths:

- **Well covered** — the tests went red, and for the right reasons. Proceed.
- **Not covered, or covered vacuously** — nothing went red, or something went red
  for an unrelated reason. **Writing the missing tests is the first half of this
  job, and it is not optional.**

### Characterisation tests, when there is no coverage

These record **what the code does now** — not what it should do. That distinction
is the whole point and it feels wrong the first time.

- If the current behaviour is odd, **encode the odd behaviour** and add a comment
  saying it looks wrong. You are pinning the present so you can move safely; you
  are not fixing it.
- If the current behaviour looks like a bug, **do not fix it here.** File it.
  Fixing it inside a refactor destroys the only evidence that the refactor was
  behaviour-preserving.
- Cover the edges you are about to disturb: empty, error, repeated calls,
  boundary values.
- **Each new test must fail if you break the thing it covers** — mutate it and
  watch it go red, like any other assertion.

Commit the characterisation tests **separately, before the refactor**, so the
diff shows the tests passing against the *old* code. That commit is what proves
they describe the original behaviour rather than the new one.

## 2. One transformation at a time

Name the transformation before you do it — extract a function, rename a symbol,
move a module, invert a dependency, collapse a duplicate, replace a conditional.
Then do **only** that one, and run the gates.

- **Gates green between every step.** Not at the end. A refactor that is red for
  a long stretch and then green cannot be bisected, and if it is subtly wrong you
  have no idea which step did it.
- **Use the tooling where it exists.** A rename or extract done by the language's
  own refactoring tool is mechanically safe in a way a hand-edit is not.
- **Commit each step**, or at least be able to. If you cannot describe the commit
  in one clause without "and", it is two transformations.

## 3. If a test needs changing, stop

**This is the rule that makes a refactor a refactor.**

A test failing means one of exactly two things:

1. **You changed behaviour.** Revert the step. That is not a refactor, and if the
   change is wanted it belongs in `/plan` and `/build` where it will be reviewed
   as a behaviour change.
2. **The test was asserting an implementation detail** — a private function name,
   a call count, an internal structure — rather than behaviour. This one is
   legitimate, and it is also the excuse every unwanted behaviour change hides
   behind, so it carries a burden of proof:
   - state, in the commit or the report, **exactly which detail it was asserting**
     and why that detail is not behaviour;
   - **replace it**, do not delete it — the behaviour it was gesturing at still
     needs covering, asserted at the observable level;
   - **never weaken it.** A law may be restated at equal or greater strength,
     never loosened to make a change pass. An assertion relaxed to get green was
     probably catching something real.

**Deleting a failing test to make a refactor pass is the single worst thing you
can do in this skill**, because it removes the evidence and the safety in one
move, and the diff makes it look like tidying.

## 4. One kind of change per change

A refactor that also fixes a bug is **two changes wearing one commit**, and it
destroys the argument for both: you can no longer claim the behaviour did not
move, and the fix arrives unreviewed as a behaviour change nobody was told about.

Same for: a refactor that adds a feature, upgrades a dependency, or "while I was
in there" tidying an unrelated file. Split them. Do the refactor, land it, then
do the other thing.

**Scope creep is the default failure mode here** — more than in any other stage,
because the code is right in front of you and it is all slightly wrong.

## 5. Prove the behaviour did not move

The evidence is **the tests you did not touch**.

Report, explicitly:

- every gate green, and the counts **matching the §0 baseline** — a test count
  that dropped is a test that vanished;
- **which tests you changed and why** — ideally none. Each one is a claim under
  §3's burden of proof;
- **what you deliberately did not do** — the bug you found and filed instead of
  fixing, the adjacent mess you left alone;
- if the project has performance-sensitive paths and you touched one, that you
  checked it.

**A refactor with no report reads as a behaviour change nobody reviewed.**

## 6. Route it

| the refactor is | route |
|---|---|
| small and contained | **`/fix`** — issue, paragraph plan, one commit, verified |
| substantial, or it moves a boundary | file the issue, then **`/plan`** |
| it changes a contract, a layer or a convention | that is an architecture decision — **`/adr`** first |
| it is a repo-wide sweep (a rename, an adoption) | groom it as a wave, and **sweeps go last** — a sweep that runs early re-lays ground the other waves are about to dig |

Verification is unchanged: a fresh context on a different model, reading the diff
against the claim that behaviour did not change.

## Standing rules

| Rule | Why |
|---|---|
| Record the gate baseline first | otherwise you attribute a pre-existing failure to yourself |
| Prove the code is covered by breaking it | a coverage number is not evidence |
| Write characterisation tests before touching anything | and commit them separately, against the old code |
| Record what it does, not what it should | pinning the present is the job; fixing is a different change |
| One transformation at a time, gates green between each | a long red stretch cannot be bisected |
| A failing test means you changed behaviour | until proven it asserted an implementation detail |
| Replace a bad test, never delete it | deletion removes the evidence and the safety together |
| Never weaken an assertion to get green | restate at equal or greater strength, or not at all |
| Never fold a bug fix into a refactor | it destroys the behaviour-preserving claim |
| Test counts must match the baseline | a dropped count is a vanished test |

## Anti-patterns

- **The refactor that fixes a bug**, so nobody can tell which change did what.
- **Deleting the failing test** and calling the refactor green.
- **Loosening an assertion** — `toEqual` to `toBeTruthy`, an exact string to a
  substring — to make a step pass.
- **The big-bang rewrite**: a long stretch red, one enormous commit, no way to
  bisect and no way to review.
- **"While I was in there"** — three unrelated improvements riding along.
- **Refactoring untested code without pinning it first**, then declaring the
  suite green as if that meant something.
- **Fixing the odd behaviour you found** while characterising, instead of filing
  it.
