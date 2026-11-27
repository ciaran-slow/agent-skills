---
name: pr-review
description: Review one pull request and finish it — read commit by commit, verify every finding by running it, then fix-and-land or send it back with evidence. Use for a PR number, "review this PR", or a stalled changes-requested PR. The reviewer fixes what they find rather than handing back a round trip.
---

# pr-review

Input: **one PR number**. Output: that PR **finished** — approved and landed, or
sent back with findings that were each verified by running something.

This is the everyday loop, and it starts from **a PR**. The `verify` skill is
the other direction: it runs *before* a PR exists, on one built lane, against
the plan posted on its issue. If you were handed an issue number and a lane
branch rather than a PR, you want `verify`. A deep adversarial audit by several
independent reviewers is a third, heavier tool; reach for it only when the blast radius justifies it.

## Why the mandate is "finish it", not "comment on it"

This skill assumes review queue time is a flat per-PR cost that dominates cycle
time, and does not track PR size; measure your own. **The cost is the looking.**
So every hand-back you can avoid is a wait you did not spend.

> **If the fix is smaller than the comment explaining it, write the fix.**

Portable by construction: **git and `gh` only.** Everything stack-specific is
discovered from the repo in §0, never assumed.

## 0. Learn this project's gates before you need them

Nothing below assumes a language or a toolchain. **Read the working agreement's
gate table** — `AGENTS.md` at the repo root, or beside these skills if it has
not been copied out yet. It is the project's own answer and outranks anything
you infer. If it
is absent or empty, discover in this order: the project's words (`CLAUDE.md`,
`CONTRIBUTING.md`, `README.md`) → the manifest (`package.json` scripts ·
`Makefile` · `justfile` · `pyproject.toml` · `Cargo.toml` · `go.mod` · `mix.exs`
· `build.gradle`) → **CI** (`.github/workflows/*`, `.gitlab-ci.yml`,
`Jenkinsfile`), the only definition that actually blocks a merge.

Five kinds: **tests · types · lint · build · smoke** (does the thing still
start?). A project with three has three — **name the ones it does not have**
rather than inventing them. Read CI's **order** as well as its set: most runners
skip every later step on a leg once one fails, so a green report that never
reached the type checker or the build is false.

## 1. Orient — from live data, never a saved list

```sh
gh pr view <N> --json state,isDraft,baseRefName,headRefName,author,mergeable,reviews,commits
```

**Refuse immediately if `state` is not `OPEN`.** A change-request
posted after its PR has closed is noise, and a PR list fetched earlier in the
session can go stale this way. Anything you cached may already be stale.

Skip drafts unless the author explicitly asked.

**Work out who it is actually waiting on** — compare the last commit's date with
the last review's. GitHub's UI will not tell you this:

- **last commit newer than last review** → the author already responded and
  nobody has looked since. This is *pure queue*. Highest value: someone is
  blocked right now.
- **last review newer than last commit** → changes were requested and the author
  has not responded. Under the fix mandate this is where you *make the fix*, not
  where you wait. An author with several open changes-requested PRs cannot answer
  every thread quickly, and all of them sit until someone helps.

## 2. Claim it

```sh
gh pr edit <N> --add-assignee @me
```

The only state this skill keeps, and it lives on the tracker so a second
reviewer can see the PR is held. Reviewers step in and out day to day; nothing
may live only on your machine.

## 3. Read commit-by-commit

```sh
gh pr checkout <N>            # in a clean clone or worktree, never your working tree
git log --reverse --stat <base>..HEAD
git show <each sha>
```

**One commit is one reviewable claim.** Where PRs bundle a whole wave, reading
the bundle as a single diff is what makes a large PR unreviewable — not its
size. Read the sequence; a commit whose subject needs "and" is doing two things
and is worth saying so.

Read the linked issues too. **A PR is measured against what its issue asked
for** — holding it to a criterion the issue never set makes it the groomer's
fault, not the author's. That mistake produces false blocking findings.

## 4. Verify before you assert

**Label every finding `EXECUTED` or `REASONED`.** EXECUTED means you ran
something and read its exit status. REASONED means you argued it from the code
with nothing run. Say which, explicitly, and never let the credibility of the
executed ones carry the reasoned ones.

The strongest form is a **mutation**: break the thing deliberately and show the
test that should have caught it staying green. A finding that survives that is
not arguable.

```sh
gh pr checks <N>              # a green bar is NOT evidence a gate ran
```

