# plan

Give it one tracker issue. It writes an implementation plan and posts it on that issue.

The tracker is the project's task board. An issue is one ticket on it.

## What it does

It reads the issue and the project's own documents. Then it writes a plan precise enough that a different agent can build from it. That agent will not see this conversation.

It checks the plan against the project's real rules and checks. It names the tests that are needed. It does not build anything.

## When to use it

- You have an issue number and want it planned before anyone builds it.
- You say "plan this issue".

## How it works

1. Learn the project first. Find its gates, the checks it already has, such as tests, lint and build. Read its architecture document and its recorded decisions. Accepted decisions are binding, which means they must be obeyed.
2. Name any gates the project lacks. Do not invent them.
3. Read the issue, its comments, and the source files it touches. Read the requirements document the issue serves. Some projects keep numbered rulings there. Cite a ruling by its number. Never renumber one.
4. Check the plan against the real repo. Use the linter that actually runs. A linter is a tool that flags style problems and likely mistakes. Respect the layer rules, which say which parts of the code may use which.
5. Settle open choices now. Ask the user about forks, meaning real choices between options. If a choice depends on a missing fact, run `/research` and cite its note.
6. Draft a decision record for each architecture decision, including a new dependency. A dependency is a new outside package. Each record must name the options that lost.
7. Write the plan with exact file paths and names. Scope it to one commit on one branch. If it will not fit, say the issue is too big.
8. Specify the tests: the happy path (everything goes right), the failure path, and doing the same thing repeatedly. Name the layer for each.
9. If the change is visible to users, require a changelog entry. Name any screenshots the builder must regenerate.
10. Post the plan on the issue, with the gate commands you found.
11. Stop. Tell the user to clear the session and run `/build`. Clearing wipes the chat so the builder starts fresh.

## What you get

- A plan posted as a comment on the issue.
- Draft decision records inside the plan, ready for the builder to commit.
- The list of gate commands, and any gates the project lacks.

## Before and after

- Before: `/dispatch` sets up the lane, and then plan runs. Plan is also reached from `/debug`, `/refactor` and `/upgrade` when the change needs design. It is reached from `/fix` when real design is needed. It is reached from `/research` after a `/spike`.
- After: `/build` carries out the plan. Then `/verify` checks it.

## Learn more

- [SKILL.md](SKILL.md) has the full rules.
- `AGENTS.md` (at the project root) is the working agreement and gate table.

Unfamiliar words? See [the glossary](../GLOSSARY.md).
