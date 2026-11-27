---
name: upgrade
description: Move a dependency, runtime or toolchain to a new version — one step at a time, reading the migration path, gates green between steps. Use for "upgrade X", "bump the dependency", "move to version N", "we're on an old version of", or a security advisory forcing a version.
---

# upgrade

Input: **a dependency, runtime or toolchain you already have, and a target
version.** Output: **that version in place, every gate green, and the breaking
changes accounted for in writing.**

`/research` answers *should we take this on*. This skill is the other job: you
already depend on it, and now it has to move. The two fail differently — an
adoption fails by choosing badly, an upgrade fails by **skipping the middle**.

> **You are not moving from your version to the target. You are moving through
> every version in between, and each one is entitled to break you.**

## 0. Establish the gates and the baseline

Read the working agreement's gate table — `AGENTS.md` at the repo root, or beside
these skills. If absent or empty, discover: the project's words → the manifest →
CI.

**Run every gate before you change anything, and write down the result.** You
will be comparing against this constantly, and a pre-existing failure attributed
to the upgrade costs an afternoon.

Record the **exact current version**, not the range in the manifest. The manifest
says what is allowed; the lockfile says what you actually have, and they are
routinely different.

## 1. Read the path between your version and the target

Not the target's release notes. **Every major version in between**, in order.

- **Changelog and migration guide** for each step. Maintainers write breaking
  changes there and nowhere else.
- **The deprecation policy**, if there is one — it tells you whether the next
  upgrade will hurt too.
- **The issue tracker** for the target version. People upgrading a week before
  you have already filed what breaks.

Write down, per version step: **what breaks, what is deprecated, what changed
behaviour silently.** That last category is the dangerous one — a default that
changed, an ordering that is no longer guaranteed, an error that is now a warning.
Those pass your tests and fail in production.

**If the project holds this dependency under a decision record**, read it. The
record may name constraints the upgrade violates — and if the new version
breaks something the record decided, that is an architecture decision, not a
version bump (§5).

## 2. Measure the blast radius before you start

```sh
git grep -n "<the package name or its imports>" | wc -l
git grep -rn "<each removed or renamed API from §1>"
```

**Count the call sites. Do not estimate them.** The count decides whether this is
one change or a wave, and it is the number people are most consistently wrong
about.

| radius | route |
|---|---|
| a handful of call sites, one area | **`/fix`** — issue, paragraph plan, one commit, verified |
| many call sites, or several areas | file the issue, then **`/plan`** |
| repo-wide adoption of a new API | groom it as a wave — and **sweeps go last**, because a sweep re-lays ground the other waves are about to dig |

**At most one dependency-changing issue per wave.** Two lanes touching the
lockfile collide at landing even with perfectly disjoint fences — the lockfile is
a coupling point no fence can see coming.

## 3. One version step at a time, gates green between each

Even when the target is three majors away. Especially then.

```sh
<bump to the NEXT major, not the target>
<install / sync>
<every gate>          # green before the next step
```

- **Never jump straight to the target** because "the tests pass". The tests
  passing across a three-major jump tells you the suite does not cover what
  changed — it is evidence about your tests, not about the upgrade.
- **Commit each step.** When something breaks two versions later you need to
  bisect, and you cannot bisect a single commit.
- **Read the warnings.** A deprecation warning in step one is the error in step
  two. Fix it while it is still a warning and the fix is cheap.
- **The lockfile moves with the manifest**, in the same commit, always. A manifest
  bump without its lockfile is a change that behaves differently on every machine.

## 4. Test what the changelog said would break

Your suite was written against the old version. It cannot know about the new one.

For each behavioural change from §1, **go and check it directly** — a scratch
probe if necessary — rather than trusting a green suite. A silently changed
default will not fail a test that never asserted the default.

Then run the gates that matter most for a version move:

- **The build/package gate**, always. It catches a transitive dependency that no
  longer resolves, a peer version conflict, a bundle that broke — none of which a
  passing suite can see.
- **The smoke.** Start the thing. A dependency can install, typecheck, test green
  and still fail at load.
- **Concurrency**, if the dependency touches anything shared. A quiet-machine
  green is not a green: a suite that passes alone can fail often when run
  concurrently.

## 5. Record it, if it is a decision

A routine patch bump is not an architecture decision. These are:

- a **major version** whose breaking changes you had to design around;
- a **replacement** — swapping one dependency for another;
- **dropping support** for a runtime, platform or version floor;
- any upgrade that **changes a contract** the architecture document describes.

Those get a record — **`/adr`** — naming the alternatives (staying put is always
one, and it is usually the rejected alternative worth stating) and the
consequences including the bad ones. Then the architecture document's decisions
log cites it, via **`/document`**.

**Every upgrade gets a changelog entry if a user could notice** — a version
floor, a dropped platform, a behaviour change. `/document` §3 has the test:
would a user notice without reading the diff?

## 6. When it breaks: revert, do not push through

An upgrade that has gone wrong is cheap to abandon and expensive to force.

- **Revert to the last green step.** You have one because §3 said to commit each
  step.
- **Say what blocked it, at which version step**, and file it. "We tried and it
  breaks at v5 because X" is a valuable, reusable finding — the next person does
  not repeat your afternoon.
- **Do not pin around it silently.** A transitive override or a version pin added
  to make an upgrade go through is a decision with consequences, and it belongs in
  a record, not in a lockfile nobody reads.
- If the blocker needs investigating rather than avoiding, that is **`/debug`**.

## Standing rules

| Rule | Why |
|---|---|
| Record the exact installed version, not the manifest range | they are routinely different |
| Read every major in between, not just the target | each one is entitled to break you |
| Write down what changed silently | changed defaults pass tests and fail in production |
| Count call sites, do not estimate | it decides whether this is a fix or a wave |
| One dependency-changing issue per wave | the lockfile collides even with disjoint fences |
| One version step at a time, gates green between | you cannot bisect a single commit |
| A clean three-major jump is evidence about your tests | not about the upgrade |
| Fix deprecation warnings while they are warnings | they are next version's errors |
| Lockfile moves with the manifest, same commit | otherwise it behaves differently per machine |
| Run the build and smoke gates, not just tests | resolution and load failures are invisible to a suite |
| Revert to the last green step, do not force it through | you kept the steps for exactly this |
| A major version or a replacement is a decision | it gets a record |

## Anti-patterns

- **The straight jump** to the newest version because the suite went green.
- **Reading only the target's release notes**, skipping the two majors in between.
- **Bumping the manifest without the lockfile**, so it works only where you are.
- **Ignoring deprecation warnings** because nothing is failing yet.
- **The silent pin** or transitive override added to force an upgrade through,
  with no record of why.
- **Upgrading several dependencies at once**, so nothing can be bisected when it
  breaks.
- **Trusting a green suite** for a version whose changelog you did not read.
- **Forcing it through** most of the way rather than reverting and reporting the
  blocker.
