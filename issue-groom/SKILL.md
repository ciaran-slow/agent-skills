---
name: issue-groom
description: Groom a blessed requirements doc's waves into dispatchable tracker issues — fenced, blocked-by declared, milestoned, and fence-lint proven parallel. Use for "groom the backlog", "board this wave", "turn the PRD into issues", or when a wave stalls and needs regrooming. Signed off before any tracker write; running the wave is /dispatch.
---

# issue-groom

Input: **one blessed requirements document** (PRD, spec, epic) with a Sequencing
section. Output: **that document's issues on the tracker**, one batch per wave —
each issue fenced, titled as the fact it makes true, carrying its wave and
blockers — and the wave **proven dispatchable** by fence lint.

Upstream: `/prd-groom` writes the document this consumes. Downstream:
`/dispatch` runs the wave; `/open-wave-pr` bundles it; `/pr-review` reviews the
PR it lands as.

Portable by construction: **git and `gh` only.** No language, no build tool, no
framework. Repo-specific boarding tooling (`scripts/issues.sh`, a `just`
recipe, a `Makefile` target) is used when present, never required — find it by
reading `CLAUDE.md` / `AGENTS.md` / `CONTRIBUTING.md` first, since raw `gh`
writes to a project board silently corrupt fields those helpers know about.

## Why waves, and why one PR per wave

The queue is a **fixed per-PR toll** — review queue time is a flat per-PR cost
that dominates cycle time and does not track PR size.

> **Bundle.** Four issues in four PRs pay the toll four times; four issues in
> one PR pay it once. **The PR is the unit of queueing, the commit is the unit
> of review.**

A **wave** is the set of issues that can all be built at once. That sentence is
a contract, and every clause below is enforceable:

| # | law | enforced by |
|---|---|---|
| 1 | **Fences are pairwise non-overlapping** — prefix containment in both directions counts as overlap | `fence-lint.sh` HARD FAIL |
| 2 | **Nothing within a wave depends on anything else in it** — if B needs A's code they are a stack: same wave as one issue, or ship in order | grooming (you), stated in each `## Blocked by` |
| 3 | **One PR = one (milestone, wave)** — branch `<milestone>-w<N>-<slug>`, one commit per issue, one `Closes #n` line per issue, never bundle across waves or across a live fence | the working agreement; reviewers hold it |
| 4 | Every issue declares an **explicit, backticked fence**; vague boundaries ("touch the minimum shared surface", "if needed") are refused | `fence-lint.sh` HARD FAIL |
| 5 | **Prohibitions are not claims** — "do NOT touch `x/`" goes under `## Blocked by`, never in the fence | a prohibition parsed as a claim reports a phantom overlap, so the lint drops them |
| 6 | Every **coupling point** the wave can reach is inside some fence, or cleared by hand | `coupling.txt` + lint WARN — **the WARN is unreachable when fences are directories, so check this one yourself** |
| 7 | **At most one dependency-adding issue per wave** — two lanes touching the lockfile collide at landing with disjoint fences | the coupling map's own first entry |
| 8 | **Behaviour-changing issues fence the tests that encode the old behaviour, up front** — grep the suite for the old constant, copy string, or count, and fence those files with a "minimal reconciliation only" note; schema/enum changes fence every exhaustive branch with the keystone (the additive first wave that everything downstream consumes) | a test that encodes the old behaviour fails the gate the moment the behaviour changes |

## 1. Read the document; inventory what already exists

```sh
gh issue list --milestone "<the milestone>" --state all --json number,title,state
gh issue list --search "<the document's territory>" --state open --json number,title,milestone
```

The Sequencing section is the plan of record — waves, keystone, territory
refusals, operator-act wave 0s (wave 0 holds steps only a human operator can perform, such as granting access or setting a secret). Existing issues that overlap it are
**re-milestoned into it or closed at this grooming**, with a reason; an orphan
left ambiguous turns up mid-wave as a collision.

## 2. Draft the wave table — and get sign-off before any write

Produce, in session, one table per wave:

| issue title | fence (may touch ONLY) | blocked by | model | notes |
|---|---|---|---|---|
| `<milestone> w<N>: <what becomes true>` | backticked paths | earlier waves / operator acts / prohibitions | sonnet unless argued | old-behaviour tests fenced? dep-add? |

Rules the draft is held to before you show it:

- **Titles are facts, not activities** — *"the export reports what it cost"*,
  never *"add cost reporting to export"*.
- **Fence by coupling, not by directory.** Registering a new panel, route,
  command or plugin forces an edit to the file that registers or mocks *all* of
  them; the coupling map is consulted for every issue, not remembered.
