# refactor

Give it code whose shape is wrong. It gives you the same behaviour in a better shape, plus proof that nothing changed.

## What it does

It changes the shape of code, meaning how it is organised, without changing what the code does. The existing tests are the rule book. If a test has to change, that is a warning that behaviour moved.

## When to use it

- You want to clean something up, rename it, extract part of it or split a file.
- You want to reduce duplication.
- Not for changing behaviour. Planned behaviour changes go through `/plan` and `/build`.

## How it works

1. Run every gate and write down the results as a baseline. A gate is a check the project already has, such as tests, lint (an automatic style checker) or a build. If a gate already fails, say so and decide deliberately before starting. Either fix it first as separate work, or note it as pre-existing.
2. Check that the code you will move is really covered by tests. Break it on purpose and see what fails. A test that goes red for the wrong reason is not real cover.
3. If it is not covered, write tests that pin the old behaviour. That means locking in what the code does today. Commit them on their own first.
4. Keep odd behaviour as it is, and add a comment saying it looks wrong. Suspected bugs are filed, not fixed.
5. Make one named change at a time, and run the gates after each one.
6. If a test fails, assume behaviour changed. Undo the step. Treat it as a mere internal detail only when you can prove the test checked one.
7. To replace such a test, say which detail the old test checked. Say why that detail is not behaviour. Never delete or weaken a test.
8. Keep other work out. If you touch a performance-sensitive path, say that you checked it.
9. Report that the gates match the baseline, which tests changed and why, and what you left alone.
10. Route the work by size, as the last step.

### Routing

- Small and contained: `/fix`.
- Large, or it moves a boundary: `/plan`.
- It alters a rule the project relies on, such as a contract (an agreed interface), a layer or a convention: `/adr` comes first.
- A repo-wide sweep: groom it as a wave, a batch of issues done together. Sweeps go last.

## What you get

- Code in a better shape, in small steps that can each be checked.
- Separate tests that pin the old behaviour, if there were none.
- A report showing the behaviour did not move.

## Before and after

- Before: `/adr` comes first only when the change alters a contract, layer or convention. Otherwise the work starts here, and routing to `/fix` or `/plan` happens at the end.
- After: `/verify` runs in a new session on a different model. It reads the diff against the claim that behaviour did not change.

## Learn more

- [SKILL.md](SKILL.md) has the full rules.
- `AGENTS.md` (at the project root) has the gate table.

Unfamiliar words? See [the glossary](../GLOSSARY.md).
