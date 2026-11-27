# build

Give it one issue that already has a plan, and it implements the plan with tests, then commits and pushes one branch.

## What it does

Build is the "do" step. A plan was written earlier by a different session. Build carries it out without redesigning it.

It writes the code and the tests. It runs every check the project already has (these are called gates) and reports what it did on the issue.

It never reviews its own work. It does not open a pull request (a proposal to merge a branch into the trunk, the main branch) for a wave. Only a standalone issue may get its own: one with no requirements document and no wave.

## When to use it

- You have an issue number with a plan posted on it and want it implemented.
- You say "build this issue".

A wave is a batch of issues done together. The wave's single combined pull request is opened separately by `/open-wave-pr`.

## How it works

1. Find out which gates the project has: tests, types, lint, build and a smoke check that it starts. Name any it lacks.
2. Read the issue and its plan comment. Then read the architecture document, which says how the system is built today.
3. Next read the requirements document, if there is one, and the decision records the plan names. Last, read only the source files the plan names.
4. Run the guard script. A lane is one issue's own branch and working folder. The guard only checks. It never creates a worktree (a separate working copy on its own branch). That is `/dispatch`'s job.
5. The guard checks you are in your own worktree, the tree is clean, and nobody else has the branch. It also checks you are on the trunk or already on your own branch. Then create the branch.
6. Follow the plan exactly. If it is wrong, stop, say what is wrong and why, and wait. A break with an unknown cause goes to `/debug`.
7. The one narrow exception is a gate that forbids what the plan says. That means a lint rule or type error, or a specified test that cannot pass as written. Then make the smallest change that passes, and flag it. Structural conflicts still stop.
8. Keep to the repo constraints. A new dependency needs a decision record. Never weaken a test rule. Never make saved user data unreadable. Keep restricted work in the layer allowed to do it.
9. Write the tests. Then break each new test check on purpose, and confirm the test fails.
10. Run all gates together as the last step before committing, and confirm the project boots.
11. Commit the decision records the plan drafted, and write one for any decision made while building.
12. Combine the work into exactly one commit (a saved snapshot of changes). Its message ends with a trailer that names the AI model (Co-Authored-By). `/verify` reads it.
13. Push the branch, and post a build report on the issue. Then stop. Say the work is built, not verified.

## What you get

- One commit on the issue's branch, pushed.
- A build report comment on the issue. It lists the gates run and any change from the plan.
- It also names the sibling case checked. That is a near-identical case the fix might have missed.
- And it names the mutation tried. That is a deliberate break that proves the test can fail.
- Any decision records, in the same commit as the code.

## Before and after

- Before: `/dispatch` sets up the lane. Then `/plan` writes the plan. Then build runs.
- After: `/verify` runs in a fresh session on a different model. Later, `/open-wave-pr` assembles the wave's pull request from verified lanes.
- Related: `/debug` when a plan fails for an undiagnosed fault.
- Related: `/adr` for harder decision-record work, and `/document` for the changelog.

## Learn more

- [SKILL.md](SKILL.md)
- [reference/constraints.md](reference/constraints.md) and [reference/decision-records.md](reference/decision-records.md)
- `AGENTS.md` (at the project root)
- Unfamiliar words? See [the glossary](../GLOSSARY.md).
