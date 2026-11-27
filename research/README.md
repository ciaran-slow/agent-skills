# research

Give it a question about a tool, library or approach. It writes a sourced note that the repo keeps.

## What it does

It answers a question the codebase has to settle, such as "should we use X?" or "X vs Y". It reads your own code first, then checks outside sources. The note gives a verdict, the evidence behind it, and what the choice costs now and in a year. It is written for someone who is still learning the topic.

## When to use it

- You are asked to "research X", "look into X" or compare two options.
- You are deciding whether to adopt a dependency or technology.
- A plan or product requirements document (a PRD) needs evidence.
- You want to know how something really works, using primary sources.

Primary sources are the official docs and the code itself. Not for questions the project has already decided. Those are a lookup: cite the existing decision record and stop. A decision record is a short numbered note that records one design choice. If no source can settle a question about behaviour, use `/spike` instead.

## How it works

1. Decide the kind of question.
   - Adoption: should we use it?
   - Approach: how do others solve this problem?
   - Behaviour: how does it really work?
2. Check the decision log first. Accepted decisions are binding, which means they must be obeyed.
3. If an accepted decision now looks wrong, say so. The verdict line names that decision by name and number. That starts a supersede, where a new record replaces the old one.
4. Read the codebase before searching the web. Answer four written questions: what exists, what is ruled, what constrains the answer, and who pays if it is wrong.
5. Gather sources from the strongest kind down. Stop at the highest rung that answers the question.
   - Official docs for the exact version.
   - The source code and its tests.
   - Release notes and migration guides.
   - Specifications.
   - The issue tracker.
   - Reputable write-ups, last.
6. Never cite a secondary source for a fact the primary one states.
7. Cite each claim by a stable anchor, such as a heading, section or symbol. Never use a line number. Label how it is known: measured, documented, inferred or from training data.
8. Work out the effects now: files touched, dependencies, build, size and breakage.
9. Work out the effects later: how easy it is to undo, upkeep, limits and supply chain.
10. Also weigh lock-in, meaning how much of your code ends up shaped by the tool.
11. Write the note in plain language, with the verdict first. Commit it.

## What you get

One committed note at research/<topic>.md, or the repo's own research folder if it has one. Its main parts are:

- A one-paragraph summary for a newcomer.
- What the codebase does today.
- The verdict.
- Findings with citations, and effects now and later.
- An options table that always includes "do nothing".
- What would change the conclusion, what was not checked, and open questions.
- Sources.

The note is evidence, not a decision. If it settles an architecture choice, the decision goes in a decision record. `/plan` drafts those, or `/adr` writes one on its own.

## Before and after

- Research can be reached from any stage. A design conversation, a spike (`/spike`) or a plan that hit an unknown leads into it.
- After it, `/prd-groom` cites the note as evidence.
- `/plan` cites it as a constraint.
- `/adr` records a decision that the note supports.

## Learn more

- [SKILL.md](SKILL.md) has the full rules.
- `AGENTS.md` (at the project root) is the working agreement.

Unfamiliar words? See [the glossary](../GLOSSARY.md).
