---
name: fix
description: The short route for a genuinely small, already-known change — one issue, a plan in a paragraph, one commit, still verified. Use for "quick fix", "small fix", "small change", "one-liner", "just change X", a typo, a wrong constant, a missing guard, or a bug already diagnosed. Not for anything needing a requirements doc, a wave, a new dependency, or an architecture decision — and not when the cause is still unknown, which is /debug.
---

# fix

Input: **a small, known change.** Output: **one commit on one branch, on an
issue, verified, in its own PR.**

The rest of this pipeline is wave-shaped: a requirements document becomes waves,
waves become fenced issues, a wave lands as one bundled PR. That is right for a
body of planned work and absurd for a one-line change.

**This skill exists so small work has a sanctioned route, rather than escaping
the pipeline entirely.** Without one, a typo fix either drags a whole
requirements document behind it or — far more likely — gets made with no issue,
no plan, no verification and no record. The second outcome is the one the shape
of the pipeline quietly encourages, and it is the worse one.

> **What gets cut here is ceremony. What never gets cut is the check.**

## 0. Is this actually small? Be honest.

**Small is judged by the diff, not by how it feels.** Everything feels small
before you start.

It is small only if **every one** of these is true:

- it fits in **one commit** on **one branch**;
- it touches **one area** — you could write its fence in one line;
- it adds **no dependency**;
- it makes **no architecture decision** — no new contract, boundary, convention
  or public surface;
- it changes **no persisted shape** — nothing a user's existing data depends on;
- the change is **already known**. If you are still working out what is wrong,
  that is `/debug`, not this.

**If any one of those fails, stop and route it properly:**

| what it turned out to be | where it goes |
|---|---|
| the cause is not yet known | **`/debug`** |
| it needs a real design | file the issue, then **`/plan`** |
| it makes an architecture decision | **`/adr`**, then plan |
| it is part of a body of work | **`/prd-groom`** → `/issue-groom` |
| it turned out to be three changes | it is three issues |

**Discovering mid-change that it was not small is normal and is not a failure.**
Stop, commit nothing, and re-route. The failure is noticing and carrying on.

## 1. Still make an issue

A short one. It costs a minute and it is the only durable record that this
happened and why.

```sh
gh issue create --title "<area>: <what becomes true>" --body-file <body.md>
```

Title states the **new fact, not the activity** — *"the dialog keeps its
selection when the window resizes"* (an illustrative title), never *"fix resize bug"*. Body carries:

- **What is wrong**, in one or two sentences — and the reproduction if `/debug`
  produced one.
- **Definition of done** — each line a test that could fail.

Milestone it if the project uses milestones. An issue with no milestone belongs
to no programme and appears in no burndown.

## 2. Plan in a paragraph — but write it on the issue

You are not writing a plan document. You are writing three or four sentences
that say: **which files, what change, which test proves it.** Post it as a
comment on the issue.

Why bother, for something this small? Because the next two stages read the
issue, not your session — and because a change small enough to skip the writing
is small enough that the writing takes a minute. If the paragraph is turning into
sections, §0 was wrong: this is not small.

## 3. Build it

Same rules as `/build`, unchanged:

- Your **own branch**, off the trunk, in a clean worktree. Run the lane guard
  (`.claude/skills/build/scripts/lane-guard.sh <branch>`) — the failure modes it catches do not
  get smaller because the change did.
- **Write the test.** For a bug fix, write it first and watch it fail. Then fix,
  then watch it pass, then revert the fix and watch it fail again.
- **Mutation-test the assertion.** Break the thing it claims to check and watch
  it go red. An assertion that survives its own mutation is vacuous, and a
  one-line change is exactly where a decorative test slips through unnoticed.
- **Run every gate**, all of them, green, after the last line you changed. A
  one-character change can break a build.
- **One commit**, in the repo's format (`git log --oneline -20`), ending with the
  `Co-Authored-By: Claude <model>` trailer so the verifier knows what built it.

Then push and **post a short build report on the issue**: what you did, which
gates ran, what mutation the test survives, and the sibling case — the
structurally identical spot with the same shape, and why it is fine.

## 4. Verify — this is the part that never gets cut

**A fresh context, on a different model, reads the change against the issue.**

This is the whole reason the skill exists. It is tempting to skip verification
precisely when a change looks too small to be worth it, and small changes are
where unverified assumptions ride in unnoticed: the wrong constant that looks
right, the guard that inverts a condition, the "obvious" fix to a mechanism
nobody actually diagnosed.

Run `/verify` normally. Every must-fix finding gets answered — fixed with a
named sha, or rebutted with evidence — before the PR opens.

## 5. Its own PR — and know what that costs

A single-issue PR is **correct here**, and it is the one place in this pipeline
where it is.

Be aware of the price: review queue time is a flat per-PR cost,
regardless of what is in the PR — the whole wave-bundling agreement is built
on that. A one-line fix pays it in full.

That is a fine trade for something genuinely urgent or genuinely isolated. It is
a bad trade for five small changes you could have grouped. **If you have several
small fixes in the same area, they are a wave**: groom them and bundle them.

```sh
gh pr create --title "<area>: <what becomes true>" --body-file <body.md>
```

The body carries `Closes #<n>`, the sibling case, the mutation the test
survives, and which gates ran.

Then **stop at open.** Merging is the operator's step, here as everywhere.

## What you may skip, and what you may not

| skipped | kept |
|---|---|
| a requirements document | the issue |
| a wave, a fence, fence lint | the branch and the clean worktree |
| a plan document | the plan, as a paragraph, on the issue |
| a bundled PR | one commit, standing alone |
| — | **every gate** |
| — | **the test, and its mutation** |
| — | **verification by a fresh context on a different model** |
| — | **stopping before the merge** |

## Standing rules

| Rule | Why |
|---|---|
| Small is judged by the diff, not the feeling | everything feels small before you start |
| Re-route the moment it stops being small | noticing and carrying on is the actual failure |
| Still make an issue | it is the only durable record |
| The plan is a paragraph, but it is written down | the next stage reads the issue, not your session |
| Never skip verification | small changes are where unverified assumptions ride in |
| Never skip a gate | a one-character change can break a build |
| Several small fixes in one area are a wave | do not pay the queue toll five times |
| Stop at open | the merge is the operator's step |

## Anti-patterns

- **Skipping the issue** because it is "obvious" — leaving no record that anyone
  decided anything.
- **Fixing without diagnosing.** If you have not reproduced it, you are in
  `/debug`, not here.
- **The creeping fix** that quietly becomes a refactor, a rename and a dependency
  bump in one commit.
- **Self-verifying** because the change is small. To the author, the change and
  the intent are the same thought at any size.
- **A test written after the fix** that would pass without it.
- **Five separate single-issue PRs in one afternoon**, each paying the full queue
  toll.
