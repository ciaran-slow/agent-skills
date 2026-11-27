# retro

Give it a task or session that just happened. It gives you a short review of what went wrong and which concrete changes to make.

## What it does

A retro is a look back at what happened and what to fix. This one reads the chat, your instructions, the skills used and how the tools behaved. It finds mistakes, slow spots and dead ends. It also notes what worked well, so fixes do not break it.

Then it digs for root causes. A root cause is the underlying reason a problem happened, not the symptom you saw.

## When to use it

- You want a retro, or you ask what went wrong.
- You want to know why a task took so long.
- The same kind of failure keeps coming back.

## How it works

1. Review everything that shaped the outcome, such as the chat, errors, retries and abandoned approaches.
2. Pick a mode. If the causes are clear, write the retro straight away. If they are unclear or contested, ask a few focused questions first.
3. List the errors, wasted effort, dead ends and good patterns. For each real problem, ask what happened, why, what allowed it and what pattern lies beneath.
4. Write the retro: Summary, What Went Wrong, Root Causes, What Worked Well and Recommended Changes.
5. For each recommended change, name the file and what kind it is. Say why it helps and whether it is high-leverage or optional.
6. End with the one change to make first.

Vague advice such as "be more careful" is not allowed. Every recommendation is a specific change to a skill, a script or a repo doc.

A script is a small program saved in the project. Repo docs are the written files kept in the project.

## What you get

- A written retro with the sections above.
- Several recommended changes, each tied to one skill, script or repo doc.
- One highest-leverage next step.

It does not save anything to memory. Memory means the AI's saved notes between chats. If a lesson is not worth writing into a skill, script or doc, it is not kept.

The retro itself recommends the changes. The pack's working agreement says retro is the stage that edits skills, scripts and repo docs. The skill is also allowed to write and edit files. So it may make the change as well as suggest it.

## Before and after

- It closes the loop after something went wrong. You can run it at any point.
- `/document` is where a learning is written down as a doc.
- `/adr` is where a learning is recorded if it is really a decision.

## Learn more

- [SKILL.md](SKILL.md)
- `AGENTS.md` (at the project root)
- Unfamiliar words? See [the glossary](../GLOSSARY.md).