If an early step fails, **every later step on that leg is silently skipped** —
types, lint, packaging and smoke never run. Compare what `gh pr checks` reports
against the gate list from §0: a red leg is worth more than one failing test,
and a leg that never reached the build proves nothing about the build.

**If other reviewers (people or agents) generated findings, none of them ships
unverified.** When several reviewers all request changes, treat unanimity as a
prompt to re-verify each finding by running it: a reviewer asked to find faults
has an incentive to produce one rather than return nothing. Good generators, bad
judges.

## 5. Decide — the ladder

GitHub **prohibits a PR author from approving their own PR**, so "the author
approves my fix" cannot be a formal approval. Say what actually happened rather
than implying two approvals occurred.

| rung | what | what you do |
|---|---|---|
| **Mechanical** | typo, lint, obvious guard, a missing test case | push the fix, approve, run `land.sh`, hand to the operator. Name the fix sha in the approval. |
| **Substantive** | behaviour, contracts, design | push the fix, then **block on the author's confirmation comment** before merging. |
| **Structural / contested** | you disagree with the approach, or don't understand it | ordinary changes-request, with evidence. |

The boundary is **don't fix what you don't understand** — not size.

Push fixes to the author's branch as your own commit, so the history says who
wrote what (match the repo's commit convention — `git log --oneline -20`):

```sh
git commit -m "fix(scope): <what becomes true>  (review of #<N>)"
git push origin HEAD:<headRefName>
```

**Lead the posted review with what verified in the author's favour.** The
evidence argues; the reviewer doesn't. This matters double when the author is
senior to you.

Post only findings the author can check themselves — file:line, a commit sha,
exact quoted text, a command and its output. Judgment calls go in a clearly
marked "your call, offered not asserted" section.

## 6. Land

```sh
<this skill's dir>/scripts/land.sh <N>
```

**That path is the whole path.** The script lives beside this skill, not at the
repo root, so do not look for it there or guess another location: a wrong
pointer to a real command is worse than no pointer, because the reader trusts
it.

Blocking, in order: merge the base **into** the branch → install → the
project's own gates against the actual post-merge tree → push the merge commit
onto the PR branch and wait for CI → report **LANDABLE**. A fresh push takes a
moment to show any checks, so the script waits for them to appear before it
concludes there is no CI (`CI_START_SECONDS`; longer when the repo has CI config
files). The script prints the
CI job count; you compare `gh pr checks` with the gates the repo is supposed to
run (§0) and treat a green leg that skipped later steps as not green. The script detects the runner
(npm/pnpm/yarn · make · just · cargo · go · uv/poetry/tox · mix · gradle) and
**names every gate it skipped** — carry those into your review verbatim.

**It stops before the merge, and so do you.** Merges are performed manually by
a human. The merge sits behind an explicit `LAND_MERGE=1` opt-in, for whoever
holds merge authority (and it refuses if the repo has CI config but no checks
ever appeared; `LAND_SKIP_CI=1` overrides that on purpose); by default the reviewer's job ends at a green report,
which is the point: the agreement removes the wait, not the check.

It merges the base in rather than rebasing: branches may carry merge commits
and a rebase would need a force-push for no gain — and **force-pushing someone
else's branch is how you destroy work you were trying to help with**.

> A check that is reported but not honoured (a gate that prints a failure and
> proceeds anyway) makes the verdict meaningless. Every
> failed check must exit non-zero, and the LANDABLE verdict sits behind all of
> them — as does the opt-in merge, if it is used at all. `land.sh` is built that way; don't work around it.

## Standing rules

| Rule | Why |
|---|---|
| Never review from a cached list | A PR list fetched earlier can be stale; re-fetch state before posting |
| Never fix a flake by widening a timeout | Remove the race. A suite that passes on a quiet machine can still fail under concurrent load |
| Never force-push the author's branch | You are a guest on it |
| Don't approve your own substantive fix | The Substantive rung blocks on the author's confirmation for a reason |
| Re-measure, don't trust reports | A reported pass can come from the wrong conditions; measure them yourself |
| Say what you did NOT run | An unrun suite is a fact the author needs, not an embarrassment |

## Anti-patterns

- Reviewing the diff instead of the commits, then complaining the PR is too big
- Posting another reviewer's findings without re-deriving them yourself
- Requesting changes for something you could have fixed in less text
- Approving because CI is green, without opening the code
- Assuming the project's gates instead of reading them — approving a change as
  "typechecked" in a repo that has no type checker
- Treating "I couldn't run it locally" as a reason to stay silent rather than a
  fact to state
