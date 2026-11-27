# issue-groom

Give it one approved requirements document. It turns each wave of that document into tracker issues that can safely be built at the same time.

A requirements document says what a feature must do and why. The tracker is the project's task board. To groom means to prepare issues so they are ready to be worked.

## What it does

A wave is a batch of issues done at the same time. This skill reads the document's Sequencing section, which lays out the waves and their order. It drafts one issue per piece of work. Each issue gets a fence, the list of files it may change.

It then files the issues and runs fence lint, an automatic checker, on each wave. Nothing is filed until the operator signs off on the draft. The operator is the human in charge, who does the merging.

## When to use it

- You have an approved requirements document and want its issues on the tracker.
- You want to "groom the backlog" or "board this wave".
- A wave has stalled and needs regrooming.
- Not for running the wave. That is `/dispatch`.

## How it works

1. Read the document and list the issues that already exist for it. Old issues that overlap are moved into the new milestone or closed, with a reason.
2. Draft a table per wave: title, fence, what blocks it, which model builds it.
3. Show the table to the operator and wait for sign-off before writing anything.
4. File each issue with `gh`. Every body has a fence, a definition of done, and a "Blocked by" section. "Blocked by" lists earlier work this issue waits on, and rules about files it must not touch. A definition of done is the list of tests that show the issue is finished.
5. Run fence lint on the wave's issues. Read which paths it found, not just whether it passed.
6. Hand the wave to `/dispatch` by issue number. Dispatch gives each issue a lane, its own branch and working folder.

## Rules of the draft

- The first wave holds the keystone, the piece the rest build on.
- Wave 0 holds steps only a human can do. It gets no issue for an agent.
- An issue found to depend on a sibling issue leaves the wave.
- A new shared file found mid-way is added to the coupling list the same session, with a reason. The coupling list names files that change together.
- If the repo has no fence lint or coupling list, both are copied in from this skill's reference folder.

## What the lint checks

Fence lint runs three checks. It looks for vague fences, for fences that overlap, and for coupling points that no fence covers.

A wave must obey eight laws. Three of them the lint does not enforce, so you must check them yourself:

- The coupling-point warning cannot fire when fences are whole folders. Check those by hand.
- At most one issue per wave may add a dependency, meaning a new outside package.
- An issue that changes behaviour must fence the tests that encode the old behaviour.

## What you get

- A set of tracker issues, one batch per wave, each with a fence, blockers, a milestone and a definition of done.
- Titles written as the fact that becomes true, not as an activity.
- A wave that has passed fence lint.

If a lane later needs a file outside its fence, it stops. The operator widens the fence, noted on the pull request first. Or the operator moves the issue to a later wave.

## Before and after

- Before: `/prd-groom` writes the document this skill reads.
- After: `/dispatch` runs the wave. `/open-wave-pr` bundles it into one pull request (a proposal to merge a branch). `/pr-review` reviews that pull request.

## Learn more

- [SKILL.md](SKILL.md) has the full rules, including the eight laws a wave must obey.
- `AGENTS.md` (at the project root) is the working agreement for the whole pack.

Unfamiliar words? See [the glossary](../GLOSSARY.md).
