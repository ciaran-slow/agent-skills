---
name: research
description: Research a technology, library, approach or dependency and write a sourced, cited note the repo keeps. Use for "research X", "look into X", "should we use X", "X vs Y", "is X worth adopting", "what's the right approach for", or when a plan or PRD needs evidence. Covers what it costs the codebase now and in a year; explains it in plain English for someone learning it.
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash
  - WebFetch
  - WebSearch
  - Write
  - Edit
---

# research

Input: **a question the codebase has to answer.** Output: **one committed note**
at `research/<topic>.md` — a verdict, its full justification, citations someone
else can check, and an explicit account of what this costs **now** and **in a
year**.

Upstream: a design conversation, a spike, a plan that hit an unknown.
Downstream: `prd-groom` cites the note as Evidence; `plan` cites it as a
constraint and drafts the decision record; `build` commits that record.

> **A note that lives only in this chat is not research.** It is a conversation
> that will be repeated in three months by someone who does not know it already
> happened.

## 0. Decide what kind of question this is — and whether it is already answered

| kind | the question | what settles it |
|---|---|---|
| **Adoption** | should we take on this dependency or technology? | §3's Now and Going-forward sections, not the feature list |
| **Approach** | how is this problem normally solved, and which shape fits us? | prior art plus our own constraints |
| **Behaviour** | how does this thing *actually* work? | primary sources, or **`/spike`** when no source can settle it |

**First, check it has not already been decided.** Search the decision log and
the requirements docs before searching the web:

```sh
ls docs/adr docs/decisions 2>/dev/null; git grep -rln "<the technology>" -- docs/
```

**Accepted decisions are binding, not background.** A question already ruled on
is a *lookup*, not research — answer it by citing the record and stop.
Re-researching it silently is how a note ends up recommending something the
architecture already rejected, with no mention that a rejection exists. If you
believe the ruling is now wrong, that is a **supersede** — say so explicitly,
and see §6.

## 1. Read the codebase before you read the internet

This is the step that separates a research note from a blog post. "X is good" is
not a finding; "X is good **for a repo shaped like this one**" is.

```sh
git grep -n "<the thing, or the problem it solves, or its neighbours>"
cat package.json pyproject.toml Cargo.toml go.mod 2>/dev/null   # what is already a dependency
```

Answer these four **in writing**, before the first search — they become the
note's "What the codebase does today" section:

1. **What does the repo already do here?** Existing dependency, hand-rolled
   version, prior attempt, dead code from a previous try.
2. **What has already been ruled?** Decision records, requirements-doc rulings,
   `CONTRIBUTING.md`.
3. **What constrains the answer?** Runtime and its version floor · deploy target
   · supported platforms · a layer with a restricted dependency set · licence
   policy · offline or air-gapped requirements · the team's existing skills.
4. **Who pays if this is wrong?** The person who has to rip it out. Name what
   they would have to touch.

A question researched without §1 produces an answer that is true in general and
wrong here.

## 2. Sources — the ladder, and citing so the citation survives

Work down this ladder and **stop at the highest rung that answers the
question**:

1. **Official documentation for the exact version in question.**
2. **The source itself** — the repository, the type signatures, the tests. The
   tests are the honest specification.
3. **Release notes, changelog, migration guide** — the only place breaking
   changes are stated plainly.
4. **Specifications and RFCs**, where the thing implements one.
5. **The issue tracker** — open bugs, and maintainers answering in their own
   words. An unanswered issue from two years ago is itself a finding.
6. **Reputable secondary** — a named engineer's write-up, last and labelled.

**Never cite secondary for a fact the primary states.** If a blog post and the
docs disagree, the docs win and the disagreement is worth a line in the note.

### Citation format

Every citation names **what it supports**. A bare link at the end of a paragraph
is decoration, not evidence.

```markdown
- **<Claim, as a full sentence.>**
  [<Title>](<url>) — <publisher/project>, <version or date accessed>.
```

### The rules that keep a citation true later

- **Version- and date-stamp every claim.** "As of <date>, v<N>" — docs move,
  behaviour changes, and an undated claim silently becomes a lie.
- **Link the official documentation wherever one exists**, even when you learned
  the fact elsewhere. The reader needs somewhere to go that will still be there.
