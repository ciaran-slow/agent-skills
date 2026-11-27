# release

Give it a main branch you believe is ready. It gives you a tagged version, a rolled changelog and a built copy proven to work from a clean install. It stops before publishing.

## What it does

It checks that everything for the release is really on the trunk (the main branch). It updates the changelog, bumps the version and tags it. Then it tests the built package from a clean install.

It never publishes and never merges. It opens a pull request (a proposal to merge, so others can review it) for the release commit. Merging is the operator's step, unless the repo's agreement says otherwise. The operator is the human in charge.

## When to use it

- You want to cut a release, ship a version, tag a release or prepare a release for publishing.
- Not if the project ships nothing with a version. Then there is no release to cut. Inventing a version scheme is a decision for `/adr`.

## How it works

Some terms first. A tag is a permanent label on one commit, such as a version name. A commit is a saved snapshot of changes. A bump is raising the version number. A rolled changelog has its release notes moved under the new version. A clean install means setting up the package somewhere that has never seen your working copy.

1. Find out what the project ships and how. Look at the version field, the tag style and the build command. Also check whether pushing a tag triggers publishing.
2. Confirm the work is on the trunk. Your tree must be clean and not behind. Each item you claim must be in the trunk's history.
3. Run every gate on the exact commit you will tag. The build and smoke checks matter most here. They are the only ones that see what you ship.
4. Roll the changelog. Turn the Unreleased section into the new version and open a fresh empty one. Write any missing user-visible entries.
5. Do not rebuild the changelog from commits. If most entries are missing, report that as a process failure.
6. Bump the version, commit it, then tag it. Follow the project's tag style. A breaking change is a major version, however small.
7. Build the package, install it in a clean place, and run it.
8. Stop and report. Push the tag only if that publishes nothing. If a tag push would publish, do not push it. Ask the operator instead.

The tag is made before the artifact is verified. So a bad artifact means a new version. Never move or redo a tag.

## What you get

- A version commit and a tag.
- A rolled changelog.
- A pull request for the release commit.
- A report of what is in the release and what could not be checked.

## Before and after

- Before: the work is merged to the trunk and the gates are green.
- After: `/adr` records a decision the release made, and `/document` writes upgrade notes. Both happen only if the release needs them.
- The pack's AGENTS.md table says release hands over to the operator for publishing.

## Learn more

- [SKILL.md](SKILL.md) has the full rules.
- `AGENTS.md` (at the project root) has the gate table.

Unfamiliar words? See [the glossary](../GLOSSARY.md).
