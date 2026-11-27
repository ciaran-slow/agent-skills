---
name: prd-groom
description: Write a PRD — problem before solution, evidence with paths, success with falsifiers, numbered rulings never renumbered, and a Sequencing section /issue-groom can consume. Use for "write a PRD", starting a new piece of product work, or when a design conversation has produced decisions that need a home before anyone builds.
---

# prd-groom

Input: **a problem worth building for** (a design conversation, a spike, a
problem found by using the product). Output: **one blessed PRD** at `docs/prds/prd-NN-<slug>.md` in
the target repo, its milestone registered, its Sequencing section ready for
`/issue-groom` to turn into issues. **`/research` feeds the Evidence section** —
each bullet's proof is a committed note, not a memory of reading one.
`/issue-groom` consumes the waves; `/pr-review` reviews what lands.

Portable by construction: **git and `gh` only.** Nothing here depends on the
repo's language, framework or build tool. If the repo already keeps
requirements documents somewhere else (`docs/specs/`, `rfcs/`, an epic
template), adopt **its** location and naming — the rules below travel, the
paths do not.

## Why the format is fixed, not a suggestion

The format earns its rigidity from one fact: **ruling citations are read from
code, not from the PRD.** In a repo with many PRDs, `prd-NN ruling N` can appear in doc
comments and test names many times. A comment reading
`prd-NN ruling N` has no compiler to catch it if the ruling moves or changes
meaning. Everything else follows from making those citations
safe forever:

> **Ruling numbers are load-bearing. Never renumber a ruling. Never reuse a PRD
> number.** A gap is permanent; a number is an identity, not a slot.

And one failure worth guarding against: **a PRD that is not on the default branch does
not exist.** A PRD can sit finished on a side branch and be reported nonexistent
by an agent that searched the trunk — the spec is real and invisible. A PRD
lands on the trunk the day it is blessed.

## 1. Claim the number

```sh
git fetch -q origin
git ls-tree -r --name-only origin/HEAD -- docs/prds/ | sed 's|.*/||' | grep -oE '^prd-[0-9]+' | sort -uV | tail -3
```

Next number = highest anywhere **including `done/`** + 1 — counted on the
**trunk**, never the working tree. A
checkout one merge behind the trunk can answer "next = prd-NN" while prd-NN
already exists on the trunk — the same side-branch blindness as the failure above,
now on the numbering side, where it **mints a collision instead of hiding a
spec**.