- **Cite by stable anchor — a heading, a section name, a symbol — never by line
  number or position.** A citation pinned to a number, for a file that moves,
  rots by construction; the worst case drifts *back* into correctness later, so
  spot-checking it says "fine". See `AGENTS-REFERENCE.md`, "Citing CI, and why line numbers rot".
- **Quotation marks are a promise of verbatim text — do not make that promise
  using a tool that cannot keep it.** A fetch tool that runs a page through
  another model before returning it hands back *that model's paraphrase*, even
  when asked to quote directly, and even when it returns the paraphrase inside
  quotation marks. Before putting quotation marks around anything, either
  confirm the exact string against the raw page or source text yourself, or drop
  the marks and write it as a plain paraphrase.
- **Label the provenance of every non-trivial claim**: `measured` (you ran it),
  `documented` (a primary source says it), `inferred` (you reasoned it from
  something documented), or `from training data` — which is allowed, must be
  labelled, and is **stale by construction**. Prefer to verify it instead.
- **"I could not verify this" is a finding, not a gap to paper over.** So is
  "the documentation does not say".

## 3. Implications — now, and going forward

**This is why the skill exists.** A feature list is not research. The question is
always what this does to *this codebase*, on day one and in a year.

### Now — what changes the day it lands

- **Which files and layers get touched**, and whether any of them is a layer
  with a restricted dependency set. A dependency that cannot legally sit in the
  layer that needs it is a blocker, not a trade-off.
- **The manifest and the lockfile.** Any dependency change rewrites the
  lockfile, which is why at most one dependency-adding issue ships per wave.
- **Build and CI** — new steps, new toolchain requirement, added minutes.
- **Size** — bundle, image, install footprint, cold start.
- **What breaks, and how many call sites** must change. Count them; do not
  estimate.
- **Does it contradict an accepted decision?** If yes, stop describing it as a
  trade-off and describe it as a supersede (§6).

### Going forward — what it costs in a year

