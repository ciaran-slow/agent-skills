# Architecture

> **Seed only.** `/document` installs this as the repo's architecture document
> (`docs/architecture.md`, or `ARCHITECTURE.md`) when there is none. From that
> moment the repo's copy is canonical — improve it there.
>
> **Delete every bracketed prompt as you fill it in, and mark anything you could
> not verify as `UNKNOWN — not yet established`.** Several skills read this file and
> hold the code to it, so an invented invariant is worse than an absent one.

**This document says what is true now.** It does not say why — that is what the
decision records are for. If you find yourself explaining a trade-off here, the
explanation belongs in a record and this file should cite it.

## Shape

<[One paragraph: what this system is and what it does. Then the pieces, and how
a request or an event moves through them. A reader should be able to guess which
directory to open next.]>

## Diagram

<[Optional, and only if it shows something the prose cannot. A diagram earns its
place when the *shape* is the point — how a request moves, which way dependencies
point, where a boundary sits. It does not earn its place as a picture of the
directory tree.

Mermaid renders in most Markdown viewers and needs no tooling, so it stays
diffable and editable in review — unlike an exported image, which goes stale
invisibly because nobody can tell it no longer matches.]>

```mermaid
flowchart LR
  ui[UI layer] --> core[Domain / core]
  svc[Service layer] --> core
  svc --> store[(Persistence)]
  core -.->|must not depend on| svc
```

<[Delete this section if you have nothing a reader could not get from the text.
An inaccurate diagram is believed longer than inaccurate prose.]>

## Layers and their allowed dependencies

<[The section every automated reviewer reads. For each layer: what it holds, and
what it may NOT depend on. Be explicit about the restricted ones — a violation
usually compiles and tests green, then breaks the build or the runtime.]>

| layer | holds | may depend on | must never |
|---|---|---|---|
| `<path>` | | | |
| `<path>` | | | |

## Seams — what is pure, what does I/O

<[What is a deterministic function of its input, and what is injected. Name the
seam: how does a pure unit reach the outside world in tests and in production?]>

## Data and state

<[Where facts enter the system · what validates them at the boundary · where
derived values are computed, once · what is persisted and in what shape.]>

## Boundaries and privileges

<[Who may write to what. What is strictly read-only. What guard a mutating path
must carry. Any trust-boundary, token or auth requirement.]>

## Compatibility promises

<[Persisted shapes, wire formats, saved files, anything a user cannot recreate.
What must never become unreadable, and how a shape is allowed to evolve.]>

## Where the rules are enforced

<[For each invariant above: the test, lint rule, or CI job that catches a
violation — or "not enforced; reviewer only". Prefer a test to a paragraph, and
be honest about which rules have no gate. An unenforced rule is a rule that will
be broken.]>

| invariant | enforced by |
|---|---|
| | |

## Decisions log

<[One line per accepted decision record that changed this architecture, newest
last. **Cite, never restate** — a restated decision is a second copy that drifts
from the record.]>

- `NNNN` — <the decision, as a sentence>
