# Working agreement — the agent pipeline

**This file is the shared runbook the skills read.** Every skill says "read
`CLAUDE.md` / `AGENTS.md` first" before it acts; this is the file it means. It
describes how *the work* is done — not how one person's machine is laid out.

Everything here is prescriptive: it is the **what**. Where it says *must*, a
reviewer will hold you to it. The **why** — the failure shapes
each rule exists to prevent — is in [`AGENTS-REFERENCE.md`](AGENTS-REFERENCE.md),
which is not loaded by default. Read it when a rule looks arbitrary, or before
you argue with one.

Setup instructions live in the pack's README, not here — they matter once, and
this file is loaded every session. Personal notes go in `CLAUDE.local.md`, which
is gitignored; do not put personal content in `CLAUDE.md` or here, as both are
tracked and shared.

---

## The pipeline

Nineteen skills — eighteen in the pipeline plus one standalone utility — and one rule that makes it work: **each stage runs in a fresh
context.**

```
  research ──▶ prd-groom ──▶ issue-groom ──▶ dispatch
  (a sourced   (a blessed   (fenced issues,  (one worktree
     note)        doc)       lint-proven)      per lane)
                                                   │
       ┌───────────────────────────────────────────┘
       │   once per lane — each stage a fresh context
       ▼
     plan ──▶ build ──▶ verify
   (on the    (a commit  (different
    issue)    + report)    model)
       │
       │   when every lane is verified
       ▼
  open-wave-pr ──▶ pr-review ──▶ merge
  (one PR per       (landed, or   (the operator's
     wave)          sent back)     step, always)

  retro closes the loop — it edits skills, scripts and repo docs.
  research, adr and document are reachable from any stage: a fact nobody has,
  a decision nothing records, a document that has drifted.

  Not everything is wave-shaped. debug diagnoses before anything is designed,
  fix is the short route for a genuinely small change, refactor changes shape
  without changing behaviour, spike answers what docs cannot, upgrade moves a
  version, release cuts one. Each still ends at a verified commit.
```

| stage | skill | fires when | writes | hands to |
|---|---|---|---|---|
| find out | **`research`** | a decision turns on a fact nobody has | a committed, cited note at `research/<topic>.md` | whoever asked — usually `prd-groom` or `plan` |
| shape the work | **`prd-groom`** | a problem is worth building for | one blessed requirements doc on the trunk, plus its milestone | `issue-groom` |
| shape the backlog | **`issue-groom`** | a doc is blessed and has a Sequencing section | fenced issues, one batch per wave, fence-lint green | `dispatch` |
| run the wave | **`dispatch`** | a wave is groomed and fence-lint green | one worktree and one branch per lane | `plan`, per lane |
| design | **`plan`** | an issue is handed over to plan | a plan comment **on the issue** | `build`, on a fresh context |
| do | **`build`** | an issue carries a plan | one commit on a lane branch, pushed, plus a build report comment | `verify`, fresh context, **different model** |
| check | **`verify`** | a lane is built | a verdict and findings, posted on the issue or PR | `open-wave-pr`, or back to `build` |
| assemble | **`open-wave-pr`** | the wave's last issue is built **and verified** | one bundle PR per (milestone, wave) | `pr-review` |
| finish | **`pr-review`** | a PR needs review, or is stalled | landed (`LANDABLE`), or changes requested with verified findings | the operator — the merge |
| improve | **`retro`** | a session went wrong, or a pattern repeated | changes to skills, scripts and repo docs | this file |
| diagnose | **`debug`** | something is broken and the cause is unknown | a reproduction, a named mechanism, a regression test | `fix`, or `plan` |
| small change | **`fix`** | the change is known, contained, one commit | one commit, one issue, its own PR | `verify` |
| reshape | **`refactor`** | the shape is wrong but the behaviour is right | the same behaviour, a better shape, evidence it did not move | `fix` or `plan` |
| find out by building | **`spike`** | a question the documentation cannot answer | a committed finding; the code is deleted | `research`, then `plan` |
| move a version | **`upgrade`** | a dependency, runtime or toolchain has to move | the new version in, gates green, breakage accounted for | `fix` or `plan` |
| ship it | **`release`** | a version needs cutting | a tag, a rolled changelog, a verified artifact | the operator — publishing |
| record a decision | **`adr`** | a decision was made off the pipeline, or the log needs auditing | a numbered record in the decision log | the architecture document |
| write it down | **`document`** | the architecture document, README, a runbook or the changelog needs writing or has drifted | a committed document that is true and checkable | whoever reads it next |

**Only `prd-groom` → `open-wave-pr` is wave-shaped.** A small change goes
through `fix` — issue, paragraph plan, one commit, still verified, its own PR.
The ceremony is what gets cut there; the check never is. Without that route,
small work escapes the pipeline entirely, which is the worse outcome.

