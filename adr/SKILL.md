---
name: adr
description: Write, supersede, audit or bootstrap architecture decision records (ADRs). Use for "write an ADR", "record this decision", "supersede ADR-0007", "audit our decision log", or when a repo has architecture decisions but no log. Covers what /plan and /build do not — decisions made off the pipeline.
---

# adr

Input: **a decision** — one just made, one being changed, or a whole log that
needs checking. Output: **a numbered, committed record** in the repo's decision
log, or an audit of the log as it stands.

An **ADR** is an Architecture Decision Record: one file, one decision, saying
what was decided, what else was considered, and what it costs. The log is
append-only, so a record is a permanent statement about a moment — which is what
makes it worth more than a comment.

**This skill is for the decisions that arrive off the pipeline's happy path.**
Inside the pipeline, `/plan` drafts a record and `/build` commits it verbatim;
that already works and this skill does not duplicate it. Reach for this one when
a decision was made in conversation, when an accepted record needs replacing,
when the log needs auditing, or when there is no log at all.

## 0. Which of the four jobs is this?

| job | you are here because | go to |
|---|---|---|
| **Author** | a decision was made and nothing records it | §1, §2, §3 |
| **Supersede** | an accepted record is now wrong | §4 |
| **Audit** | the log may have drifted from the code | §5 |
| **Seed** | the repo has decisions but no log | §1 |

**First, check the decision is a decision.** The test the whole pack applies:

> **If you cannot name a rejected alternative and say why it lost, this is not a
> decision record.** It is a changelog entry, a design note, or a comment.

Something with one obvious option was not decided; it was done. Record it where
it belongs (§7) and stop.

## 1. Find the log — or seed it

```sh
ls docs/adr docs/decisions adr doc/arch 2>/dev/null
git grep -rln 'Decision Outcome\|Considered Options' -- docs/ 2>/dev/null | head
```

Use whatever the repo already has, including its numbering width and filename
shape — read the newest record and match it. Do not introduce a second
convention beside an existing one.

