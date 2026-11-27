# Issue body template — the dispatch contract

> **Seed only.** This is the shape `/issue-groom` writes and `fence-lint.sh`
> parses. The `## Fence` heading form and the inline form ("Fence: `a`, `b`")
> are both accepted; paths MUST be backticked or the lint extracts nothing —
> and a lint that parses an empty section as passing hides missing fences.

Title: `<milestone> w<N>: <what becomes true>` — present tense, the new fact,
never the activity. Non-milestone work: `<area>: <what becomes true>`. Every
issue carries a milestone.

```markdown
## Fence (may touch ONLY)
- `src/core/` (all files, including deletions)
- `src/feature-a/`
- `src/app/FeatureBar.<ext>`

## Blocked by
Nothing (#101 landed). Sibling lanes hold other surfaces: #102 owns the
shared service layer, #103 owns the side panel — do NOT touch either.
**Model:** sonnet. **Wave:** 2.

## Definition of done
- <acceptance line lifted from the requirements doc — a test that could fail>
- <another>
- Every gate this repo has, green in your own worktree — that is the whole of
  what a lane runs; landing is the operator's gate, never yours.
```

Rules the shape encodes:

- **Prohibitions live under `## Blocked by`, never in the fence.** A fence line
  reading "do NOT touch `x/`" is parsed as CLAIMING `x/` and reports a phantom
  overlap with the lane that really owns it — the lint drops prohibition lines for this reason.
- **Behaviour-changing issues fence the tests that encode the old behaviour**,
  with a "minimal reconciliation only" note.
- **The Definition of done names gates, not commands.** The lane discovers the
  project's actual gate commands (see the `build` skill's §0) — hardcoding
  `npm test` into an issue body is how a groom for one repo stops working in
  the next.
- **The wave lands as one PR**: branch `<milestone>-w<N>-<slug>`, one commit per
  issue in the repo's own commit format (`git log --oneline -20`), one
  `Closes #<issue>` line per issue in the PR body — all the same
  (milestone, wave).
