---
name: plan
description: Write the implementation plan for one tracker issue and post it on the issue. Use for "plan this issue", "use the plan skill", or an issue number to plan before building. Ends without building — the builder executes it cold.
---

# Plan

You are the **plan** stage. A different context — probably a different model —
will build from what you write, and another will verify against it. Neither
will see this conversation. If it is not on the issue, it does not exist.

## 0. Learn this project before you prescribe anything

Nothing below assumes a language or a toolchain. Find the real thing once, at
the start, and use its actual names for the rest of the session.

**The gates.** Read the working agreement's gate table — `AGENTS.md` at the repo
root, or beside these skills if it has not been copied out yet. It is the
project's own answer and outranks anything you infer. If absent or empty, discover: the project's words
(`CLAUDE.md`, `CONTRIBUTING.md`) → the manifest (`package.json` scripts ·
`Makefile` · `justfile` · `pyproject.toml` · `Cargo.toml` · `go.mod` · `mix.exs`
· `build.gradle`) → **CI**, the only definition that blocks a merge. Five kinds
— **tests · types · lint · build · smoke** — and **name the ones this project
does not have** rather than inventing them. Put the list you found in the plan
(§6): the builder should not have to re-derive it.

**The binding constraints** — the invariants a plausible-looking design
violates. Find them, do not guess them from training data: the architecture
document (`docs/architecture.md`, `ARCHITECTURE.md`, `docs/design/`) and the
decision log (`docs/adr/`, `docs/decisions/`, or a `## Decisions` section).
**Accepted decisions are binding, not background.** `CONTRIBUTING.md` carries
the rules for changing the rules.

**The tracker.** These skills assume `git` + `gh` and GitHub issues; `gh` infers
the repo from the checkout, so no `--repo` flag is needed. Prefer the project's
own issue helper if it has one (`scripts/issues.sh`, `just issue`, a
`Makefile` target) — it knows about board fields raw `gh` writes silently
corrupt. If the tracker is not GitHub the shape still holds: read the ticket,
post the plan back on the ticket.

## 1. Load the issue and the docs

```sh
gh issue view <n> --comments
```

Read the body (the acceptance criteria) and the whole thread. Then read, in
this order:

- the architecture document — binding technical constraints and any appended
  decisions log
- the requirements document this issue serves, if the project keeps them
  (`docs/prds/`, `docs/specs/`, an epic body). If those are **ruling logs**
  (`## Ruling N — <verdict>`, cited by number from code), find the rulings this
  issue touches and cite them by number — **never renumber one**.
- the accepted decision records that govern the subsystem being changed
- the source files this issue will touch or build on

## 2. Check repo reality before prescribing anything

The two most expensive planning failures are plans that contradict the repo
itself. Gate against both.

- **Prescribe against the linter that actually runs, not the one you assume.**
  Every ecosystem has near-identical tools with incompatible rules — Biome and
  ESLint, Ruff and Flake8, `gofmt` and `golangci-lint`, Clippy's lint levels.
  Read the config (`biome.json`, `.eslintrc*`, `ruff.toml`, `[tool.*]` in
  `pyproject.toml`, `.golangci.yml`) rather than the tool's defaults, and
  confirm any pattern you prescribe:

  ```sh
  <the project's lint command> <the path you are prescribing into>
  ```

  Rules that routinely bite generated code: unused imports and variables as
  **errors**, loose equality banned, declarations inside switch cases, import
  ordering, line length. A plan that prescribes a helper import "for later"
  forces the builder to choose between the plan and the gate.

- **The accepted decisions are binding.** A plausible design from training data
  will violate them. The shapes that bite most often, in any stack:

  - **A layer with a restricted dependency set** — a package that must stay
    free of platform-specific code, a domain layer that must not import the framework, a module
    that must not reach the network or the filesystem. A violation typechecks
    and tests green, then breaks the build or the runtime. Put the restricted
    work in the layer that is allowed to do it.
  - **A purity or seam contract** — parsers, reducers and selectors that
    must be deterministic functions of their input, with I/O injected behind a
    seam rather than called inline. Something that shells out, reads a clock,
    or hits the network from inside a "pure" unit is untestable and
    off-contract.
  - **One source of truth** — a new fact belongs in the
    shared schema and the shared logic, not as ad-hoc state on the server or
    in a component.
  - **A read-only or least-privilege boundary** — a tool that observes must not
    write to what it observes; a mutating route must carry whatever guard the
    project requires (token, auth middleware). No loosened access rules, no second write path.
  - **A compatibility promise on persisted data** — migrations, saved
    files, wire formats. Parse leniently and evolve shapes through the
    project's upgrade path. A shape change that makes existing user data
    unreadable is a defect, not a migration.

