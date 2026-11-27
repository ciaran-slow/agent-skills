# spike

Give it a question the documentation cannot answer. It gives you a committed written answer. The throwaway code is deleted.

"Committed" means saved into the project's history.

## What it does

It builds a prototype: the smallest throwaway thing that settles one question, inside a fixed time box. Then it deletes the code and keeps only the finding. The answer is the product. The code is scaffolding, the temporary frame you take down afterwards.

## When to use it

- You want to try it and see, or build a prototype.
- You ask "can we even do this?"
- Research hit a question that sources cannot answer.
- If a source can answer it, use `/research` instead.

## How it works

1. Before any code, write three things: the question, a time box in hours, and what a "no" would look like. Check that the question is not already answered.
2. Make the question falsifiable. The answer must be a clear yes or no, or a number. "Can we use X?" does not qualify.
3. Build the smallest thing that answers it on its own branch, named `spike/<question>`. A branch is a separate line of work.
4. Use real data. That means the project's actual data, not made-up samples.
5. Skip tests, polish, review and error handling. Do not skip the branch. If the answer is a number, measure it and record the conditions.
6. Stop the moment you can answer. If the time box ends first, stop and report "inconclusive".
7. Delete the code in the same session. Remove the worktree first, then the branch, and delete any branch you pushed. Keep a fragment only if you name it and say where it went.
8. Write the finding as a note in the research folder, in the research note format.

The note puts the answer first. It records the time box and the time actually spent. It says how it was measured and what it did not show. It lists what it means now and going forward if the idea is adopted. Each claim is labelled measured or inferred.

## What you get

- A committed finding note.
- No leftover spike code. Nothing from the spike is reused. A yes is designed from scratch.

## Before and after

- `/research` answers questions from sources. When no source can answer, spike answers by building.
- The finding is a note that `/plan`, `/prd-groom` or `/adr` can then use. Use `/adr` if the answer is an architecture decision.
- The docs do not set a strict order beyond that. A no is a success. An inconclusive result says what would settle it.

## Learn more

- [SKILL.md](SKILL.md)
- `AGENTS.md` (at the project root)
- Unfamiliar words? See [the glossary](../GLOSSARY.md).
