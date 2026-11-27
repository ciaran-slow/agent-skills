# prd-groom

Give it a problem worth building for. It writes one approved product requirements document (a PRD) that the next skill can turn into issues.

## What it does

A PRD says what to build, for whom, and how you will know it worked. This skill writes one in a fixed order. The sections are:

- The problem, with no solution in it.
- Evidence, each point backed by a real path, symbol, issue or note.
- What already exists, so the builder reuses it.
- Success tests. Each one names the state that would show it is not met.
- What is out of scope.
- Rulings: numbered decisions, each with a reason.
- Open questions.
- A specification, only for a PRD marked Kind: specifying.
- The Sequencing plan, in waves.

A wave is a batch of issues done together. The format is strict because code cites rulings by number. A number must never change.

## When to use it

- You want to write a PRD or start a new piece of product work.
- A design conversation has produced decisions that need a home before anyone builds.

## How it works

1. Claim the next PRD number by counting on the trunk (the main branch), not your working copy. Never reuse a number.
2. Pick the location. If the repo already keeps requirements documents elsewhere, use its place and naming. Otherwise use docs/prds. If that folder is missing, seed it with the template and claim the first number.
3. Gather evidence from the live repo. If it needs digging, run `/research` first and cite the committed note.
4. Draft the sections in the fixed order.
5. Write the Sequencing section so `/issue-groom` can use it (see below).
6. Get the operator to bless the PRD by name in the session. That is a human step. Record it in the Status line.
7. Only then create the milestone, a named group of issues for this PRD.
8. Commit the PRD to the trunk the same session. Shipped PRDs later move to a done folder.

### The Sequencing section

- Wave 0 holds steps that cannot be handed to an agent. A human operator must do them.
- Wave 1 is the keystone. It is the piece everything later builds on.
- The keystone is additive: it only adds things and changes nothing that exists.
- Later waves list work that is fenced apart. The items touch different files, so they cannot clash.
- Repo-wide sweeps come last.
- The section names paths, not commands, so it stays true as tools change.

### Editing later

A signed-off PRD can only change in limited ways:

- Add a new ruling that names the one it changes.
- Add a dated note under the ruling it amends.
- Append an amendment at the bottom. An amendment is a dated, named change that keeps the original text.

A slug is the short name in the file name. Never renumber a ruling.

## What you get

- One PRD file named prd-NN with a short slug.
- A milestone for it, created after it is blessed.
- A Sequencing section ready to be groomed.

## Before and after

- Before: `/research` often supplies the evidence. It is optional. A hand-written note that is committed counts too.
- After: `/issue-groom` turns the waves into issues.

## Learn more

- [SKILL.md](SKILL.md) has the full rules.
- [reference/prd-template.md](reference/prd-template.md) is the template this skill installs when a repo has none.
- `AGENTS.md` (at the project root) is the working agreement.

Unfamiliar words? See [the glossary](../GLOSSARY.md).
