# agent-skills

Nineteen skills for Claude Code. They split a software change into separate stages (plan, build, check), so the work is never checked by the session that wrote it. A person always does the final merge.

**The problem it solves.** When one AI session plans, builds and checks its own work, the check is only the same thinking repeated, so mistakes slip through. This pack gives each stage its own fresh session. The stages share only what is written down on the issue, and the check is meant to run on a different AI model.

**You'll need:** Claude Code, git, and a GitHub repository with the `gh` command-line tool installed. The skills work through GitHub issues and pull requests.

New to the words used here, such as wave, lane, fence or gate? See the [glossary](GLOSSARY.md).

## Quick start

Look before you install. This shows the whole plan and changes nothing:

```bash
./install.sh /path/to/your/repo --dry-run
```

Then install for real:

```bash
./install.sh /path/to/your/repo
```

That copies the skills, drops the working agreement (`AGENTS.md`) at the repo root, and adds `.claude/` to the target's `.git/info/exclude` so the pack does not dirty the tree.

Then run a skill by typing its name — `/research`, `/plan`, `/build`, `/verify`, `/pr-review` — or describe the task and let the description match.

## What it looks like

Here is one planned feature, start to finish. Each step is a skill you run by typing its name.

| Step | You run | What happens | You get |
|---|---|---|---|
| 1 | `/research` | Answers a question the docs or the code can settle, and cites its sources. Optional. | a committed note |
| 2 | `/prd-groom` | Writes down the problem, the evidence and a plan split into waves. You approve it. | a requirements document |
| 3 | `/issue-groom` | Turns one wave into issues. Each issue lists the files it may touch, so none overlap. | issues ready to build |
| 4 | `/dispatch` | Gives each issue its own lane, then runs plan, build and verify, each in a fresh session. | one checked branch per issue |
| 5 | `/open-wave-pr` | Gathers the checked branches into one pull request. | a pull request |
| 6 | `/pr-review` | Reviews it, runs the project's checks, waits for CI and reports whether it can land. | ready to merge, or sent back with findings |
| 7 | you | Merge it. The skills stop before this step. | the change, landed |

For a typo or a small bug you already understand, run `/fix` instead: one issue, a short plan, one commit, and still checked by a fresh session. See "Not everything is wave-shaped" below.

## How the stages fit together

The same path as a picture. Inside each lane, `plan`, `build` and `verify` each run in their own fresh session.

```mermaid
flowchart TD
    R(["research"]) --> P["prd-groom"]
    P --> IG["issue-groom"]
    IG --> D["dispatch"]

    subgraph LANE ["once per lane — three fresh contexts"]
        direction LR
        PL["plan"] --> B["build"] --> V["verify"]
    end

    D --> LANE
    LANE --> OW["open-wave-pr"]
    OW --> PRR["pr-review"]
    PRR --> M{{"merge — the operator, always"}}

    classDef op fill:#fff3cd,stroke:#b8860b,color:#000
    classDef lane fill:#eef6ff,stroke:#4a7ebb,color:#000
    class M op
    class PL,B,V lane
```

**The one rule the whole thing rests on:** each stage runs in a fresh context,
and nothing crosses between them except what is written on the issue.

```mermaid
flowchart LR
    subgraph c1 ["context 1"]
        PL["plan"]
    end
    subgraph c2 ["context 2"]
        B["build"]
    end
    subgraph c3 ["context 3 — a different model"]
        V["verify"]
    end

    PL -- "posts the plan" --> I[("the issue")]
    I -- "read cold" --> B
    B -- "posts the build report" --> I
    I -- "plan + report + diff" --> V
    V -- "posts the verdict" --> I

    classDef issue fill:#f6f8fa,stroke:#57606a,color:#000
    class I issue
```

If the planner also builds, the plan stops being a contract and becomes a
memory — and nothing can check the code against it afterwards. If the builder
also verifies, the code and the plan are the same thought. **The separation is
the product.**

## Not everything is wave-shaped

