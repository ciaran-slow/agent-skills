# dispatch

You give it a prepared wave of issues. You get back one finished, checked branch for each issue.

A wave is a batch of issues done together. A lane is one issue's own branch and working folder (a worktree, a separate working copy on its own branch). A milestone is a named group of issues that belong together.

## What it does

It takes a wave that has already been prepared and runs each issue through planning, building and checking. Each issue gets its own lane, so the work never gets mixed up.

It starts or asks for each stage, watches the lanes, and stops when they are done. It never merges and never opens a pull request (a proposal to merge a branch into the trunk, the main branch).

## When to use it

- You want to "dispatch the wave" or "run wave N".
- You want to start work on a set of issue numbers that were prepared together.
- Do not use it on a wave that has not been prepared. It refuses those. Use `/issue-groom` first.

## How it works

1. It checks the wave is ready. Every issue needs a fence (the list of files it may touch) and a milestone. The fence check must pass. If the fence-lint script is missing, it is installed from the `/issue-groom` reference folder.
2. No issue may depend on another issue in the wave. Earlier waves must already be on the trunk.
3. It makes one worktree and one branch per issue. Before any edit it runs the guard script from the `/build` skill. That script checks the lane is clean and on its own branch.
4. If the guard fails, it stops and gets a clean lane. It never works around the failure.
5. Each lane runs three stages: `/plan`, then `/build`, then `/verify`. Each stage starts in a fresh context, so only what is written on the issue carries over.
6. The pack ships no tool for a fresh context. Use a subagent, a separate session, `/clear`, or run each stage yourself.
7. The checking stage must use a different model from the one that built the code. Choosing it is the dispatcher's job. Nothing downstream can check it, because a model cannot reliably identify itself.
8. Lanes run in parallel if each has its own folder and session. Otherwise it runs them one at a time. Checks that watch lanes have a time limit.
9. If `/verify` returns must-fix findings, the lane goes back to `/build`. Each finding is answered by a fix commit or a rebuttal. A lane that depends on a sibling leaves the wave.
10. If a lane is stuck, it stops. You then widen the fence on record, re-plan, or re-prepare the wave.

## One lane

```mermaid
flowchart TD
  A[plan] --> B[build]
  B --> C[verify]
  C -->|must-fix findings| B
  C -->|all answered| D[lane done]
  A -->|stuck| S[stop]
  B -->|stuck| S
```

## What you get

- One pushed branch per issue, each with exactly one commit.
- A build report and a check verdict posted on each issue.
- A clear note of which issue is blocking, if the wave is not ready.

It hands over only when every issue has a pushed commit and a build report. Each issue also needs a verdict from a different model with every must-fix finding answered. Lane branches and worktrees stay until the wave's pull request merges.

It sets no limit on how many lanes run at once. Your machine decides that.

## Before and after

- Before: `/issue-groom` prepares the wave.
- After: `/open-wave-pr` gathers the lanes into one pull request. Then `/pr-review` reviews it. Then the operator (the human in charge) merges.

## Learn more

- [SKILL.md](SKILL.md)
- `AGENTS.md` (at the project root)
- Unfamiliar words? See [the glossary](../GLOSSARY.md).
