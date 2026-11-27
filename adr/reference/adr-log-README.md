# Architecture Decision Records

> **Seed only.** `/adr` installs this file as `docs/adr/README.md` in a repo that
> has never had a decision log. From that moment the repo's copy is canonical —
> improve it there, not in the skill. It needs no language or build tool.

An **ADR** records one architecture decision: what was decided, what else was
considered, why the others lost, and what it costs. One decision, one file.

`docs/adr/` holds every record, live and superseded — nothing is deleted and
nothing is moved out. The `Status:` line says which are still in force.

## The three rules that make the log worth keeping

**1. Numbers are identities, not slots.** Sequential, never reused. A gap is
permanent. Claim the next number by counting on the **trunk**, including
superseded records:

```sh
git fetch -q origin
git ls-tree -r --name-only origin/HEAD -- docs/adr/ | sed 's|.*/||' | grep -oE '^[0-9]{4}' | sort -n | tail -1
```

Counting in a working tree that is behind the trunk mints a collision — two
records with the same number, both committed.

**2. The log is append-only.** Never edit an accepted record. A changed mind
gets a **new** record that names the one it supersedes; the old record gets
exactly one added line — `- **Status:** superseded by NNNN — <date>` — and
nothing else. The superseded reasoning stays, because it is what tells a later
reader why the old decision was right at the time.

Make the pair navigable **both ways**. A reader arriving at the old record must
find the new one — and they usually arrive at the old one first, because that is
the number the code comments cite.

**3. If you cannot name a rejected alternative and say why it lost, it is not a
decision record.** It is a changelog entry, a design note, or a comment. Put it
where it belongs instead.

## The template

```markdown
# NNNN — <the decision, as a sentence>

- **Status:** proposed | accepted — <date> | superseded by NNNN — <date>
- **Supersedes:** <NNNN, or nothing>

## Context and Problem Statement

<what forced a choice, and what constrains it>

## Considered Options

- <option A>
- <option B>
- <do nothing>

## Decision Outcome

<the chosen option> — because <why>.

**Why the others lost.** *<option B>* — <the reason>. *<do nothing>* — <why the
status quo was not enough>.

## Consequences

**Good.** <what this makes easy>

**Bad.** <what this makes worse, harder, or slower>

**Forecloses.** <the later decision this makes harder>
```

## What belongs here, and what does not

| it is… | it belongs in |
|---|---|
| structure, a contract, a format, where authority lives | **here** |
| a value, a formula, a visual form | a design note, cited from the code comment |
| product scope, behaviour, a user-facing ruling | the requirements document |
| what a library does and what adopting it costs | a research note — the record cites it |
| what changed for users this release | the changelog |
| how to operate the thing | a runbook |

**A new dependency is always an architecture decision.** It gets a record, or it
does not go in.

## Conventions

- **The title states the decision, not the topic.** *"0012 — the API client never
  reads the database directly"*, never *"0012 — client design"*. The
  index should be readable without opening anything.
- **Filename:** `NNNN-kebab-slug.md`, the slug matching the title.
- **A record ships in the same commit or PR as the code it justifies.** One that
  lands later is a rationalisation; one that lands earlier describes a decision
  nobody has committed to.
- **When a record changes the current architecture**, append a line to the
  architecture document's decisions log citing its number. The architecture
  document stays the current-state picture; the record carries the reasoning.