| dimension | the question | how to check it |
|---|---|---|
| **Reversibility** | one-way door or two-way? | count the files that would mention it after adoption — that is the cost of backing out |
| **Maintenance** | who maintains it, and what happens if they stop? | commit cadence, release history, number of active contributors, funding or corporate backing |
| **Compatibility trajectory** | what does it break, and how often? | major versions in the changelog, whether a deprecation policy or LTS is stated in writing |
| **Lock-in shape** | how much of *our* code takes *its* shape? | does it own the entry point, the data model, the types, the test harness? |
| **Ceiling** | what happens at ten times the load, data or team size? | documented limits, and open issues filed by people already there |
| **Supply chain** | licence, transitive dependency count, known advisories | the licence file (not the README's claim about it), the dependency tree, the advisory database |
| **Exit** | if it dies, what replaces it? | is there a second implementation of the same interface, or is this the only one? |

**Reversibility is the dimension most often skipped and the most expensive when
it is wrong.** A two-way door chosen carelessly costs an afternoon. A one-way
door chosen carelessly *is* the architecture, and the note that failed to say so
is where it happened.

**Name what this forecloses.** Every adoption makes some later decision harder.
A note that lists only what becomes possible has described half the change.

## 4. Write it for someone who is learning

The reader is deciding whether to adopt something they do not yet know. Official
documentation is written for people who have already chosen it; **the note is
for the person choosing.**

- **Lead with the answer.** The verdict is in the first three lines. Reasoning
  after, not before.
- **Define jargon on first use, inline.** A link is not a definition. If the
  reader has to leave the note to understand the note, the note failed.
- **Spell out the acronym the first time** — every time, in every note.
- **One idea per paragraph. Short sentences.** Prose density is not rigour.
- **Prefer a worked example to a description.** Five lines showing what the code
  actually looks like beats a paragraph about what the library "provides".
- **Say why it matters *here*.** "X does Y" is a fact. "X does Y, which for us
  means Z" is the note.
- **Delete the words that tell a learner they should already know this** —
  *simply, just, obviously, of course, trivially, merely, straightforward*. They
  carry no information and cost the reader confidence.
- **Write down what confused you.** If you had to read something twice, so will
  they. The confusion is content, not an admission — and it is usually the most
  useful paragraph in the note.
- **Analogies are welcome and must be labelled as analogies**, with the point
  where the analogy breaks named in the same breath.
- **Explain the thing the documentation assumes.** The unstated prerequisite is
  where a learner actually gets stuck.

## 5. The note

Write to `research/<topic>.md` in the repository being worked in — kebab-case
`<topic>`, and use the repo's existing convention if it already has one
(`docs/research/`, `notes/`). Not this skill's directory.

```markdown
# <topic>

**Question.** <the one sentence this note answers>

**Verdict.** <the answer, in two or three sentences, with the recommendation>

**Researched** <date> against <name and version of what you looked at>.

## In one paragraph, for someone new to this

<what the thing is, what problem it solves, and the one sentence of context the
official docs assume you already have>

## What the codebase does today

<the answers from §1 — what exists, what is already ruled, what constrains this>

## Findings

- **<Claim, as a full sentence.>** `documented`
  [<Title>](<url>) — <project>, v<N>, accessed <date>.
- **<Claim.>** `measured` — <what you ran, and what it printed>

## Implications now

<files, layers, manifest, build, CI, size, breakage, call-site count>

## Implications going forward

<reversibility · maintenance · compatibility · lock-in · ceiling · supply chain
· exit — and what this forecloses>

## Options

| option | for | against | reversible? |
|---|---|---|---|
| <the recommendation, first> | | | |
| <the runner-up, and why it loses> | | | |
| <do nothing — always list it> | | | |

## What would change this conclusion

<the specific facts that, if untrue, flip the recommendation>

## What I did not check

<honestly>

## Open questions

- <question> — <why the sources did not settle it>

## Sources

<every source, with date accessed>
```

**A note with no open questions is a summary, not research.** **A note with no
"what would change this conclusion" is an advert.** **A recommendation with no
rejected alternative is not a recommendation** — the same test the decision log
applies.

**Keep it short enough to reread.** Five short accurate notes beat one long one.
Length is not thoroughness; the Options table and the two Implications sections
are where thoroughness actually lives.

## 6. Commit it, then hand off

```sh
git add research/<topic>.md
git commit -m "docs(research): <topic>"
```

- **`prd-groom` cites the note, not the memory of it.** An Evidence bullet needs
  a proof that can be clicked; that is what committing buys.
- **If the research settles an architecture decision, the decision does not live
  here.** The note is the *evidence*; the decision belongs in a decision record —
  drafted by `plan` when it arises inside a plan, or written by **`/adr`** when it
  does not. A note is not binding and nothing checks it against the code.
- **If it supersedes an accepted decision**, say so in the verdict line by name
  and number. The log is append-only: a changed mind gets a new record that
  names the one it replaces, never an edit to the accepted one.
- **If the question turned out to be already answered**, say that, cite the
  record, and stop. That is a successful research pass and it costs a few minutes.

## Standing rules

| Rule | Why |
|---|---|
| Read the codebase before the internet | research untethered from the repo produces a blog post |
| Check the decision log first | a question already ruled on is a lookup, not research |
| Never cite secondary for a fact the primary states | and record it when they disagree |
| Date and version every claim | an undated claim silently becomes a lie |
| Cite by stable anchor, never line number | a numeric citation rots by construction |
| No quotation marks you have not verified verbatim | a paraphrasing fetch tool cannot keep that promise |
| Label provenance: measured / documented / inferred / training data | the reader must know which claims can be checked |
| Count call sites, do not estimate them | reversibility is the expensive dimension |
| Always list "do nothing" as an option | it is frequently the right one and is otherwise never considered |
| Say what you did not check | an unchecked area is a fact the reader needs |
| Commit the note | a note that survives only the chat did not happen |

## Anti-patterns

- **The feature list.** Everything the tool can do, nothing about what it costs
  us. The vendor already wrote that page.
- **The verdict with no rejected alternative** — and no "do nothing" row.
- **Citations as decoration** — a row of links at the bottom, none of them tied
  to a specific claim.
- **Confident recall.** Stating a version number, an API signature or a limit
  from training data without labelling it or checking it. This is the single
  most common way a research note becomes wrong.
- **Quotation marks around a paraphrase.**
- **Writing for someone who already agrees** — jargon undefined, prerequisites
  assumed, the confusing part quietly omitted.
- **Researching a settled question** without noticing it was settled, and
  recommending against an accepted decision as though it did not exist.
- **Putting the decision in the note** instead of in a decision record, where
  something will actually hold the code to it.
