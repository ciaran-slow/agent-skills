---
name: document
description: Write and maintain developer documentation — the architecture document above all, plus README, CONTRIBUTING, runbooks, API reference, onboarding, changelog and screenshots. Use for "write docs for", "document this", "write a README", "write a runbook", "the architecture doc is out of date", "add a changelog entry".
---

# document

Input: **a thing that needs writing down, or a document that has drifted.**
Output: **a committed document that is true, checkable, and written for the
person who is stuck.**

This skill exists because the rest of the pipeline **depends on documentation it
does not write**. the skills that read it include `plan`, `build`, `verify`, `research` and the working
agreement, and all treat the architecture document as binding. `verify`
fails a change for a missing changelog entry or a stale screenshot. Nothing else
here produces any of it.

## 0. Which document, and does it already exist?

```sh
ls README.md CONTRIBUTING.md CHANGELOG.md ARCHITECTURE.md 2>/dev/null
ls docs/ 2>/dev/null
```

**Match what exists before adding anything.** A second README-shaped file beside
the first is worse than an outdated one: now two documents disagree and neither
announces which is current. If a document has drifted, fix that document.

| document | its reader | its job |
|---|---|---|
| **Architecture document** | every agent and engineer changing the code | §1 — the load-bearing one |
| **README** | someone who just cloned it | §2 |
| **CONTRIBUTING** | someone about to open a PR | §2 |
| **Runbook** | someone at 3am with a page open | §2 |
| **API / reference** | someone calling it | §2 |
| **Onboarding** | someone in their first week | §2 |
| **Changelog & screenshots** | users, and `verify` | §3 |

## 1. The architecture document — the one the pipeline depends on

**It is the current-state picture. It is not a history and not a rationale.**

> The **architecture document** says what is true now.
> The **decision records** say why it became true, and what lost.

A reader asking "how does this work today" must never have to reconstruct it
from a chronological log of decisions. That division is why both exist.

### What belongs in it

- **The layers, and which may depend on which.** Name the restricted ones
  explicitly: the package that must stay browser-safe, the domain layer that must
  not import the framework, the module that must not touch the network. This is
  the section `plan`, `build` and `verify` all read.
- **The seams** — what is injected, what is pure, what is allowed to do I/O.
- **The data and state model** — where facts enter, what validates them, where
  derived values are computed once.
- **The boundaries** — who may write to what, what is read-only, what guards a
  mutating path.
- **Compatibility promises** — persisted shapes, wire formats, what may never
  become unreadable.
- **The decisions log** — an appended list of one-liners citing record numbers.
  **Cite, never restate**: a restated decision is a second copy that will drift
  from the record.

### What does not

Rationale goes to a decision record (`/adr`). A value or formula goes to a design
note. Product scope and behaviour go to the requirements document
(`/prd-groom`). How to run it goes to the README or a runbook.

### Every claim must be checkable

**A claim nobody can check rots invisibly.** For each sentence, one of these must
be true:

- it **points at code** — a path, a module, a symbol a reader can open; or
- it is **a rule a reviewer can apply** — "nothing in `<layer>` imports
  `<forbidden>`"; or
- it is **encoded as a test**, and says so.

**Prefer a test to a paragraph.** If an architectural claim can be asserted in
the suite, assert it there and let the document cite the test. A rule in prose is
a suggestion; a rule in the suite is a gate. That is the same reason this pack
installs its fence lint into the repo rather than describing it in a skill.

### Keeping it current

Two jobs, and the second is the one nobody does:

1. **Append to the decisions log** when a record lands, citing its number.
2. **Audit it against the code.** Walk the claims and check each one still holds.
   A document that was true a year ago and is now confidently wrong is worse than
   no document, because it is believed. Report drift the way `/verify` reports
   findings — most serious first, each naming the claim and the code that
   contradicts it — and **do not silently rewrite a claim the code contradicts**:
   either the code is wrong or the document is, and that is a decision, not a
   typo.

If the repo has no architecture document, seed
`reference/architecture-template.md` and say plainly that you created it. Fill
what you can verify from the code; **mark the rest as unknown rather than
guessing** — an invented invariant is worse than an absent one, because several
skills will hold the code to it.

## 2. The other documents — each with one reader and one job

**README** — for someone who just cloned it, in their first thirty seconds. What
this is, in one sentence. How to run it. How to test it. Where to look next.
Nothing else: a README that tries to be the manual buries the four things
everybody actually came for.

**CONTRIBUTING** — the rules for changing the rules. The gates and their exact
commands, the commit format, branch conventions, what review expects, how to
propose a decision. If the project uses this pack, most of that already lives in
`AGENTS.md`; **link it rather than copying it**, or the two will drift.

**Runbook** — for someone at 3am with an alert open, who did not write this and
will not read prose. Symptom → check → action. Every command copy-pasteable, with
its expected output shown so the reader knows whether it worked. No paragraph
they must parse under pressure. Name what to do when the runbook does not work.

**API / reference** — **generate it wherever the toolchain can.** Hand-write only
what generation cannot express: why this endpoint exists, what the error means in
practice, the ordering constraint the signature does not show. Hand-maintaining
what a generator could produce is how reference docs go stale.

**Onboarding** — the path, not the encyclopedia. A first task that actually
lands, in order, with the detour to the architecture document at the point it
becomes necessary. Name the things that will confuse them before they hit them.

## 3. Changelog and screenshots — what `verify` gates on

**Changelog.** Keep-a-Changelog style unless the repo does otherwise: entries
under `## [Unreleased]`, grouped Added / Changed / Fixed / Removed, oldest
release last.

- **The test for user-visible:** would a user notice without reading the diff? If
  yes, it needs an entry. A refactor with identical behaviour does not.
