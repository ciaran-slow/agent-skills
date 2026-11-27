# upgrade

Give it a dependency, runtime or toolchain you already use and a target version. It tries to move you there one major version at a time.

It does not promise success. It can end by reverting and reporting the upgrade as blocked.

## What it does

A dependency is outside code your project relies on. A runtime is the platform the code runs on. A toolchain is the set of tools that build it.

The skill works through every major version between yours and the target, one step at a time, not in one jump. It reads the changelog (the list of changes) for each step. After each step, it runs the gates. Gates are the test, lint or build checks the project already has.

If the upgrade succeeds, every gate is green and the breaking changes are written down.

## When to use it

- You want to upgrade or bump a dependency (raise its version number), or move to version N.
- You are on an old version.
- An advisory, a published security warning, forces a new version.
- Not for choosing whether to adopt something new. That is a `/research` question.

## How it works

1. Run every gate first and record the baseline. Record the exact installed version from the lockfile, the list of exact versions installed.
2. Check any decision record that covers the dependency before upgrading. It may name limits the upgrade breaks.
3. Read the changelog and migration guide for every major version in between. Write down what breaks, what is deprecated (marked for future removal) and what changes silently.
4. Count the call sites that use the dependency. A few go to `/fix`. Many go to `/plan`. A repo-wide sweep is groomed as a wave, a batch of issues done together.
5. Allow at most one dependency-changing issue per wave. Two of them collide in the lockfile.
6. Bump one major version at a time. Run the gates and commit each step, with the lockfile in the same commit.
7. Check each behaviour change directly. Run the build gate and a smoke start, a quick check that the project starts. Test concurrency if it applies.
8. If it breaks, go back to the last green step. Record what blocked it and file it. Do not pin or override around it silently. Use `/debug` if the blocker needs investigating.

## What you get

- On success, the new version in place with every gate green.
- One commit per step.
- Written notes on breaking changes.
- On failure, a reverted tree and a filed blocker.

## Before and after

- `/research` comes before, if the question was whether to adopt it at all.
- Upgrade hands the work to `/fix` or `/plan`. The skill sets the one-step-at-a-time rule. It does not say who types each bump, so the rule binds whoever does.
- `/verify` then checks the result.
- Use `/adr` for a major version whose breaking changes you had to design around. It is also used for a replacement, a dropped platform or a changed contract. Then `/document` cites that record in the decisions log. Add a changelog entry if a user could notice.

## Learn more

- [SKILL.md](SKILL.md)
- `AGENTS.md` (at the project root) for the gate table
- Unfamiliar words? See [the glossary](../GLOSSARY.md).