The path above is right for a planned body of work and absurd for a typo. Six
skills cover the rest, and they all rejoin the same pipeline:

```mermaid
flowchart TD
    DBG["debug<br/>cause unknown"] --> Q{"how big?"}
    RF["refactor<br/>shape wrong"] --> Q
    UP["upgrade<br/>version must move"] --> Q
    SP["spike<br/>docs can't answer"] --> RES["research"] --> PLAN["plan"]
    REL["release<br/>cut a version"] --> OPR{{"publish: the operator"}}

    Q -- "small, known" --> FIX["fix"]
    Q -- "needs design" --> PLAN

    FIX --> VER["verify"]
    PLAN --> BLD["build"] --> VER
    VER --> PRR["pr-review"]

    classDef op fill:#fff3cd,stroke:#b8860b,color:#000
    class OPR op
```

`fix` is the short route: an issue, a plan in a paragraph, one commit, its own
PR — **still verified by a fresh context on a different model.** What gets cut
is ceremony; the check never is.

## Three skills reachable from anywhere

```mermaid
flowchart TD
    ANY(["any stage"]) --> ADR["adr<br/>a decision nothing records"]
    ANY --> DOC["document<br/>a doc that has drifted"]
    ANY --> RES["research<br/>a fact nobody has"]
    RET["retro"] -.->|"edits"| SK[("skills, scripts,<br/>repo docs")]
    SK -.->|"improves"| ANY
```

`document` owns the **architecture document** — the file `plan`, `build`,
`verify` and `research` all read as binding authority, and which nothing else in
the pack would otherwise maintain.

## The skills

Each skill folder has its own `README.md`: a short, plain-English explanation of what the skill does and how it works. New to the words used here? See the [glossary](GLOSSARY.md).

**The pipeline**

| skill | stage | input → output |
|---|---|---|
| `research` | find out | a question the codebase must answer → a committed, cited note |
| `prd-groom` | shape the work | a problem → one blessed requirements doc with a Sequencing section |
| `issue-groom` | shape the backlog | a blessed doc → fenced, lint-proven issues, one batch per wave |
| `dispatch` | run the wave | a groomed wave → one worktree and one branch per lane, each verified |
| `plan` | design | one issue → an implementation plan posted **on the issue** |
| `build` | do | issue + plan → one commit on a lane branch, gated, reported |
| `verify` | check | a built lane → a verdict, on a different model, with evidence |
| `open-wave-pr` | assemble | verified lanes → one bundle PR per (milestone, wave) |
| `pr-review` | finish | a PR number → landed, or sent back with verified findings |

**Work that isn't wave-shaped**

| skill | when | input → output |
|---|---|---|
| `debug` | it's broken, cause unknown | a symptom → a reproduction, a named mechanism, a regression test |
| `fix` | small and already known | a contained change → one commit, one issue, still verified |
| `refactor` | shape wrong, behaviour right | → same behaviour, better shape, evidence it did not move |
| `spike` | docs can't answer it | a question → a committed finding; the code is deleted |
| `upgrade` | a version has to move | an old dependency → the new one in, gates green |
| `release` | time to ship | a ready trunk → a tag, a rolled changelog, a verified artifact |

**The written record**

| skill | when | input → output |
|---|---|---|
| `adr` | a decision needs recording | a decision → a numbered record; also supersedes and audits the log |
| `document` | a doc is missing or drifted | → a committed one that is true and checkable |
| `retro` | something went wrong | a session → durable changes to skills, scripts and repo docs |

**Outside the pipeline**

| skill | when | input → output |
|---|---|---|
| `reader-concessions` | text is too dense for a person to read | prose, docs, code comments or slides → the same content, easier to skim, with the concessions listed |

---

## Reference

The rest is detail. Each section is collapsed — open the one you need.

<details>
<summary><b>What “stack agnostic” means here</b></summary>


No skill assumes a language, framework, test runner or build tool. Where a
stack-bound skill would say `npm test`, these say: **find the gates, then run all of them.**

