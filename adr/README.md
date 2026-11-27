# adr

Give it a decision, and it writes a numbered decision record in the repo's log, or checks the log as it stands.

## What it does

A decision record (an ADR) is a numbered note kept in a folder of records. Each note covers one decision. It says what was decided, what else was considered, and what it costs.

This skill handles decisions that come up outside the normal plan-and-build flow. The log only grows. Old records are never rewritten, apart from one status line when a record is replaced.

A record's title states the decision, not the topic. "The API client never reads the database directly" is a good title. "Client design" is not.

## When to use it

- A decision was made in conversation and nothing records it.
- An accepted record is now wrong and must be replaced.
- You want to check whether the log still matches the code.
- The repo has decisions but no log.

Inside the normal flow you do not need it. `/plan` drafts records and `/build` commits them.

## How it works

1. Pick the job: write a record, replace one, audit the log, or start a log.
2. Check it is a real decision. If you cannot name a rejected alternative and say why it lost, it is not one.
3. Find the existing log and match its style. If there is none, install the seed README from this skill's reference folder. That is a starter template file. Say plainly that you did so.
4. Claim the next number by counting on the trunk (the main branch that work is merged into), not your working copy. Numbers are never reused.
5. Write the record: context, options considered, the outcome and why the others lost, and the consequences, including the bad ones.
6. To replace a record, write a new one that names the old one. Add a single status line to the old record, and make the two point to each other.
7. When you write or replace a record, add a line to the decisions log in the architecture document. That is the file describing how the system is built today.
8. To audit, check for these: empty records, broken replacement chains (which record replaces which), and number problems. Also check for decisions with no record, records the code ignores, and a drifted architecture document. Report findings, most serious first. An audit reports and does not repair.

## What you get

- A new numbered record, ready to commit with the code it justifies.
- Or a one-line status change on an old record, plus its replacement.
- Or an audit report. An audit changes nothing.

## Before and after

- Before: any stage can call `/adr` when a decision needs recording.
- After: the decision is cited in the architecture document. The skills that follow that document read it as binding.
- Related: `/research` supplies the evidence a record can cite.
- Related: `/plan` and `/build` already cover decisions inside the pipeline.
- Related: `/document` handles bigger edits to the architecture document.

## Learn more

- [SKILL.md](SKILL.md)
- [reference/adr-log-README.md](reference/adr-log-README.md)
- `AGENTS.md` (at the project root)
- Unfamiliar words? See [the glossary](../GLOSSARY.md).
