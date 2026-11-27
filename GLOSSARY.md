# Glossary

Plain-English meanings for the words these skills use. Skim it once, and come back when a word is new.

## The work

- **Issue.** One ticket on the project's task board (the *tracker*). It says what needs doing.
- **Milestone.** A named group of issues that belong together, such as one goal or release.
- **Wave.** A batch of issues done at the same time. Waves run one after another.
- **Lane.** One issue's own branch and working folder. Each lane is separate, so work does not get mixed up.
- **Fence.** The list of files an issue is allowed to change. Two issues in the same wave must not share a file.
- **Operator.** The human in charge. The operator merges the work. The skills stop before that step.

## Git words

- **Commit.** A saved snapshot of changes, with a short message.
- **Branch.** A separate line of work, kept apart from the main one.
- **Trunk.** The main branch that everything is merged into.
- **Pull request (PR).** A proposal to merge a branch into the trunk, so others can review it first.
- **Worktree.** A separate working copy of the project on its own branch. Several can exist at once.
- **Landing.** Getting the work merged into the trunk. In this pack, that final step belongs to the operator.

## Checks

- **Gate.** A check the project already has: tests, type checks, a style check (lint), or a build.
- **Lint.** An automatic checker that spots style problems and likely mistakes.
- **CI.** The automatic checks that run on the project's server each time code is pushed.
- **Smoke check.** A quick test that the project starts up at all.

## Records and documents

- **Decision record (ADR).** A short, numbered note that records one design choice and the reasons for it.
- **Architecture document.** The file that describes how the system is built today.
- **Changelog.** The list of changes, grouped by release.
- **Requirements document (PRD).** A document that says what a feature must do and why, before anyone builds it.

## How the skills work together

- **Skill.** A set of instructions an AI agent follows for one kind of job.
- **Slash command.** A skill's name with a slash in front, such as `/plan`. Typing it runs that skill.
- **Fresh context.** A new AI session that remembers nothing of the earlier work. The pack uses this so each stage is judged only on what is written down.
- **Different model.** The checking stage should use a different AI model from the one that wrote the code. Nothing forces this, so whoever starts the stage has to choose it.