If `docs/prds/` does not exist, this repo has never had the standard: install
`reference/prd-template.md` from this skill as `docs/prds/README.md` first (seed
only — the repo's copy is canonical from that moment), then claim `prd-01`.

## 2. Evidence from the live repo, never from memory

```sh
git grep -n "<the symbol or behaviour at issue>" | head
```

Every Evidence bullet is `**<claim as a sentence>.** <proof>` where the proof is
a real path, symbol, issue number, or measurement. **A PRD whose evidence cannot
be clicked is an opinion wearing a template.** If the evidence needs gathering,
run **`/research`** first and commit the note — then cite the note, not the
memory of it. A hand-written markdown note in the repo satisfies the rule
identically; what matters is that it is committed and can be opened.

## 3. Draft in the fixed order

The section order is not negotiable; it is what makes many PRDs skimmable as
a set:

| section | the rule that makes it work |
|---|---|
| `# prd-NN — <name>: <thesis>` | title carries the claim, not the feature |
| `> **Status:** proposed …` | provenance and sequencing live here; add `**Kind: specifying**` ONLY if a stranger will build the surface without you in the room |
| `## Problem` | what is wrong, for whom, what it costs. **No solution here.** |
| `## Evidence` | bold claim + clickable proof, per bullet |
| `## Success` | numbered; each carries **"Not met while"** naming the state that falsifies it |
| `## Non-goals` | bold-lead bullets; closes with a **Rejected alternatives.** paragraph — *italic name* — why it loses, each |
| `## What already exists (do not rebuild)` | named modules/symbols the builder must reuse |
| `## Rulings` then flat `## Ruling N — <verdict>` | decision, then why, then how far it extends |
| `## The specification` | specifying PRDs only: six answers per `### SN` surface (below) |
| `## Sequencing (waves, each gated as ever)` | the groomable half — see §4 |
| `## Open questions` | each ends **"Open, not ruled."** — silence never implies agreement |

**Length is a feature.** Problem, Evidence, Success and Non-goals stay short
enough to read standing up. A rulings-only PRD stays short too, under about 100
lines. A PRD that marks itself `Kind: specifying` may be long, and then each
`### SN` surface answers six questions in order: what it shows and why · every
state (live, empty, loading, error, degraded) · the data source per field and
the honest gap where there is none · interactions and the keyboard path ·
**what would make it wrong** (one middot-separated line of failure modes) ·
acceptance criteria, **each line a test that could fail**, never a sentiment.

**Where a decision does NOT belong here:** a value, formula or visual form goes
to design notes (`docs/design-notes/` or wherever the repo keeps them);
structure that outlives the PRD (boundaries, contracts, formats) goes to a
decision record (`docs/adr/`, `docs/decisions/`). A ruling that turns
architectural links to the decision record rather than restating it — the PRD
text stays intact so existing citations keep resolving.

## 4. Write Sequencing so `/issue-groom` can consume it

The waves ARE the backlog's shape. Grammar, shared across the set of PRDs:

- Open with the **cross-document fence preamble**: territory this PRD refuses
  ("`<path>` is prd-NN's territory; no wave of this PRD enters it") and what it
  consumes ("every wave consumes prd-NN wave 1's tokens and follows it").
- **Wave 0** exists only for operator acts — booked, not skipped, and **not
  dispatchable to an agent**.
- **Wave 1 is the Keystone**: additive, zero-claimant, everything downstream
  consumes it.
- Later waves say **"Parallel, fenced apart:"** with middot-separated items —
  each item must be fence-able against its siblings, because `/issue-groom` will
  hold it to that.
- Sweeps (repo-wide adoptions, renames) come **last** — a sweep that runs
  earlier re-lays ground the other waves are about to dig.
- Close with **"Unfiled work implied, described not numbered:"** — honesty about
  the tail without minting phantom issues.

Name **paths**, not commands. A Sequencing section that says "wave 3 makes
`npm run build` pass" ages the document into one repo; "wave 3 makes the
packaging gate pass" does not.

## 5. Bless, then board

```sh
gh api "repos/{owner}/{repo}/milestones" -f title="prd<NN>" -f description="<thesis>"
```

**PRDs are blessed docs before they are backlogs, backlogs before they are
fleets.** The operator blesses the document — in session, by name, recorded in
the Status line — **before** the milestone exists and before `/issue-groom`
runs. A milestone created for an unblessed PRD is work queued on a decision
nobody made.

Commit the PRD to the trunk the same session it is blessed (the side-branch failure
above). One commit, in the repo's own voice — check `git log --oneline -20`
rather than assuming a convention.

## 6. Amending later — the only lawful edits

- **A new numbered ruling that names the one it changes** — *"Ruling N — the
  feature X is CUT (operator amendment, <date>)"*.
- **A dated amendment note under the ruling it amends**, keeping the original
  reasoning visible — the superseded half stays because it is the substance.
- **A bottom-appended `## Amendment — <name> (<source>, landed <date>)`.**
- Open questions are answered **in place**: `— ANSWERED (<source>, <date>):`
  followed by the answer and where it landed. Never deleted.
- Ship-out: move the file to `docs/prds/done/`, swap `Status:` for
  `> **Outcome:** shipped.` (or `superseded by …`), and, if the repo keeps a roadmap, update its line.

## Standing rules

| Rule | Why |
|---|---|
| Never renumber or reuse a ruling or PRD number | many uncompiled citations in a repo with many PRDs |
| Problem section contains no solution | the boundary every strong template draws; scope arguments die here |
| Every Success item has a falsifier | demoable is acceptable; silence is not |
| Bless before backlog | a milestone on an unblessed PRD queues work on a decision nobody made |
| Land the PRD on the trunk the day it is blessed | a PRD can sit finished on a side branch and be reported nonexistent |
| Long means `Kind: specifying`, declared | so nobody mistakes length for drift |
| Cite paths and behaviours, never tool commands | the document outlives the toolchain |

## Anti-patterns

- **Written after the fact** — a document justifying work already decided.
- **PRD-as-spec** — the solution grows into a functional spec without declaring
  `Kind: specifying`, and the why is lost.
- **Never closed out** — frozen at kickoff, silently untrue thereafter; the
  Status line exists so a PRD is not silent about its own fate.
- **Decisions buried in the PRD** — architectural rationale invisible to the
  engineer who needs it later; extract to a decision record and link.
- **Evidence from memory** — a bullet with no path, no number, no note.
- **A Sequencing section that names activities instead of facts** — waves groom
  into issues titled `<milestone> w<N>: <what becomes true>`; write the waves in
  that voice from the start.
