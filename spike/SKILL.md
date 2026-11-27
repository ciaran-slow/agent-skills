---
name: spike
description: Answer a question by building the smallest throwaway thing that settles it, inside a fixed time box, then delete the code and keep the finding. Use for "spike", "prototype", "try it and see", "can we even do this", or when research hits a question the docs cannot answer.
---

# spike

Input: **a question the documentation cannot answer.** Output: **a committed
finding.** The code is deleted.

`/research` answers questions from sources. Some questions have no source —
whether this library actually works against our data, whether this approach is
fast enough, whether two things integrate at all. Those are answered by building
the smallest thing that settles it.

> **The deliverable is the answer. The code is scaffolding, and scaffolding comes
> down.**

That sentence is the whole skill, and ignoring it is the only way a spike fails:
the prototype quietly becomes the implementation, and a long stretch of unreviewed,
untested, undesigned code ends up in the product because it was already there and
it already worked.

## 0. Write the question and the time box — before any code

Both, in writing, before you start. A spike without a written question becomes
open-ended exploration; a spike without a deadline becomes a project.

```markdown
Question: <the one thing this settles, phrased so the answer is yes/no or a number>
Time box: <hours>
Answer looks like: <what evidence would settle it either way>
```

- **The question must be falsifiable.** "Can we use X?" is not a spike question —
  it has no failing condition. "Can X process our largest fixture in under two
  seconds on this machine?" is.
- **Write down what a "no" looks like** before you start. Otherwise every result
  gets read as encouraging, because you have spent the afternoon on it.
- **The time box is real.** When it expires, you stop and report what you have —
  including "inconclusive". An inconclusive spike that cost a few hours is a
  successful spike; a day-long spike that drifted into building the thing is
  not.

**Check the question is not already answered** before spending anything: the
decision log, the requirements docs, and any existing research note. A question
already ruled on is a lookup.

## 1. Build the smallest thing that answers it

Everything you would normally do, you skip — deliberately, because this code is
going in the bin:

| skip | because |
|---|---|
| tests | you are not shipping it |
| error handling | the happy path answers the question |
| naming, structure, abstraction | nobody will read it |
| review | there is nothing to review |
| the fence, the plan, the issue | it is not part of the wave |

What you do **not** skip:

- **A branch of its own**, named so it is obviously disposable —
  `spike/<question>`. Never the trunk, never a lane branch that will be built on.
- **Real data.** A spike against a toy fixture answers a toy question. If the
  point is "does it handle our payloads", use the actual payloads.
- **Measuring, if the question is a number.** Record the machine, the input size
  and the method. A number with no conditions attached is not reusable; state the command that
  re-derives it.

**If you find yourself adding a test or tidying a name, stop.** That impulse is
the prototype trying to become the implementation.

## 2. Stop at the answer, not at the working version

The moment you can answer the question, **you are done** — even if the thing is
half-built, and especially if it is going well.

The failure here is subtle: a spike that works is fun, and the natural next
thought is "it nearly does the real job". It does not. It has no tests, no error
handling, no design and no review, and the reason it looks close is precisely
that all of those are missing.

## 3. Throw the code away — actually

```sh
git checkout <trunk>
git worktree remove <the spike worktree>   # first: git refuses to delete a branch checked out in a worktree
git branch -D spike/<question>          # and delete the remote branch if you pushed one
```

**Do it now, in the same session, before writing the note.** A spike branch left
alive is a spike branch that gets cherry-picked at late on a Friday.

If some fragment is genuinely worth keeping — a fixture, a captured payload, a
measurement script — **name it explicitly, move it somewhere it belongs, and say
so in the note.** That is a deliberate act, not the default. The default is
deletion.

## 4. Write the finding

The note is the entire output, and it goes where research notes go —
`research/<question>.md`, in the repo, committed. Use `/research`'s note format;
the fields that matter most here:

```markdown
# <question>

**Question.** <the falsifiable question from §0>
**Answer.** <yes / no / the number — first, before any reasoning>
**Spiked** <date>, time box <N>h, actually spent <M>h.

## How it was measured

<what you built, against what data, on what machine, with what method — enough
that someone else could redo it and get the same answer>

## What the spike showed

- **<Claim.>** `measured` — <the observation, with numbers where there are any>

## What it did not show

<the questions this spike deliberately did not answer, so nobody reads it wider
than it goes>

## Implications now and going forward

<if this were adopted: what changes on day one, and what it costs in a year —
reversibility, maintenance, lock-in. See /research §3.>

## Where the code went

Deleted (`spike/<question>`, <sha> if you need to resurrect it for reference).
<Anything kept, and where it went.>
```

Two rules from `/research` apply here with full force: **label every claim
`measured` or `inferred`**, and **say what you did not check**. A spike's danger
is that it produces one very concrete result which then gets generalised far past
what it tested.

## 5. Hand off — the spike never becomes the implementation

| the answer was | what happens next |
|---|---|
| **yes, do it** | it is designed from scratch — **`/plan`**, or **`/prd-groom`** if it is a body of work. The note becomes Evidence, cited by path. |
| **yes, and it is an architecture decision** | **`/adr`** — the note is the evidence, the record is the decision |
| **no** | the note is the deliverable. **This is a success**: you bought the answer cheaply, and the next person who suggests it will find your note. |
| **inconclusive** | say so plainly, say what would settle it, and what it would cost |

**Nothing from the spike branch is reused.** The finding transfers; the code does
not. If the real implementation happens to look similar, that is because the
problem shaped both — not because you copied.

## Standing rules

| Rule | Why |
|---|---|
| Write the question and the time box first | otherwise it is exploration, not a spike |
| Make the question falsifiable | "can we use X" has no failing condition |
| Write down what "no" looks like, before starting | sunk cost makes every result look encouraging |
| Stop when the time box expires | an inconclusive stop beats open-ended drift |
| Use real data | a toy fixture answers a toy question |
| Stop at the answer, not the working version | "it nearly does the real job" is the trap |
| Delete the branch in the same session | a live spike branch gets cherry-picked eventually |
| Keeping a fragment is a deliberate, named act | the default is deletion |
| The note is the deliverable | a spike whose code survives and whose note does not has inverted itself |
| A "no" is a successful spike | you bought the answer cheaply |

## Anti-patterns

- **The spike that ships.** The prototype becomes the implementation, arriving
  with no tests, no design and no review, because it was already there.
- **The open-ended spike** with no question, which becomes a week of exploration.
- **The unbounded spike** that has no deadline and therefore no failure state.
- **The toy fixture** that answers a question nobody asked.
- **Reading a "yes" wider than the spike tested** — one input size, one
  environment, one happy path, generalised into "it works".
- **Keeping the branch "just in case"**, then cherry-picking from it a month
  later.
- **Writing no note**, so the answer exists only in one session and the question
  gets asked again next quarter.