Each gate-running skill opens with a discovery section that reads, in order:

1. **The project's own words** — `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`
2. **The manifest** — `package.json` · `Makefile` · `justfile` ·
   `pyproject.toml` · `Cargo.toml` · `go.mod` · `mix.exs` · `build.gradle`
3. **CI** — `.github/workflows/*`, `.gitlab-ci.yml`, `Jenkinsfile`; the set of
   gates **and the order**, because most runners skip every later step on a leg
   once one fails

It looks for up to five kinds — **tests · types · lint · build · smoke** — and
requires the agent to **name the ones the project does not have** rather than
inventing them or silently crediting a build with gates that never ran.

The same move applies to architecture: instead of naming specific decision
records, the skills describe the *shapes* that bite in every stack — a layer
with a restricted dependency set, a purity/seam contract, a schema boundary, a
least-privilege edge, a compatibility promise on persisted data, laws encoded in
tests — and send the agent to the repo's own architecture doc and decision log
for the specifics.


</details>

<details>
<summary><b>Installing, updating, and doing it by hand</b></summary>


Run the installer from inside this folder. It copies the skills, drops the
working agreement at the repo root, and — the step people miss — adds `.claude/`
to the target's `.git/info/exclude` so the pack does not dirty the tree:

```bash
./install.sh /path/to/your/repo
```

Three things worth knowing:

- **`--dry-run` shows the whole plan and writes nothing.** Worth doing first on
  a repo you care about.
- **`--stage-agents` and `--agents-untracked`** are opposite choices for the two
  root docs: the first `git add`s them (stages; does not commit), the second
  excludes them.
- **`--agents-untracked` excludes `AGENTS.md` and `AGENTS-REFERENCE.md` too**, so
  the entire pack is yours alone and nothing is shared. Without it the two root
  docs are left for you to commit — the runbook is usually worth giving
  collaborators even when the toolkit is not.

Either way the installer tells you which state the repo ended in, because an
uncommitted, un-excluded `AGENTS.md` leaves the tree dirty and `lane-guard`
refuses every lane until you resolve it. It will not leave you silently blocked.

It is **idempotent** — re-run it to update an installed copy. Each skill
directory is removed and replaced, so a file deleted from the pack is deleted
from the project too. Skills in the target that this pack does not ship are left
alone and reported.

It never touches `.gitignore`. That file is tracked and shared; putting a
personal toolkit's path in it imposes your setup on everyone, which is the same
rule the pack states about tracked files describing the repo rather than your
laptop.

#### Doing it by hand instead

```bash
PROJECT=/path/to/your/repo
mkdir -p "$PROJECT/.claude/skills"
for d in */; do rm -rf "$PROJECT/.claude/skills/${d%/}"; cp -R "${d%/}" "$PROJECT/.claude/skills/"; done
cp GLOSSARY.md "$PROJECT/.claude/skills/"
cp AGENTS.md AGENTS-REFERENCE.md "$PROJECT/"
printf '.claude/\n' >> "$PROJECT/.git/info/exclude"
```

##### Why the by-hand version looks like that

**`${d%/}` strips the trailing slash.** `cp -R somedir/ dest/` copies the
*contents* of `somedir` into `dest`, which flattens all nineteen skills into one
directory. Without the strip you get a `.claude/skills/` full of loose
`SKILL.md` files and no skills at all — and it fails silently.

**`rm -rf` before each copy replaces rather than merges.** Copying over an
existing same-named skill overwrites `SKILL.md` but **leaves every stale extra
file behind** — an old `scripts/` helper, a reference file that no longer
applies — and the skill then reads as a mix of two versions. Removing first
makes the copy a replacement.

> **These skills are project-local, and they are the only ones the pipeline
> uses.** Every skill here references only the other eighteen in this folder —
> nothing is inherited from a user-level or personal skills directory, and
> nothing here should ever be installed into one. If the target repo already has
> a same-named skill, move it aside before installing: a copy does not consult,
> extend or merge with what was there, and leaving it means you do not know
> which of the two fired.

