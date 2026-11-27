# Decision records — what build must commit

Read by the `build` skill's §7. Architecture decisions are logged individually —
one file per decision, in whatever directory the project uses (`docs/adr/`,
`docs/decisions/`, `adr/`). Numbers are sequential and **never reused**; the log
is **append-only** — never edit an accepted record, supersede it with a new one.

## Two sources, both deliverables

**Decisions the plan already made** arrive as drafts in the plan's "ADRs"
section. Commit each one **verbatim at its stated path**. The record is a
deliverable of the issue, exactly like the tests — verify treats a promised
record that never landed as an unmet deliverable.

**Decisions you made while building** — a new data type, a persisted-shape
change, any gate-forced deviation with architectural consequences — get their
own record from the project's template, or MADR-minimal if it has none:

```markdown
# NNNN — <the decision, as a sentence>

## Context and Problem Statement
<what forced a choice>

## Considered Options
- <option A>
- <option B>

## Decision Outcome
<the chosen option, and **why the others lost**>

## Consequences
<what this makes easy, and **what it makes worse** — the bad ones are the point>
```

## The test that keeps the log honest

**If you cannot name a rejected alternative, it was not an architecture
decision.** Leave it out — a record with no rejected alternative, or no downside
in Consequences, is a changelog entry wearing a decision record's clothes, and
verify applies exactly that test.

## Keeping the architecture document current

When a record changes the current architecture, also **append to the decisions
log in the architecture document**, citing the record's number. The division:

- the **architecture document** stays the current-state picture — what is true
  now;
- the **record** carries the reasoning — why it became true, and what lost.

A reader who needs "how does this work today" should never have to reconstruct
it from a chronological log of decisions.

**Decision records ship in the same PR as the code they justify.** A record that
lands later is a rationalisation; one that lands earlier describes a decision
nobody has committed to yet.
