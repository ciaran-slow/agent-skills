---
name: reader-concessions
description: Readability pass that edits prose, docs, code comments and slides/HTML artifacts so a human can skim and follow them. Use when the user asks to make something easier to read, less dense, friendlier, clearer for readers, "more human", or to add concessions for the reader, even if they don't name this skill. Invoke on demand only, not automatically on every response.
---

# Reader concessions

A "concession" is a deliberate bend away from what is easiest for the writer (or a machine) toward what is easiest for a person reading. Writers default to precision, completeness and compactness. Readers need orientation, rhythm and permission to skip. This skill applies those bends without changing what the text claims.

## Ground rules

- Preserve meaning. Never drop a caveat, number, or requirement to make something shorter. If a concession would lose information, move it (to a footnote, appendix, or later section) instead.
- Identify the reader first. Ask or infer: who reads this, what do they already know, what will they do with it? A concession for an exec skimming a deck differs from one for a new engineer reading a README.
- Follow the project's own conventions first (style guide, CLAUDE.md, existing voice, slide theme, code style). Where they conflict with the advice below, the project wins, because readers of that project expect its house style.
- Change the least that fixes the problem. Return the edited text, then a short list of what you changed and why, so the user can reject any concession.

## The pass

Work top-down; fixing sentences in a badly ordered document is wasted effort.

1. **Lead with the point.** First paragraph or slide answers "what is this and what do I need to do?" Context and history come after.
2. **Make it skimmable.** Descriptive headings (say the conclusion, not "Overview"), short paragraphs, lists for parallel items, tables for comparisons. Bold only what a skimmer must not miss.
3. **Simplify sentences.** One idea per sentence; prefer active voice and concrete verbs; cut hedges and filler. Split anything a reader must hold in their head across more than two clauses.
4. **Handle jargon.** Define a term on first use or replace it. Expand acronyms once. Keep terms consistent; do not rotate synonyms for the same thing.
5. **Show, don't only tell.** Add a small example, before/after, or diagram where an abstract rule appears.
6. **Respect attention.** Cut repetition, throat-clearing and tool-process narration ("I then ran..."). Keep what the reader needs to trust or act on the result.
7. **Accessibility basics.** Meaningful link text, alt text for images, don't rely on colour alone, sufficient contrast, adequate font size.

## By medium

**Prose and docs** — Put commands, decisions and warnings where the reader will look for them. Use numbered steps for procedures, and say the expected result of each.

**Code and comments** — Comments explain why, not what. Rename to remove the need for a comment when possible. Commit messages and PR descriptions: a one-line summary in plain words, then motivation, then notable risks. Do not reformat code beyond what was asked.

**Slides and artifacts** — One message per slide; the title states it. Large readable text, few words, no walls of bullets (move detail to speaker notes). Charts get a headline takeaway, labelled axes, and direct labels over legends. Check phone-width and dark-mode legibility for HTML.

## Output

Return the revised content first. Then add:

```
Concessions made:
- <change> — <why it helps this reader>
Kept as-is on purpose:
- <thing that looks hard to read but must stay precise, and why>
```

If the right fix needs information you lack (audience, purpose), ask one short question instead of guessing.