#### Updating an installed copy

Re-run the same command. It is idempotent, and the `rm -rf` means a file deleted
from the pack is deleted from the project too.


</details>

<details>
<summary><b>Adapting it to a project</b></summary>


Nothing is required — the skills work on a bare repo, discovering what they need
each session. But the pipeline is sharper when the project states its own rules.

**Fill in `AGENTS.md`'s gate table** once per repo: the commands for tests,
types, lint, build and smoke, plus the name of the landing script nobody may
run. That table is the first thing every skill reads, and filling it in stops
each session re-deriving the answer.

Make sure your agent loads it. Claude Code reads `CLAUDE.md`; if your setup does
not also pick up `AGENTS.md` on its own, add the import:

```markdown
<!-- CLAUDE.md -->
@AGENTS.md
```

Check once with `/context` that both appear under Memory files. If `AGENTS.md`
is not listed the import did not resolve, and your agent is working without any
of it — usually an external-import approval dialog declined once (it does not
re-prompt), or a worktree created before the import was added.

**Import `AGENTS.md` only, never `AGENTS-REFERENCE.md`.** The split is the point:

| file | size | loaded |
|---|---|---|
| `AGENTS.md` — the rules | a few thousand tokens | every session |
| `AGENTS-REFERENCE.md` — why each rule exists | a few thousand tokens | on demand, when a rule looks arbitrary |

If you have not copied `AGENTS.md` out to the repo root yet, the skills will
find it beside them; the root is simply where it belongs once you keep it.

Two other files the skills look for, both the project's own — and unlike the
gate table, **the pack can create and maintain both**:

- **An architecture document** — the binding constraints, with an appended
  decisions log. `plan`, `build`, `verify` and `research` all read it as
  authority. **`/document` seeds and maintains it**, and audits its claims
  against the code.
- **A decision log** (`docs/adr/`) — accepted records are binding, not
  background. `plan` drafts them, `build` commits them, `verify` fails a change
  that made an architecture decision without one, and **`/adr`** handles the
  rest: writing one for a decision made off the pipeline, superseding an accepted
  record, auditing the log, or seeding it in a repo that has none.

#### The rule that outranks any single skill

**The landing gate is the operator's step.** In most repos with this workflow
there is a script that is not a check — running it *is* the landing.
`open-wave-pr` and `dispatch` both name the shape and tell the agent to find it
before starting, and `AGENTS.md` records it as a standing prohibition. Keep that
rule wherever it lives.


</details>

<details>
<summary><b>The five scripts</b></summary>


Five, all portable (bash and git; `land.sh` also needs `gh`; no language runtime):

- **`build/scripts/lane-guard.sh <branch>`** — asserts you are in your own clean
  linked worktree, on the trunk or your own branch, with nobody else holding the
  branch, and warns when your base is stale. Asserts only; never creates or
  moves anything. `TRUNK=develop` to override trunk detection.
- **`pr-review/scripts/land.sh <pr>`** — merges the base into the PR branch in a
  disposable worktree, runs the project's own gates against the post-merge tree,
  waits for CI on the pushed merge commit (first for the checks to appear, since a fresh push shows none for a moment), and reports **LANDABLE**. Detects the
  runner (just · make · npm/pnpm/yarn/bun · cargo · go · uv/poetry/tox · mix ·
  gradle) and **names every gate it skipped**. Stops before the merge;
  `LAND_MERGE=1` opts in, for whoever has that authority.
- **`./install.sh <repo>`** — installs the pack into a project and initialises
  it: copies the skills, drops the working agreement, and adds `.claude/` to
  `.git/info/exclude` so the pack does not dirty the tree. `--dry-run` to
  preview, `--stage-agents` to `git add` the two root docs (stages, does not commit),
  `--agents-untracked` to keep the root docs yours too. Idempotent.
  A pack tool — not installed into a project.
