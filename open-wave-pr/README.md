# open-wave-pr

Give it a finished wave of verified issues. It opens one pull request that closes all of them.

A pull request (PR) proposes merging a branch into the trunk, the main branch. Others review it first.

## What it does

A wave is a batch of issues done at the same time. Each issue was built in its own lane, a separate branch and working folder. Each lane ended with one commit, a saved snapshot of changes.

This skill gathers those commits onto one new branch. It runs the project's checks on the combined result and opens a single pull request. It stops there. It never merges.

## When to use it

- The last issue of a wave has been verified.
- You want to "open the wave PR" or "bundle the wave".

## How it works

1. Find the project's gates (its test, lint, build and similar checks). Use the working agreement (the pack's AGENTS.md file) first. Otherwise use the repo's own files and CI, the automatic checks on the project's server.
2. Confirm which issues belong to the wave. The requirements document's Sequencing section decides this, not whatever happens to be built.
3. Check that each issue is built and verified. Verified means a different AI model, in a fresh session, reviewed it. Every serious finding, meaning a problem the reviewer said must be fixed, must be answered. If one issue is not ready, say which and stop.
4. Never bundle across a live fence. If another lane still holds a file this wave touches, that issue waits for a later wave.
5. Create a wave branch from the trunk. Cherry-pick each lane's commit onto it, which means copying that one commit over. Keep one commit per issue. Never squash them into one commit.
6. If two commits collide, stop and report it. That means two issues touched the same file.
7. Run every gate on the combined branch, including the build. Do not run the project's landing script. Landing is the final merge into the trunk, and running that script does it.
8. Fix any breakage that shows up only now as a fixup to the responsible issue's commit. That keeps each commit standing alone.
9. Open the pull request. The title names the wave.
10. Do not merge. Watch for the merge with a small report-only check. Confirm the merge reached the trunk.
11. Delete the lane branches and folders only after the pull request is reported merged and the work is on the trunk. Only then does the next wave start.

## What you get

- One wave branch holding one commit per issue.
- One pull request for the whole wave.
- A body that carries, for each issue, five things: a Closes line, the sibling case, and the mutation. The sibling case is the nearest spot with the same shape. The mutation is a deliberate break that shows the test can fail. The body also notes any deviation from the plan. It notes any widening of the fence, the list of files the issue may change. All of this comes from each issue's build report.
- Once for the whole wave, the gates that were run, and the ones the project lacks.
- Lane branches and folders left in place until the merge.

## Before and after

- Before: `/issue-groom` defines the wave. `/dispatch` sets up the lanes, and each lane is built and verified.
- After: `/pr-review` reviews the pull request. The operator, the human in charge, merges it.

## Learn more

- [SKILL.md](SKILL.md) has the full detail, including how to watch for the merge safely.
- `AGENTS.md` (at the project root) is the working agreement and gate table.

Unfamiliar words? See [the glossary](../GLOSSARY.md).
