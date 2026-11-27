# Product Requirements Documents

> **Seed only.** `/prd-groom` installs this file as `docs/prds/README.md` in a
> repo that has never had the standard. From that moment the repo's copy is
> canonical — improve it there, not here. It needs no language or build tool;
> a repo of any stack can adopt it as written.

A PRD says **what we are building, for whom, and how we will know it worked** —
before the building starts. It is not a spec, not a design doc, and not a
decision log.

`docs/prds/` holds PRDs still in flight. `docs/prds/done/` holds the shipped
and superseded ones — ship-out is moving the file and swapping `Status:` for
`> **Outcome:** shipped.` (or `superseded by …`). Numbers are never reused; a
gap is permanent.

**Ruling numbers are load-bearing. Never renumber a ruling.** Code cites
`prd-NN ruling N` from comments and test names, and no compiler catches a
citation whose target moved. Amend a ruling by adding a new numbered ruling
that names the one it changes, or a dated amendment note that keeps the
superseded reasoning visible.

## The template

```markdown
# prd-NN — <short name>: <the claim, as a clause>

> **Status:** proposed | blessed by <person>, <date> | shipped <date> | superseded by prd-NN
> (add `**Kind: specifying**` ONLY when a stranger will build the surface
> without the author in the room — then the six-questions rule below applies)

## Problem

What is wrong today, for whom, and what it costs them. No solution here.

## Evidence

- **<claim as a sentence>.** <a real path, symbol, issue number, or measurement>

## Success

1. <outcome>. **Not met while** <the state that falsifies it>.

## Non-goals

- **Not <thing>.** <why it is out, and whose territory it is>

**Rejected alternatives.** *<italic name>* — why it loses. *<next>* — why.

## What already exists (do not rebuild)

<named modules/symbols the implementer must reuse>

## Rulings

## Ruling 1 — <the verdict, as a sentence>

The decision, then why, then how far it extends.

## Sequencing (waves, each gated as ever)

<cross-PRD territory refusals and consumed keystones, first>

0. **Wave 0 — <operator act>:** booked, not skipped, not dispatchable.
1. **Keystone:** additive, zero-claimant; everything downstream consumes it.
2. Parallel, fenced apart: <item> · <item> · <item>.
3. <the sweeps — repo-wide adoptions — always last>

Unfiled work implied, described not numbered: <the honest tail>.

## Open questions

- **<question>** — <the tension>. Open, not ruled.
```

## The rules that keep the PRDs readable

- **Problem before solution.** Always.
- **Non-goals carry equal weight to goals** — they stop scope arguments
  mid-build.
- **Length is a feature.** Problem, Evidence, Success and Non-goals stay
  short enough to read standing up; keep a rulings-only PRD short, e.g. under
  about 100 lines. Only a self-marked `Kind: specifying` PRD may be long,
  and then each `### SN` surface answers six questions in order: what it
  shows and why · every state (live, empty, loading, error, degraded) · data source per field and the honest gap where there is
  none · interactions and the keyboard path · what would make it wrong ·
  acceptance criteria, each line a test that could fail.
- **Open questions end "Open, not ruled."** and are answered in place with
  `ANSWERED (<source>, <date>):` — never deleted.
- **Where a decision belongs:** a value, formula or visual form goes to
  `docs/design-notes/`; structure that outlives the PRD goes to `docs/adr/`;
  the PRD carries scope, behaviour, and rulings.
- **Close it out.** A PRD frozen at kickoff while reality diverges is the
  most common failure; the Status line exists so a PRD is not silent about
  its own fate.

### Anti-patterns

- **Written after the fact** — a document justifying work already decided.
- **PRD-as-spec** — the solution grows into a functional spec undeclared.
- **Never closed out** — frozen at kickoff, silently untrue thereafter.
- **Decisions buried in the PRD** — architectural rationale a later engineer
  never finds; extract to an ADR and link.