- **Write in the user's vocabulary, not the diff's.** e.g. "Fixed the dialog losing
  its selection when the window resized", never "fixed null deref in
  `useResize`" (illustrative). The reader does not have the file open.
- **One entry per user-visible change**, added in the same commit as the change.
  A changelog written at release time is a `git log` with worse recall.

At release time the `[Unreleased]` section becomes the version — that operation
belongs to **`/release`** §3, which also catches anything user-visible that never
got an entry. This skill owns the entries; that one owns the roll.

**Screenshots.** If the repo tracks screenshots and the change altered what is on
screen, regenerate the affected ones in the same change. **A stale screenshot is
worse than no screenshot, because it is believed** — and it is believed longer,
since nobody re-reads an image they have already seen.

**Find the project's own generator. Do not produce the image yourself.**

```sh
git log --oneline -5 -- <the screenshot directory>   # what last touched them, and how
git grep -rln 'screenshot\|snapshot\|toMatchImage\|percy\|playwright\|puppeteer'
```

Look, in this order, for: a **test** that writes images as a side effect · a
**script** in the manifest (`screenshots`, `docs:images`, a `Makefile` target) ·
a **CI job** that regenerates and commits them · a visual-snapshot tool with its
own update flag. Run **that**, and commit what it produces.

**A screenshot taken any other way is not the same artifact.** A different
renderer, viewport, font stack, device pixel ratio or theme produces an image
that differs in thousands of pixels from the one the project generates — so it
reads as a spurious diff, or worse, silently replaces a correct baseline with
one nothing else can reproduce.

**If the repo tracks screenshots but has no generator you can find, say so** —
in the report, naming the images the change invalidated. That is a finding about
the project, not a task to improvise around, and an honest "these are now stale
and I could not regenerate them" beats an image nobody can reproduce.

Note in the plan or the build report which ones you regenerated, and how.

## 4. Write for the reader who is stuck

They are not browsing. They hit something and came here for one answer.

- **Lead with what it is and what it is for**, in one sentence, before anything
  else.
- **Every command copy-pasteable, with its expected output.** A command with no
  expected output leaves the reader unable to tell success from silence.
- **Define jargon on first use, inline.** A link is not a definition. If the
  reader must leave the document to understand the document, it failed.
- **Spell out the acronym the first time.**
- **Delete the words that tell a reader they should already know this** —
  *simply, just, obviously, of course, trivially, straightforward*. They carry no
  information and cost confidence.
- **Say what it does *not* do.** The absent capability is what the reader is
  about to waste an hour discovering.
- **Write down what confused you.** If you had to read the code twice to write
  the paragraph, say which part was confusing — that is usually the most useful
  sentence in the document.
- **Show the shape.** One worked example beats three paragraphs describing it.

## 5. The rules that keep a document true

Each of these is a common failure; the long form is in
`AGENTS-REFERENCE.md`.

- **Cite paths and behaviours, never tool commands.** "The packaging gate" ages
  well; "`npm run build`" ages the document into one repo.
- **Cite by stable anchor — a heading, a symbol, a job name — never a line
  number.** A numeric citation rots by construction, and the worst case drifts
  *back* into correctness later, so spot-checking it says "fine".
- **A wrong pointer to a real command is worse than no pointer**, because the
  reader trusts it. A check must read the thing it claims to check; one that
  compares the wrong two things keeps printing a success message.
- **Date anything time-sensitive, and name the command that re-derives it.** A
  stated duration or figure should carry the command that re-derives it. A wrong
  number under an instruction not to check it is the most expensive shape.
- **Never state a version, limit or signature from recall.** Check it, or label
  it unverified.

## 6. Commit, then hand off

```sh
git add <the document> && git commit -m "docs(<area>): <what is now true>"
```

- A document changed **with** the code it describes ships in the same commit or
  PR. One that lands later has already been wrong in production.
- A **decision** discovered while writing belongs in a record, not a paragraph —
  hand it to `/adr`. Documentation describes; it does not decide.
- A **claim you could not verify** goes in the document marked unknown, and into
  the report. Do not resolve it by writing something plausible.

## Standing rules

| Rule | Why |
|---|---|
| Fix the existing document; never add a second | two documents that disagree, neither marked current |
| The architecture document says what is true now, not why | the why is a decision record; two copies drift |
| Every claim points at code, states a checkable rule, or is a test | an uncheckable claim rots invisibly |
| Prefer a test to a paragraph | prose is a suggestion; the suite is a gate |
| Mark unknowns as unknown | five skills will hold the code to an invented invariant |
| Never silently rewrite a claim the code contradicts | which side is wrong is a decision, not a typo |
| Generate reference docs where you can | hand-maintained generated content goes stale first |
| Cite paths and behaviours, not tool commands | the document outlives the toolchain |
| Cite by anchor, never line number | numeric citations rot by construction |
| Changelog entry in the same commit as the change | written at release time it is a worse `git log` |
| Regenerate the screenshot you invalidated | a stale image is believed longer than stale prose |

## Anti-patterns

- **The architecture document that is a decision history** — chronological, and
  no reader can extract the current state from it.
- **The invented invariant.** A plausible-sounding rule nobody checked, which the
  pipeline then enforces against the code.
- **The README that became the manual**, burying what it is, how to run it and
  how to test it.
- **The runbook written in prose** for someone who will read it under pressure.
- **CONTRIBUTING copied from the working agreement** instead of linking it, so
  the two drift and nobody knows which is binding.
- **The release-time changelog**, reconstructed from commits nobody remembers.
- **The stale screenshot**, believed for a year.
- **Documentation that decides.** A paragraph that quietly settles an
  architecture question no record covers.
