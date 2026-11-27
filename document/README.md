# document

You give it something that needs writing down, or a document that has gone out of date. You get a committed document that is true and can be checked.

## What it does

It writes and updates every kind of project document. Each has one reader and one job.

- The architecture document: the file that says how the system is built today. It matters most.
- The README, for someone who just cloned the project.
- CONTRIBUTING, the rules for changing the project.
- Runbooks: step-by-step guides for handling an alert or failure.
- API reference, onboarding guides and similar documents.
- The changelog, the list of changes grouped by release, and the screenshots.

Other skills rely on these. `/plan`, `/build`, `/verify` and `/research` treat the architecture document as binding. `/verify` fails a change for a missing changelog entry or a stale screenshot.

## When to use it

- Someone asks you to "write docs for" something, or to write a README or runbook.
- A document has drifted. That means it no longer matches the code.
- A change needs a changelog entry or new screenshots.
- Do not use it to record why a decision was made. That goes to `/adr`.

## How it works

1. It looks at which documents already exist. It fixes the existing one rather than adding a second.
2. It picks the document type and who will read it.
3. For the architecture document, it writes only what is true now. That means the main parts, what each may use, and how data flows. It also covers who may change what, and which saved data must keep working.
4. It adds one-line entries to a decisions log that cite the decision record.
5. Every claim in the architecture document must be checkable. It points at code, states a rule a reviewer can apply, or is covered by a test.
6. To keep that document current, it checks each claim against the code. It reports drift and does not quietly rewrite a claim the code contradicts.
7. If there is no architecture document, it starts from a template. Anything it cannot verify is marked unknown.
8. The changelog entry goes under the unreleased heading, in the same commit as the change, in the user's words.
9. For screenshots, it runs the project's own generator. A generator is a script or test that makes the images. It does not make images by hand.
10. It commits the document. If it finds a decision while writing, it hands that to `/adr`.

## Writing rules

- Write for a reader who is stuck. Lead with what the thing is.
- Make every command copy-pasteable, with its expected output.
- Avoid words like "simply", "just" and "obviously".
- Cite file paths and behaviours, not tool commands.
- Never cite line numbers.
- Never state a version from memory.

## What you get

- A committed document, kept with the code change it describes.
- A report of drift or of claims it could not verify.
- A note saying so if screenshots are stale and no generator exists.

## Before and after

- Before: no single skill always comes first. It can be used from any stage.
- Related: `/adr` records decisions, and `/release` turns the unreleased changelog entries into a version.

## Learn more

- [SKILL.md](SKILL.md)
- [reference/architecture-template.md](reference/architecture-template.md)
- `AGENTS-REFERENCE.md` (at the project root)
- Unfamiliar words? See [the glossary](../GLOSSARY.md).