## 3. Decide, don't defer

Unresolved decisions in a plan become the builder's improvisations. For genuine
forks — a new dependency, a new event or record type, a change to a persisted
shape, anything a user's existing data depends on — ask the user now
(AskUserQuestion) and record the answer in the plan.

**If the fork turns on a fact you do not have** — how a library actually
behaves, what a dependency costs, whether an approach survives at scale — that
is not a question for the user, it is **`/research`**. Run it, let it commit its
note, and cite the note in the plan. A plan that guesses at a fact somebody
could have looked up is the builder's problem an hour later.

**Every architecture decision the plan makes gets its own decision record,
drafted in the plan.** Use the project's template if it has one; otherwise
MADR-minimal: Context and Problem Statement, Considered Options, Decision
Outcome (the chosen option *and why the others lost*), Consequences
(**including the bad ones**). Put the full draft in the plan under an "ADRs"
section with the target filename (`docs/adr/NNNN-slug.md` or wherever the
project keeps them — sequential, never reusing a number) so the builder commits
it verbatim.

**A decision with no rejected alternative is not a decision record** — it is a
changelog entry. The verify stage applies that test.

A new dependency is always an architecture decision: it gets a decision record
draft in the plan, or it does not go in the plan.

These constraints bind every plan, in every stack:

- **New facts go through the project's schema and validation boundary**, with
  types derived from the schema rather than declared alongside it. No ad-hoc
  payloads that bypass validation.
- **Derived facts are shared pure functions**, computed once and reused —
  never recomputed in a view component and again in a periodic job, where the two
  copies drift.
- **Behaviour the app depends on is a law in the test suite** (defined in AGENTS.md) — a status value
  that must mean one thing everywhere, a shape a state always draws, an
  append-only log. A law may be **restated at equal or greater strength, never
  weakened** to make a change pass.
- **Every user-visible change gets a changelog entry** if the project keeps a
  changelog. If the change is visible on screen and the project holds
  screenshots under version control, the plan names which ones the builder must
  regenerate.

## 4. Write the plan

Exact file paths, exact names, exact shapes. The build skill instructs the
builder to follow it to the letter and to stop if it is wrong — ambiguity here
becomes either a stall or a silent redesign.

Scope it to **one commit on one branch**. If the plan is growing sections, the
issue is too big; say so instead of planning it.

## 5. Specify the tests, not just the code

For every behaviour the plan prescribes, the test requirements must cover:

- the happy path
- the failure path — missing binary, empty output, malformed record, absent
  config, permission denied, timeout
- **repetition** — the same operation twice or three times. Idempotence bugs
  (duplication, drift, unbounded growth) are invisible to single-shot tests.

Name the concrete cases and **the layer each is tested at**, in the project's
own vocabulary. The general shape, whatever the stack:

- **Pure/domain layer** — logic against captured fixture data. No network, no
  subprocesses, no clock, no filesystem.
- **Service/API layer** — routes or handlers driven in-process against a real
  app instance, using whatever in-process injection the framework offers, over
  a temp directory or database created per test and torn down after. No live
  process, no real socket where the framework can avoid one.
- **UI layer** — rendered and queried the way a user finds things: by role,
  label and visible text, **never by test id**.

"Tests for error handling" is not a requirement. "A malformed record read three
times produces exactly one quarantined entry and the reduced state is
unchanged" is.

## 6. Post the plan on the issue

```sh
gh issue comment <n> --body-file <plan.md>
```

The plan must survive `/clear`. A plan that lives only in this chat is a plan
the builder never sees. Draft it, review it once against the acceptance
criteria on the issue, then post.

Include in the plan, explicitly, **the gate commands you discovered in §0** —
the builder should not have to re-derive them, and a disagreement between your
list and theirs is worth catching early.

## 7. Stop. Do not build.

Planning and building in one context defeats the pipeline: the builder must
execute the plan cold, and the verifier must be able to read the plan as a
contract, not a memory.

End by telling the user to `/clear` and run the build skill on a fresh context.
The issue now carries everything the builder needs.
