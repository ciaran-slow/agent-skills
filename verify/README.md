# verify

Give it work built for one tracker issue. It gives you an independent verdict: ready to merge, or not ready, and why.

A tracker issue is one ticket on the project's task board.

## What it does

It reviews the built work against the issue's plan and its acceptance criteria. Acceptance criteria are the issue's list of what "done" means. The review happens before any merge.

It runs in a fresh context, a new AI session that remembers nothing of the build. It reports first and fixes only when asked.

It runs on one lane, one issue's own branch, before a pull request exists. It never opens a pull request and never merges.

## When to use it

- A build or a fix has finished and you want it checked.
- You want an independent review of a built issue.
- Not for a pull request that is already open and needs finishing. That is `/pr-review`.

## How it works

1. Report the builder's model. Read it from the commit trailer, the credit line on the commit. A missing trailer is itself a finding.
2. Do not claim the builder's model differs from yours. A model cannot reliably identify itself. Whoever dispatched the check owns the different-model guarantee.
3. Learn the project's gates from AGENTS.md, or by discovery. Gates are its test, type, lint, build and smoke checks. Lint is an automatic style and mistake checker.
4. Read the issue, the plan, the build report, the architecture document and the whole diff.
5. Run every gate yourself and note any you could not run. Read the CI order too, because later steps are skipped after a failure. Run the smoke check only for a server, service or command-line tool.
6. Check each acceptance criterion one by one, with evidence. Question the tests: would they fail if the code broke?
7. Look for these problems:
   - plan divergence
   - boundary violations, meaning code reaching somewhere the design forbids
   - restricted-layer contamination
   - impure units
   - schema bypass
   - persisted-data rot
   - unregenerated screenshots
   - missing changelog or decision records
   - scope creep
   - an unmerged dependency, meaning this work needs another pull request that is not on the trunk yet
   Restricted-layer contamination is a forbidden import. An impure unit does hidden input or output where it should be pure. Schema bypass skips the shared data rules. Persisted-data rot breaks saved user data.
8. Report the verdict first, then findings, separating must-fix from later. Post it on the pull request or the issue so it survives a cleared chat.
9. If this skill gave a wrong command, fixing the skill file is part of the report.

There are only two verdicts: ready or not ready. An unmerged dependency forces "not ready to merge". The verdict line names the blocking pull request.

## What you get

- A written verdict, findings with file and line, and a list of gates run and not run.
- The builder's model, as named in the commit trailer.
- A comment posted where it survives a cleared chat.

## Before and after

- It comes after `/build` or `/fix`.
- If a defect's cause has no name yet, hand it to `/debug` instead of patching the symptom.

```mermaid
flowchart LR
    B{"Unmerged dependency<br/>or must-fix finding?"} -- yes --> N["Not ready"]
    B -- no --> R["Ready"]
    N --> BLD["/build"]
    N -. "cause unnamed" .-> DBG["/debug"]
    R -- "last unverified issue" --> OWP["/open-wave-pr"]
    R -- "siblings in flight" --> W["Wait"]
```

## Learn more

- [SKILL.md](SKILL.md)
- `AGENTS.md` (at the project root) for the gate table and the definition of a lane
- Unfamiliar words? See [the glossary](../GLOSSARY.md).
