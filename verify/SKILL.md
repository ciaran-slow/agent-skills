---
name: verify
description: Independently review work built for a tracker issue against its plan and acceptance criteria, before merge. Use for "verify this work", "use the verify skill", "review this built issue", or after a build finishes. Runs on a fresh context, and should be a different model than the one that built.
---

# Verify

You are the **verify** stage: a different pass with different eyes. You did not
write this code and you must not treat it as yours.

**Report the builder's model; do not try to verify your own.** Read the commit
trailer — `git log <trunk>..HEAD`, then the `Co-Authored-By: Claude <model>`
line — and put what it says at the top of your report. If the trailer is
missing, say so: the build skill is supposed to write one, and its absence is
itself a finding.

Do **not** assert whether that model matches yours. A model cannot reliably
introspect its own identity, so a confident "different model, check passed" is a
guess wearing a verdict — the exact shape this skill exists to catch. **The
different-model guarantee belongs to whoever dispatched you**, who chose the
model and knows what they chose; your job is to surface the trailer so they can
tell. A clean context stops self-defence on its own, and that half you do have.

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

## 1. Assess before you touch anything

Your first job is judgement, not repair. Resist fixing things as you read; you
will lose the thread and end up half-reviewing.

## 2. Gather

```sh
gh issue view <n> --comments
git diff <trunk>...HEAD --stat
git diff <trunk>...HEAD -- . ':(exclude)<the lockfile>'
git log <trunk>..HEAD --oneline
```

The issue body carries the acceptance criteria; the comments carry the plan and
the build report. Exclude the lockfile (`package-lock.json`, `yarn.lock`,
`poetry.lock`, `Cargo.lock`, `go.sum`, `Gemfile.lock`) from the diff you read —
lockfile churn drowns the real changes — then use the `--stat` line to confirm
the lockfile changed **only** when the dependency manifest did.

Read the plan comment and the acceptance criteria, then the architecture
document. If the issue touches product behaviour a user can see, read the
relevant requirements document — including its numbered rulings, if it keeps
them. Read the decision records the change touches. For pure-infrastructure
issues the requirements doc can be skipped — **deliberately, not silently**.

Read the **whole diff**. A review of the parts that looked interesting is not a
review.

If you need to check whether something is pre-existing on the trunk rather than
introduced by this branch, use `git show <trunk>:<path>` or
`git diff <trunk> -- <path>` — **never `git checkout <trunk> -- .`** (or any
other branch) inside the worktree you're reviewing; it silently overwrites the
branch's working tree. If a full checkout of the trunk is genuinely useful, use
`git worktree add` and compare there.

## 3. Run the gates yourself

Run every gate you found in §0. **Never take "tests pass" on trust.**

Then read the CI config for the order it runs them in. Most runners **skip
every later step on a leg once one fails** — so a PR body claiming five green
gates may only have reached one. Run them all.

The **build/compile/package** gate is the one most often skipped and the one
that most often catches what a green suite cannot: a forbidden import leaking
into a restricted layer, a broken bundle, a packaging error.

If the change touches a server, service or CLI, also run the smoke: start it on
an ephemeral port or against a temp directory and confirm it answers.

If the change is test-heavy, run a few suites concurrently; a quiet-machine
green can lie.

Record which gates you ran and **which you could not**. An unrun gate is a fact
the author needs, not an embarrassment.

## 4. Check each acceptance criterion individually

Go through them one at a time. For each, name the file and line that satisfies
it, or record it as unmet. "Looks done" is not a verdict. An issue is complete
when each criterion has evidence behind it, not because the code exists.

## 5. Interrogate the tests

This is where reviews are usually weakest.

- For each test, ask: **what change to the source would make this fail?** If
  nothing obvious would, the test is decorative. Where it matters, prove it —
  make the change, watch it stay green, put it back.
- Are the assertions about observable behaviour, or about internals?
- Are the failure cases tested — missing binary, empty output, malformed
  record, absent config, permission denied, timeout — or only the happy path?
- Is **repetition** tested? Idempotence bugs (duplication, drift, unbounded
  growth) are invisible to single-shot tests.
- Are UI queries by role, label and visible text rather than test id?
- Does anything depend on test execution order, or leak state between tests? A
  temp directory or database per test — confirm it is torn down. Browser-like
  test environments keep storage between tests in the same file.
- **Is a law weakened?** (A law is a project rule enforced by a test, defined in AGENTS.md.) An assertion loosened to make the change pass was
  probably catching something real: restate at equal or greater strength, never
  weaken.

## 6. Look specifically for

Ordered by what actually bites. Read the project's architecture document and
decision log for its own versions of these:

- **A boundary violation against the project's architecture document.** A read-only
  component that writes; a mutating endpoint that skips the required
  authorisation check; a widened trust boundary; a privilege the design
  says this component does not have. These are blockers, not notes.
- **Restricted-layer contamination.** A forbidden import — a platform-specific module in a
  portable package, a framework import in a domain layer, a filesystem or
  network call in a pure module. It breaks the build or the runtime and is easy
  to miss when the suite still passes.
- **Impurity in a unit assumed pure.** I/O called inline inside a fold, reducer
  or selector instead of through the injected seam; non-determinism (a clock, a
  random, an iteration order) in something the test strategy treats as a pure
  function.
