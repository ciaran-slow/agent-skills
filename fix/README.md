# fix

You give it a small change you already understand. You get one checked commit on its own branch, with its own issue and pull request.

A pull request is a proposal to merge a branch into the trunk, the main branch. A commit is a saved snapshot of changes.

## What it does

It is the short route for small work. It skips the heavy steps. These include a requirements document (a write-up of what a feature must do) and a wave (a batch of issues done together). It keeps the steps that matter: an issue, a short plan, a test, every project check, and a review by someone else.

## When to use it

- A quick fix, a typo, a wrong constant, a missing guard, or a bug you have already diagnosed.
- Do not use it if the cause is still unknown. Use `/debug`.
- Do not use it if it needs a design (`/plan`). Do not use it if it needs an architecture decision (`/adr`), meaning a new rule, boundary or public surface.
- Do not use it if it is part of a larger body of work (`/prd-groom`).

## How it works

1. It checks the change is really small. It must fit in one commit and one area. It must add no dependency (a new outside package). It must make no architecture decision and change no stored data shape. It must already be understood.
2. If any check fails, or the change turns out to be three changes, it stops. It commits nothing and sends the work to the right skill. Three changes become three issues.
3. It creates a short issue. The title states what becomes true. The body lists what is wrong and what counts as done.
4. It writes a plan of a few sentences on the issue: which files, what change, which test proves it.
5. It builds on its own branch in a clean working folder. For a bug, it writes the test first and watches it fail.
6. It then deliberately breaks the thing the test checks. This proves the test goes red when it should. A test that stays green is useless. This deliberate break is called the mutation.
7. It runs every project check. It makes one commit, ending with a Co-Authored-By line that names the AI model that wrote it. It posts a short build report on the issue.
8. It does not review its own work. Whoever dispatches the work hands the commit to `/verify`. That runs in a new session (fresh context) on a different AI model. Every must-fix finding, meaning a problem that has to be dealt with, is answered before the pull request opens.
9. It opens a pull request for this one issue, then stops. The operator, the human in charge, does the merging.

## What you get

- An issue, a plan comment, a build report and a verdict.
- One commit and one pull request that closes the issue.
- A pull request body that carries four things. These are `Closes #n` (the issue number), the sibling case, the mutation, and the checks that ran.
- The sibling case is the nearest spot with the same shape, plus why it is fine as it is.

If you have several small fixes in the same area, group them as a wave instead of opening one pull request each.

## Before and after

- Before: `/debug`, if the cause had to be found first.
- After: `/verify` checks the commit in a separate session. The merge is left to the operator.

## Learn more

- [SKILL.md](SKILL.md)
- `AGENTS.md` (at the project root)

Unfamiliar words? See [the glossary](../GLOSSARY.md).