**If there is no log**, install this skill's `reference/adr-log-README.md` as
`docs/adr/README.md` (or the repo's equivalent), then claim `0001`. Seed only:
**from that moment the repo's copy is canonical** — improvements go there, not
back here.

Say plainly that you created the convention. A log that appears with no
announcement gets a second, incompatible one added a month later by someone who
did not know.

## 2. Claim the number — on the trunk, never the working tree

```sh
git fetch -q origin
git ls-tree -r --name-only origin/HEAD -- docs/adr/ \
  | sed 's|.*/||' | grep -oE '^[0-9]{4}' | sort -n | tail -3
```

Next number = **highest anywhere, including superseded and archived records, +
1.**

**Count on the trunk.** A checkout one merge behind will hand you a number that
already exists, and unlike a stale read this *mints a collision* rather than
hiding one — two records with the same number, both committed, neither wrong to
its author. A requirements-document numbering collision is the same failure.

The `sed` matters: without stripping the directory and anchoring to `^`, the
pattern matches any four digits anywhere in the path — a year in a slug
(`0011-old-2024-thing.md`) reports the next number as **2025**. That is the
collision this section exists to prevent, produced by the command meant to
prevent it.

**Numbers are never reused and gaps are permanent.** A number is an identity,
not a slot. A record that was withdrawn keeps its number and says it was
withdrawn.

## 3. Write the record

Use the repo's template if it has one. Otherwise MADR-minimal — the shape in
`reference/adr-log-README.md`:

```markdown
# NNNN — <the decision, as a sentence>

- **Status:** accepted — <date>
- **Supersedes:** <NNNN, or nothing>

## Context and Problem Statement

<what forced a choice, and what constrains it — one short paragraph>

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

**Bad.** <what this makes worse, harder, or slower — this section is the point>

**Forecloses.** <the later decision this makes harder>
```

Five things that separate a record from a note:

- **The title is the decision, not the topic.** *"0012 — the API client never reads
  the database directly"*, never *"0012 — client design"*. A reader
  scanning the index should learn the decision from the filename.
- **Name the rejected alternatives by name**, each with why it lost. "We
  considered others" is not considering others.
- **Consequences must include the bad ones.** A record with only upsides is an
  advert, and `/verify` treats it as a finding.
- **Cite the evidence.** If a `/research` note informed this, link it. The record
  carries the decision; the note carries the proof.
- **Date it and status it.** An undated record cannot be reasoned about later.

**A new dependency is always an architecture decision** — it gets a record, or
it does not go in. So is a **major version move** you had to design around, a
**replacement** of one dependency by another, and **dropping support** for a
runtime or platform — see `/upgrade` §5.

## 4. Supersede — never edit an accepted record

The log is **append-only**. A changed mind gets a new record; the old one stays
because the superseded reasoning is the substance a later reader needs.

Three steps, and the third is the one people skip:

1. **Write the new record**, naming the old one in its `Supersedes:` line and
   explaining in Context what changed — new evidence, new constraint, the
   original assumption falsified. "We changed our minds" is not a reason.
2. **Add one line to the old record**, and only this line — the single lawful
   edit to an accepted record:
   `- **Status:** superseded by NNNN — <date>`
3. **Make the pair navigable both ways.** A reader arriving at the old record
   must find the new one, and vice versa. A one-directional supersede leaves the
   old decision looking live to anyone who lands on it first — which is most
   people, because it is the one the code comments cite.

Then update the architecture document's decisions log (§6): it describes the
current state, so it should cite the new record, not the old.

## 5. Audit an existing log

Six checks, in the order they find things:

| check | what you are looking for |
|---|---|
| **Hollow records** | no rejected alternative, or Consequences with no downside — a changelog entry wearing a record's clothes |
| **Broken supersede chains** | a `Supersedes:` pointing at a number that does not exist · a superseded record with no forward pointer · two records both claiming to supersede the same one |
| **Number integrity** | duplicates, or a number reused after a withdrawal |
| **Decisions with no record** | a dependency, a convention, a data-shape or a boundary visible in the code that no record explains — `git log` for the commit that introduced it and see whether a record shipped with it |
| **Records the code no longer honours** | an accepted record whose rule the code violates. This is the most valuable finding and the least often looked for: **either the code is wrong or the record is, and nobody has noticed which** |
| **Architecture document drift** | a record that changed the architecture but is not cited in the architecture document's decisions log |

Report the audit the way `/verify` reports a review: findings, most serious
first, each naming the file and the concrete case. **Do not fix as you read** —
an audit that turns into a repair halfway through stops being an audit.

For "records the code no longer honours", say which side you think is wrong and
why, but **do not resolve it silently.** A record and the code disagreeing is a
decision to be made, not a typo to be corrected.

## 6. Keep the architecture document current

When a record changes the current architecture, **append to the decisions log in
the architecture document, citing the record's number.** The division is fixed:

- the **architecture document** is the current-state picture — what is true now;
- the **record** carries the reasoning — why it became true, and what lost.

A reader asking "how does this work today" should never have to reconstruct it
from a chronological log of decisions. If the architecture document needs more
than an appended line — a section restructured, a diagram redrawn — that is
`/document`'s job.

## 7. Where a decision does *not* go

| it is… | it belongs in |
|---|---|
| structure, a contract, a format, where authority lives | **a decision record** — here |
| a value, a formula, a visual form (*why is the threshold <N>?*) | a design note, cited from the code comment |
| product scope, behaviour, a user-facing ruling | the requirements document — `/prd-groom` |
| what a library does and what adopting it costs | a research note — `/research` |
| what changed for users this release | the changelog — `/document` |
| how to operate the thing | a runbook — `/document` |

A ruling that turns out to be architectural links to the record rather than
restating it, so existing citations keep resolving.

## Standing rules

| Rule | Why |
|---|---|
| No rejected alternative ⇒ not a decision record | it is a changelog entry; `/verify` applies the same test |
| Consequences must name the downsides | a record with only upsides is an advert |
| Count numbers on the trunk | a stale checkout mints a collision, it does not just hide one |
| Never reuse a number; gaps are permanent | a number is an identity, not a slot |
| Never edit an accepted record | supersede it; the old reasoning is the substance |
| Supersede pairs point both ways | most readers arrive at the old one first |
| Title states the decision, not the topic | the index should be readable without opening anything |
| Record ships with the code it justifies | later is a rationalisation; earlier describes a decision nobody committed to |
| Cite the research note, don't restate it | the record holds the decision, the note holds the proof |
| An audit reports; it does not repair | a repair halfway through stops being an audit |

## Anti-patterns

- **The retrospective ADR** written to justify something already built, listing
  alternatives nobody actually considered.
- **The topic record** — "0014 — caching" — that never states what was decided.
- **Consequences: none.** Every decision costs something; a record claiming
  otherwise has not been thought about.
- **Editing an accepted record** to reflect a new view, erasing the reasoning
  that made the old one right at the time.
- **A supersede with no forward pointer**, leaving the dead record looking live.
- **Numbering from the working tree** on a checkout that is behind.
- **Recording a decision and never touching the architecture document**, so the
  current-state picture and the decision log disagree.
- **Auditing and fixing in one pass**, so nobody can tell what the log looked
  like before.