`adr` and `document` are reachable from any stage. **`plan` and `build` already
handle decision records drafted inside a plan** — `adr` covers the rest: a
decision made in conversation, a supersede, an audit, or a repo with no log.
`document` owns the architecture document that `plan`, `build`, `verify` and
`research` all read as binding, and the changelog and screenshots that `verify`
gates on.

**`dispatch` is where a wave becomes lanes**, and it is the only stage that
holds more than one issue at a time. Everything downstream of it is per-lane
until `open-wave-pr` gathers them back up.

### The handoff invariants

What the separation buys. Each can be broken on its own:

- **If it is not on the issue, it does not exist.** `plan` writes to the issue,
  not the chat. `build` reads the issue, not the conversation. `research` writes
  a committed note, and what cites it cites the note — not the memory of having
  read one.
- **Never plan and build in one context.** The builder must execute the plan
  cold; the verifier must read the plan as a contract, not as a memory.
- **Never verify your own work.** To the author, the code and the plan are the
  same thought. `build` ends by stating it is *built, not verified*.
- **`verify` runs on a different model.** `build` writes a
  `Co-Authored-By: Claude <model>` trailer so the verifier can report which. The
  *guarantee* belongs to whoever dispatches the verify pass — a model cannot
  reliably check its own identity.
- **Stopping means stop building, not go mute.** A lane held waiting on a merge
  finds out for itself (see [Landing](#landing--the-operators-step-and-nobody-elses)).

---

## This project's gates

> **FILL THIS IN when you copy this file into a repo.** Until you do, every
> skill falls back to discovery — which works, but re-derives the answer every
> session and can get it wrong.

| gate | command | notes |
|---|---|---|
| tests | | |
| types | | |
| lint | | |
| build | | |
| smoke | | does the thing still start? |

**Landing script (DO NOT RUN — see [Landing](#landing--the-operators-step-and-nobody-elses)):**

**If the table is empty, discover in this order:** the project's own words
(`CLAUDE.md`, `CONTRIBUTING.md`, `README.md`) → the manifest (`package.json` ·
`Makefile` · `justfile` · `pyproject.toml` · `Cargo.toml` · `go.mod` · `mix.exs`
· `build.gradle`) → **CI, the only definition that actually blocks a merge**
(`.github/workflows/*`, `.gitlab-ci.yml`, `Jenkinsfile`).

**Name the gates this project does not have.** A project with three has three. A
gate you invented is worse than a gate you named as missing.

**Read CI's order, not just its set.** Most runners skip every later step on a
leg once one fails, so a report claiming five green gates may have reached one.
Therefore: **a green bar is not evidence a gate ran** — check each expected job
actually executed (`gh pr checks <N>`) — and **a red leg is worth more than one
failing test**. Cite CI by job and step name, never by line number.

---

## Issues and the board

**Naming:** `<milestone> w<N>: <what becomes true>` — present tense, the **new
fact, not the activity**. Work outside a milestone programme uses
`<area>: <what becomes true>`. **Every issue carries a milestone.**

**Use the repo's own issue helper if it has one** (`scripts/issues.sh`, a
`just` recipe, a `Makefile` target) rather than raw `gh`. Project boards carry
fields that are easy to corrupt by hand, and the helper knows their shapes.

**Close an issue with a reason**, always: what fixed it (with the commit), or
what supersedes it. An issue closed silently is a fact nobody can recover.

> **A wrong pointer to a real command is worse than no pointer**, because the
> reader trusts it. If a command in this file does not do what the prose claims,
> fixing it is part of your task.

---

## Waves and the bundle unit

**The review queue is a flat per-PR toll, regardless of what is in the PR.**
Assume it dominates cycle time and that PR *size* does not predict it; measure
your own queue time before relying on that. (Full rationale in the reference.)

Two consequences, and they are the whole agreement:

1. **Bundle.** Four issues in four PRs pay the toll four times.
2. **A reviewer who cannot fix is a reviewer who stalls.**

Bundling only works if the bundle stays readable: **the PR is the unit of
queueing, the commit is the unit of review.**

A **wave** is a set of issues that can all be built at once. Wave *N+1* may
depend on wave *N*; nothing within a wave depends on anything else in it.

> **One PR = one (milestone, wave).**

- **Never bundle across waves.** If B needs A's code, they are a stack, not a
  bundle — make them the same wave, or ship in order.
- **Never bundle across a live fence.** If another lane holds a file you would
  touch, that issue belongs to a later bundle.
- **A bundle is not a grab-bag.** Unrelated code in one diff is what makes a
  large PR unreviewable — not its size.

Every issue declares the files it may touch (its **fence**). Widening one is
legitimate; record it **on the PR before making the change**, never after. Run
`fence-lint.sh <issue-numbers>` over the whole wave **before anyone is
dispatched** — a vague fence and an overlapping fence are both a rebase conflict
already scheduled.

---

## Branches, commits and PRs

**Branch:** `<milestone>-w<N>-<slug>` for a bundle, `<issue>-<slug>` for a
single issue.

**One commit per issue.** It must stand alone: message, rationale, and the whole
change for that one issue. **Match the repo's format** — read
`git log --oneline -20`. Where there is none:
`<type>(<scope>): <what becomes true>   (#<issue>)`. A commit whose subject
needs "and" is two commits.

**The PR body must carry**, per issue:

- `Closes #<n>` — one line per issue, all the same wave.
- **What is the sibling case?** — the structurally identical case the fix could
  have missed, and why it doesn't.
- **What mutation would this test survive?** — the mutation actually run, not a
  prose answer.
- Any **fence widening**, recorded before the change.
- **Which gates ran, verbatim, and which this project does not have.**

Both questions are cheap and catch most of what review catches, at authoring
time. The defect shapes behind them are in the reference.

### Opening a PR — two conditions

A PR is opened, undrafted or merged only when **both** are true:

1. **Every commit in the range has been read by an independent review pass, and
   the record of that pass is somewhere a later reader can ask.** Recorded, not
   remembered.
2. **The operator has asked for this specific PR, in this session.** "Go ahead"
   said about something else earlier is not that instruction, and a clean
   verdict is a reason to *report*, not to act.

**A green suite is not condition 1.** Every gate validates an artefact; the two
steps that produce none — running the review, asking the operator — are exactly
the two that go missing.

**Evidence you authored yourself is not evidence.** A guard whose evidence the
guarded party can author is not a guard. Write the gap into the PR body, where a
reviewer sees it, rather than recording it away.

**This section is not the enforcement, and must not be relied on as it.**
Enforcement is a hook or a person; a paragraph does not become one by being
read.

---

## Before you commit

**Run every gate in the table above — all of them, green, in one sitting, after
the last line you changed**, including after edits made to fix a gate failure. A
fix for one gate silently breaks another. No partial credit, no privileged
order.

**Mutation-test your own assertions first.** Break the thing each new assertion
claims to check and watch it go red — garble the string, flip the literal,
delete the branch. Put the source back and record the mutation. An assertion
that survives its own mutation is vacuous and does not ship.

**If you touched test-heavy code, green on a quiet machine is not enough.** Run
a few suites concurrently.

**Never background an unbounded follower.** No `tail -f` on a gate's output, no
`until` / `while !` without a deadline — `tail -f` does not exit when its target
is deleted, and a gate's output *is* a temp file. Use something bounded by
construction:

```bash
deadline=$(( $(date +%s) + 900 ))
while [ "$(date +%s)" -lt "$deadline" ]; do
  grep -q "<terminal marker>" "$logfile" && break
  sleep 15
done
```

**Nothing you commit may name a real machine or a real person's home.** Paths,
OS usernames, hostnames and session ids are all "how your tooling behaves". Use
an obviously synthetic placeholder (`/home/operator`, `HOST-REDACTED`). **A
captured fixture is not exempt — it is the main source**; see the reference for
how to sanitise one without silently disarming its test.

---

## Landing — the operator's step, and nobody else's

Most repos running this workflow have one script that is **not a check — running
it *is* the landing.** It merges into the local trunk, rebuilds, pushes that
trunk to the remote, and deletes the lane branch and worktree.

**Find it before you start.** Treat anything named `gate.sh`, `land.sh`,
`ship.sh`, `release.sh`, `make land` or `just ship` as landing until you have
read it and proved otherwise. **The trap is not the first invocation** — a bare
call usually refuses on arity; it is *supplying the arguments it asks for* that
lands the wave.

So: the operator runs it. A lane never does, and never needs to.

### A green gate on a branch whose base is not the trunk has landed nothing

Point the same machinery at an integration branch and every check passes, the
branch merges, the issues close — and the trunk never hears about it.

- **A PR's base is the trunk unless you can name the PR that will merge its
  base.** An integration branch is a stage, not a destination.
- **Close an issue against a commit on the trunk, not against a merge.**

```bash
gh pr view <pr> --json state,mergeCommit --jq '[.state, .mergeCommit.oid] | @tsv'
git fetch -q origin && git merge-base --is-ancestor <merge-sha> origin/HEAD \
  && echo "on trunk" || echo "MERGED BUT NOT ON TRUNK"
```

**"The PR says MERGED" does not answer that question. The ancestry line does.**

---

## Review

**If you are reviewing — fix what you find.** If the fix is smaller than the
comment explaining it, write the fix. The mandate is to empty the queue, not
annotate it.

- **Review commit by commit**, not as one diff.
- **Verify before you assert.** Label every finding `EXECUTED` (you ran it and
  read the exit status) or `REASONED` (argued from the code, nothing run). Never
  let the executed ones carry the reasoned ones. The strongest form is a
  **mutation**.
- **Automated review is a finding generator, not a reviewer.** A unanimous
  verdict is the tell. Nothing from a reviewer may be posted unverified.
- **Measure a PR against what its issue asked for**, not a criterion the issue
  never set.
- **Never review your own fix into the trunk.** The point is removing the
  *wait*, not the *check*.
- **Say what you did NOT run.** An unrun gate is a fact the author needs.

**If you are the author:** every finding gets an answer before the PR leaves
draft — **fixed** (name the sha) or **rebutted** with evidence. Unanswered
findings flip the default to do-not-approve.

---

## Where a decision goes

- **Decision records** (`docs/adr/`) — structure, contracts, formats, where
  authority lives. **If you cannot name a rejected alternative and say why, it is
  not a decision record** — it is a changelog entry. Append-only: a changed mind
  gets a new record, never an edit to the accepted one.
- **Design notes** (`docs/design-notes/`) — rationale for a value, formula or
  visual form. Cited from code comments.
- **Requirements docs** (`docs/prds/`) — scope and behaviour. A ruling dies with
  its document; a decision record outlives it.

**A new dependency is always an architecture decision.** It gets a record —
normally drafted in the plan — or it does not go in.

**Ruling numbers are load-bearing.** A *ruling* is a numbered decision in a
requirements document (the "ruling log"), cited by number from code. Never renumber a ruling; never reuse a
document number. Citations are read from **code**, where no compiler catches one
whose target moved.

**Laws live in tests.** A law may be restated at equal or greater strength,
**never weakened** to make a change pass.

Record rulings on the issue and fence widenings on the PR, **before** the change.

`/adr` writes, supersedes and audits decision records; `/document` maintains the
architecture document, the changelog and the rest. Neither replaces `plan`'s
duty to draft the record for a decision the plan itself makes.

---

## Standing prohibitions

| Never | Why |
|---|---|
| Plan and build in one context | the builder must execute the plan cold |
| Verify your own work | to the author, the code and the plan are one thought |
| Run the landing gate as a lane | running it *is* the landing; it is the operator's step |
| Bundle across waves, or across a live fence | a stack is not a bundle; a held file is not yours |
| Fix something you have not reproduced | a fix for an unreproducible failure is unverifiable, and it hides the recurrence |
| Fold a bug fix into a refactor | it destroys the only evidence the refactor preserved behaviour |
| Let a spike's code become the implementation | it arrives with no tests, no design and no review |
| Move a tag that has been pushed | a version is an identity; cut a new one |
| Write a fixed cap on concurrent lanes into a skill | the bound is the machine you are on today, not a constant; an inherited number throttles every other box silently |
| Squash a wave into one commit | it destroys the unit of review |
| Force-push someone else's branch | you are a guest on it |
| Fix a flake by widening a timeout | remove the race; a suite that passed quietly failed often under concurrency |
| Background an unbounded follower | `tail -f` outlives its deleted target forever |
| Trust a green bar as proof a gate ran | a failed early step silently skips the rest of the leg |
| Trust "the PR says merged" | check ancestry against the trunk |
| Review from a cached list | change-requests can land after their PRs have closed (a PR list fetched earlier can be stale) |
| Post a reviewer's finding unverified | good generators, bad judges |
| Board issues before sign-off | drafts get amended; filed issue sets do not get renumbered |
| Renumber a ruling or reuse a document number | the citations are in code and uncompiled |
| Cite a source by line number, or quote text you did not verify verbatim | numeric citations rot; paraphrasing fetch tools cannot keep a quotation's promise |
| State a version, signature or limit from recall without labelling it | the most common way a research note becomes wrong |
| Weaken a law to make a change pass | it was probably catching something real |
| Commit a real machine path, username or hostname | a tracked file describes the repo, not your laptop |

---

## How this file changes

`retro` is the stage that edits it. Its rule is narrow and deliberate:

> **The only valid output artefacts are skills, scripts and repo docs. Never
> memory.** If a learning is not worth encoding into one of those, it is not
> worth persisting.

Two corollaries the skills carry:

- **If a skill gave you a wrong command during a run, fixing that skill file is
  part of the report.** Future runs inherit whatever you leave uncorrected.
- **Skills are context an agent can ignore; anything that *must* happen belongs
  to the repo's own enforcement.** A lint in a skill is a suggestion; a lint
  committed to the repo is a gate.

When you add a rule here, put the **what** in this file and the **why** — the
rationale or the failure shape — in [`AGENTS-REFERENCE.md`](AGENTS-REFERENCE.md).
A rule without its cost gets argued with and ignored; a rule that carries its
whole story inline makes the always-loaded file too expensive to keep.