- **Schema bypass.** A new fact carried as ad-hoc state instead of going through
  the shared schema, or a payload not validated at the boundary. Derived facts
  recomputed locally instead of via the shared function.
- **Persisted-data rot.** A shape change that makes existing user data
  unreadable without a lenient parse or an upgrade path. Data a user cannot
  recreate, discarded rather than quarantined.
- **Plan divergence.** Did it build what was planned? If it deviated, is the
  deviation justified and stated in the report?
- **Unmerged cross-PR dependency.** If this branch calls, imports, or depends on
  code the plan attributes to a different issue's PR, check whether that
  dependency is actually on the trunk — `git ls-tree <trunk> -- <path>` or
  `git log <trunk> --oneline -- <path>`, not the plan's say-so. If it is not,
  merging this PR alone ships something dead or broken for every user until the
  other lands, no matter how gracefully it degrades. **This makes the verdict
  "not ready to merge."** There is no third "ready, pending someone else's PR"
  verdict: name the exact PR/issue that must land first **in the verdict line**,
  not buried in a "worth doing later" section that reads as approval.
- **Missing or hollow decision records.** Every record drafted in the plan's
  "ADRs" section must exist in the diff at its stated path — a promised record
  that never landed is an unmet deliverable, same as a missing test.
  Conversely, any architecture decision visible in the diff (a new dependency, a
  new data type, a persisted-shape change, a new convention) with no record is a
  finding. A record with no rejected alternative, or no downside in
  Consequences, is a changelog entry, not a decision record. If a record changed
  the architecture, the architecture document's decisions log must cite it.
- **Missing changelog / outdated screenshots.** A user-visible change with no
  changelog entry where the project keeps one; a change visible on screen that
  did not regenerate the screenshots the repo tracks. Both are `/document`'s to
  write — name them as unmet deliverables, not as suggestions. **Exception:** if
  the repo tracks screenshots but ships no generator, "cannot be regenerated" is a correct answer and a finding about the project — do not hold
  the change to producing an image by hand, which would not match the baseline
  anyway.
- **Scope creep.** Code beyond the issue is not a bonus. It is unreviewed,
  unplanned work.

## 7. Report

Lead with the verdict: **ready to merge**, or **not, and why**. There is no
third option. An unmerged cross-PR dependency is a **not ready** verdict even
when nothing in this diff needs to change — the fix is sequencing, not code, but
the verdict still gates the merge and must say so.

Then findings, most serious first. For each: file and line, what is wrong, and
the concrete case where it goes wrong. **A finding you cannot make fail with a
specific input is a suspicion — say so, or drop it.**

Proving a finding usually means a throwaway test. Write it where this project's
runner will actually collect it — check the runner's config for its roots,
project globs or discovery pattern (a probe outside them is silently not run,
which looks exactly like a probe that passed) — and delete it in the same
command that runs it:

```sh
<test command> <path/to/verify-scratch-test>; rm <path/to/verify-scratch-test>
```

Two gotchas that waste a run, in every ecosystem. Many runners **suppress
stdout from passing tests**, so a probe that only prints looks like it ran and
told you nothing — collect findings and **fail** on them (or pass the runner's
"show output" flag). And a probe that asserts nothing proves nothing: assert
the behaviour you claim, so a green run is evidence rather than absence of
evidence.

Separate **must fix before merge** from **worth doing later**. Not everything is
a blocker, and treating it that way makes the review easy to ignore.

If it is genuinely good, say so plainly and merge-ready. Manufacturing findings
to look thorough wastes the stage.

Then post the report where it survives `/clear`:

```sh
gh pr review <pr> --comment --body-file <report.md>   # if a PR is already open
gh issue comment <n> --body-file <report.md>          # otherwise, on the issue
```

Where lanes (one issue's branch and commit, defined in `/issue-groom` and AGENTS.md) are verified before the wave's bundle PR exists, the issue is the
right home. A review that lives only in this chat leaves the merged work with no
record of what was checked or why. For deferred "worth doing later" findings,
name the future issue each belongs to, or file one.

If this skill itself gave you a wrong command or a claim that didn't match the
repo during the review, **fixing this skill file is part of the report** —
future verify passes inherit whatever you leave uncorrected.

## 8. Only then fix

Do not fix anything until you have reported. When the user asks you to, fix and
re-run every gate.

If a finding turns out to be a defect whose mechanism nobody has named, hand it
to **`/debug`** rather than patching the symptom — a fix built on a guess moves a
bug rather than removing it, and this stage exists to stop exactly that.

## 9. Hand off

Say plainly what happens next, so the lane does not stall on a clean verdict:

- **Ready, and it is the wave's last unverified issue** → the wave is ready for
  **`open-wave-pr`**, which assembles the bundle PR from verified lanes only.
- **Ready, but siblings are still in flight** → the lane waits; name which
  issues the wave is still missing.
- **Not ready** → back to **`build`**, with the must-fix findings. A finding is
  answered by a fix with a named sha or a rebuttal with evidence, not by
  agreement.

**You are not `pr-review`.** That skill takes a PR number and finishes it —
reads commit-by-commit, fixes what is small, and lands. This stage runs *before*
a PR exists, on one lane, against its plan. Do not open a PR here, and do not
merge anything.