- **Wave 1 is the Keystone** — additive and zero-claimant (it claims no file that existing code or another issue already owns); wave 0 items are
  operator acts (steps only a human can do, booked in the plan but not built by an agent) and get NO issue assigned to an agent.

**The operator signs off on the table before a single `gh` write.** Grooming
acts on a shared tracker; a draft costs nothing to amend, a filed issue set
costs a renumbering nobody will do.

## 3. Write to the tracker

```sh
gh issue create --milestone "<milestone>" --title "<milestone> w<N>: <fact>" --body-file <body.md>
```

Each body carries exactly the dispatch contract, in the shape
`reference/issue-body-template.md` documents:

```markdown
## Fence (may touch ONLY)
- `path/one/` (all files, including deletions)
- `path/two/file.ext`

## Blocked by
<#issues from earlier waves, operator acts, or "Nothing (#N landed).">
Sibling lanes hold other surfaces: <who owns what — prohibitions live HERE>.
**Model:** <model>. **Wave:** <N>.

## Definition of done
<acceptance lifted from the requirements doc — each line a test that could fail>
```

Board the batch with the repo's own helper if it has one; otherwise set
milestone and labels with plain `gh issue edit`. Every issue carries its
milestone; an orphan is a grooming failure, not a style choice.

## 4. Lint the wave — and prove the lint saw the fences

```sh
scripts/fence-lint.sh <the wave's issue numbers>   # exit 0 or regroom
```

**A passing lint that parsed nothing is worse than no lint** — a lint that
parses an empty section as passing hides missing fences. The lint's three checks
(vague fences, overlapping fences, uncovered coupling points) each guard a known
failure mode, and it hard-fails "no paths extracted"; confirm yours does by
reading its output, not its exit code alone.

If the target repo has no `fence-lint.sh` or no `.swarm/coupling.txt`,
bootstrap both **into the repo** (`.swarm/` is the directory where this pack keeps its per-repo coupling list: the files that must change together, one per line with the reason) from this skill's `reference/` (seed only — the
repo's copy is canonical from that moment, and future fixes land there, not
here). The lint needs only bash, git and `gh`, so it installs into any repo
regardless of language. **Skills are context an agent can ignore; anything that
must happen belongs to the repo's own enforcement.**

## 5. Hand off

Hand the wave to **`/dispatch`** by issue number: one issue per lane, one
worktree per lane, each lane taken through `plan` → `build` → `verify` in fresh
contexts. It refuses to start on a wave whose fences have not linted, which is
the last place a bad groom is cheap to fix.

What this grooming has promised the fleet:

- the wave's issues run in parallel with no shared file and no intra-wave
  dependency;
- the wave lands as **one PR**: branch `<milestone>-w<N>-<slug>`, one commit per
  issue (in the repo's own commit format — check `git log --oneline -20`), one
  `Closes #n` line each — all the same (milestone, wave);
- fence widenings mid-flight are legitimate and recorded **on the PR before the
  change**, never after.

## Regrooming mid-flight

Reality disagrees with a groom sometimes; regroom, don't improvise:

- A lane that needs a file outside its fence **stops**; the operator either
  widens the fence (recorded on the PR, before the change) or re-scopes the
  issue to a later wave.
- An issue discovered to depend on a sibling **leaves the wave** — it was a
  stack wearing a bundle's clothes.
- New shared-file discoveries are added to `coupling.txt` the same session, with
  a reason — an entry with no reason is worse than no entry.

## Standing rules

| Rule | Why |
|---|---|
| Sign-off before tracker writes | filed issue sets don't get renumbered; drafts do |
| Prohibitions under Blocked by, never in the fence | a prohibition parsed as a claim reports a phantom overlap, so the lint drops them |
| Check coupling points by hand when fences are directories | the lint's WARN branch is provably unreachable there |
| One dependency-adding issue per wave, at most | the lockfile conflicts even with disjoint fences |
| Fence the old-behaviour tests with the change | several gate holds, one document, identical shape |
| Never bundle across waves or a live fence | a stack is not a bundle; a held file is not yours |

## Anti-patterns

- Grooming from the document's Problem section instead of its Sequencing — the
  waves are the plan of record, not raw material for a new one.
- Fences copied from the directory tree instead of the coupling map.
- An issue titled with an activity ("add", "implement", "refactor") instead of
  the fact that becomes true.
- Boarding first, sign-off later.
- Trusting a green lint without reading which paths it extracted.
- Minting issues for wave-0 operator acts and assigning them to agents.
