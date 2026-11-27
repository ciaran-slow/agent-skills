# pr-review

Give it one pull request number. It finishes the review. The pull request is made ready to land, or sent back with evidence.

A pull request (PR) proposes merging a branch into the trunk, the main branch. Others review it first. Landing means getting the work merged into the trunk.

## What it does

It reads the PR one commit at a time, a commit being a saved snapshot of changes. Where a fix is small, the reviewer writes the fix instead of leaving a comment.

Each finding is labelled EXECUTED or REASONED. EXECUTED means the reviewer ran something and read the result. REASONED means it was argued from the code with nothing run. Findings from other reviewers are re-checked by running them.

A land script then does the final checks. It merges the base branch (the branch the PR targets) into the PR branch. It runs the project's gates, which are the checks the project already has. It pushes the result and waits for CI, the automatic checks on the project's server. It waits for CI to start before it decides there is none.

The script pushes that merge commit onto the PR branch even when the reviewer made no fix. So the branch changes either way.

The reviewer stops before the merge. The operator, the human in charge, does the merging. The script has an off-by-default option for someone with merge authority.

## When to use it

- You have a PR number to review.
- A PR is stuck with changes requested.
- Not for a built lane that has no PR yet. Use `/verify` for that.

## How it works

1. Learn the project's gates.
2. Check the PR is open. It refuses a PR that is not open. It skips drafts unless the author asked.
3. Work out whether the PR is waiting on the author or on a reviewer.
4. Claim it by assigning yourself on the tracker.
5. Read it commit by commit, along with the linked issues. Judge the PR by what its issue asked for.
6. Label each finding EXECUTED or REASONED. Do not trust a green CI bar alone. Re-check other reviewers' findings.
7. Decide which level it is, as shown below. Do not fix what you do not understand.
8. Lead the review with what checked out in the author's favour. Post only findings the author can check.
9. Run the land script once the fixes, if any, are pushed. For a real change, the reviewer waits for the author to confirm before anything is merged.
10. The script reports LANDABLE when every check that exists is green. Gates the repo lacks are skipped and named. Do not merge.

```mermaid
flowchart TD
    F["Verified finding"] --> Q{"What kind?"}
    Q -->|"small mechanical fix"| M["Push fix, approve"]
    Q -->|"real change to behaviour or design"| S["Push fix, wait for author to confirm"]
    Q -->|"disagree with approach, or do not understand it"| R["Request changes with evidence"]
```

A PR author cannot approve their own PR on GitHub. So the review says plainly what actually happened.

## What you get

- A review with verified findings, and the gates you did not run named.
- Fix commits pushed to the author's branch, if any. Nothing is force-pushed. A force-push overwrites the branch history and can destroy work.
- A LANDABLE report from the land script, ready for the operator.

## Before and after

- Before: `/open-wave-pr` opens the PR for a wave. `/verify` checks lanes before a PR exists.
- After: the operator merges.

## Learn more

- [SKILL.md](SKILL.md) has the full rules and anti-patterns.
- [scripts/land.sh](scripts/land.sh) is the landing script.
- `AGENTS.md` (at the project root) is the working agreement.

Unfamiliar words? See [the glossary](../GLOSSARY.md).
