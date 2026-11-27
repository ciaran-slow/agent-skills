# debug

You give it a symptom, such as a failing test, a crash or a flaky result. You get the named cause, a way to make it fail on demand, and a test that fails without the fix.

## What it does

It diagnoses. It does not deliver the final change. The order is fixed: make it fail on demand, shrink it, explain it, then prove the fix.

To reproduce a failure means to make it fail again on purpose. A flaky test is one that fails some runs and passes others.

Debug does write code in one narrow way. It tries a fix to prove the cause is right, then undoes it and checks the test fails again. It will not call a bug fixed just because the symptom went away.

The real change is handed on to other skills. See "What you get".

## When to use it

- A test fails, something crashes, or you have a stack trace. That is the list of calls a program shows when it crashes.
- A test is flaky, or it "works on my machine".
- The output is wrong and nobody knows why.
- Do not use it to carry out a change you already understand. Use `/fix` for small changes.

## How it works

1. It learns the project's checks and finds the command that runs a single test.
2. It reproduces the failure before touching any code. For a flaky failure, it records how many runs out of a set fail.
3. If it cannot reproduce the failure, it says so. It lists what it tried and what it needs. It does not guess a fix.
4. It cuts the failure down to the smallest case. It can search the history, the input, the code path and the environment.
5. It names the cause in one sentence. It predicts a second way to trigger the problem and checks that prediction. It also looks for the same mistake in a similar place.
6. It writes a test from the smallest case and watches it fail for the reason it named.
7. It tries a fix for the cause, not the symptom, and watches the test pass. It then undoes the fix and checks the test fails again. It never fixes a flaky test by lengthening a timeout.
8. It searches for the same cause elsewhere. It fixes those spots in the same change if they are the same bug, or files them.
9. It writes down the reproduction and the cause, then routes the work on.

## What you get

- A written cause and a reproduction.
- A regression test that fails without the fix.
- A route for the fix:
  - `/fix` for a small, contained change.
  - A filed issue, then `/plan`, for a structural change or one that touches a boundary.
  - `/adr` for the record, then `/plan`, for an architecture decision.
  - A filed issue with the reproduction, if the fix is not yours or not now.

## Before and after

- Before: it starts from a symptom. `/build` can also send a lane here when a plan fails because of a fault nobody has diagnosed.
- After: `/fix`, `/plan` or `/adr`, depending on the size of the fix.

## Learn more

- [SKILL.md](SKILL.md)
- `AGENTS.md` (at the project root)
- Unfamiliar words? See [the glossary](../GLOSSARY.md).