- **`./check-self-contained.sh`** — proves the pack references nothing outside
  itself, in both directions: no reference to a skill that does not exist, and
  no skill nothing points at. Exits non-zero, so it can gate a commit. A pack
  tool — not installed into a project.
- **`issue-groom/reference/fence-lint.sh <issues…>`** — a seed, installed into
  the target repo. Hard-fails on vague fences, overlapping fences, and fences it
  could extract no paths from; warns on unowned coupling points.


</details>

<details>
<summary><b>Seeds vs skills</b></summary>


Some files here are **seeds**: `fence-lint.sh`, `coupling.example.txt`,
`issue-body-template.md`, `prd-template.md`. A skill installs them into a target
repo once, and from that moment **the repo's copy is canonical** — fixes land
there, not here.

The reason is a rule worth keeping: **skills are context an agent can ignore;
anything that must happen belongs to the repo's own enforcement.** A lint that
lives in a skill is a suggestion. A lint committed to the repo is a gate.


</details>

<details>
<summary><b>A note on the failure examples</b></summary>


The failure examples in this pack are illustrative: they describe failure shapes
and their mechanisms, not any particular project. A rule is kept because the
mechanism behind it is real, so if one gets in your way, check whether that
mechanism applies to how you work before changing it. The rationale for the
always-loaded rules lives in `AGENTS-REFERENCE.md`.


</details>

<details>
<summary><b>Working on the pack itself</b></summary>


- **Nothing here references anything outside this folder.** The nineteen skills
  are project-local and reference only each other: no user-level skill, no
  personal skills directory, no plugin. `./check-self-contained.sh` enforces that
  and exits non-zero, so it can gate a commit.
- **Stack-agnostic is the whole point.** No skill may name a language, test
  runner, linter or build tool as *the* one. Where a specific tool appears it is
  in a list of alternatives (`biome.json`, `.eslintrc*`, `ruff.toml`) or a
  cautionary counter-example. Real names live in `AGENTS.md`'s gate table and in
  each skill's §0 discovery.
- **Keep examples generic.** No proper nouns, no specific figures: describe
  the failure shape, its mechanism and what to run instead.
- **Seeds are one-way.** `fence-lint.sh`, `coupling.example.txt`,
  `issue-body-template.md` and `prd-template.md` install into a target repo once,
  and from that moment **the repo's copy is canonical**.
- **The five scripts need only bash and git (`land.sh` also needs `gh`)** — no language runtime, and they
  must run on a stock Mac, which means **bash 3.2**: no `${arr[@]}` on a
  possibly-empty array under `set -u`, no associative arrays, no `mapfile`.
  Check with `bash -n` and run against a real repo before committing.
- **A skill's frontmatter `name` must match its directory**, and its
  `description` carries the trigger phrases — that is what decides whether the
  skill fires at all.
- **Never reference a skill that is not a directory in this folder.** No
  user-level skill, no plugin, no "if your session has one". If a stage needs
  something the pack does not have, build it here.

  `./check-self-contained.sh` enforces exactly that, as five checks: every slash-command named in the docs resolves to a skill directory
  here · no file points outside the folder · no skill defers to something
  external · every skill directory has a `SKILL.md` whose `name` matches it ·
  and every skill is **reachable**, meaning some document outside its own
  directory names it. Run it before you commit a change to the pack — it exits
  non-zero, so it can gate one.

  Checks 1 and 5 point in opposite directions: 1 catches a reference to a skill
  that does not exist, 5 catches a skill nothing points at. Check 5 counts only
  **backticked** references, because half the skills are named after ordinary
  verbs — a bare-word search would pass on prose like "build the artifact" and
  prove nothing.

  The script is a maintenance tool and is deliberately **not** installed into a
  project: the install loop copies directories, and this is a file at the root.
- **Reference files are for what a skill needs sometimes.** `build/reference/`
  and `issue-groom/reference/` keep the invoked skill smaller; anything a skill
  needs *every* run belongs in `SKILL.md`.

</details>

