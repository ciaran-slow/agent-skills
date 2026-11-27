# Repo constraints — the shapes that bite in every stack

Read by the `build` skill's §4. These hold **regardless of what any individual
plan says**. They are deliberately stack-neutral: the project's own architecture
document and decision log carry the specifics, and those outrank this file.

Read them in that order — the architecture document, then the accepted decision
records, then this list as a checklist of what to look for.

## The eight

- **A layer with a restricted dependency set stays restricted.** A package that
  must stay browser-safe, a domain layer that must not import the framework, a
  module that must not touch the filesystem or the network. A violation
  typechecks and tests green, then breaks the build or the runtime. Put the
  restricted work in the layer that is allowed to do it.

- **Seams stay injected.** Anything the project defines as a pure fold, reducer
  or selector is a deterministic function of its input, with I/O injected behind
  a seam rather than called inline. No shelling out, no clock, no network from
  inside a unit the test strategy assumes is pure.

- **New facts go through the schema and its validation boundary**, and **derived
  facts are shared pure functions** — never recomputed in a component and again
  in a loop, where the two copies drift.

- **Least privilege at the edges.** A tool that observes writes nothing to what
  it observes. A mutating route registers whatever guard the project requires.
  No new trust boundary, no loosened access rules, no second write path.

- **Persisted data never rots.** Parse leniently and evolve shapes through the
  project's upgrade path. **Never make existing user data unreadable** — an
  unknown shape is upgraded or quarantined, never discarded.

- **Laws live in tests** — a law may be restated at equal or greater strength,
  never weakened to make a change pass.

- **User-visible change → changelog entry**, in whatever style the project
  keeps. Visible on screen → regenerate whatever screenshots the repo tracks.

- **New dependency = an architecture decision.** It gets a decision record
  (normally drafted in the plan), or it does not go in. See
  [`decision-records.md`](decision-records.md).

## Why these and not others

Each is a class the test suite cannot see. A restricted-layer violation compiles;
an impure "pure" unit passes until it is run twice; a recomputed derived fact
agrees with itself until one copy is edited; a persisted-shape change is green
against fixtures written the same day. **The gates catch what is broken now.
These catch what will be broken later**, which is why they bind independently of
any plan.
