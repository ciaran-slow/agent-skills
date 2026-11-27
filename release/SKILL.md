---
name: release
description: Cut a version — confirm everything is on the trunk, roll the changelog, bump and tag, then verify the built artifact rather than the working tree. Use for "cut a release", "ship version N", "tag a release", "publish". Stops before publishing.
---

# release

Input: **a trunk you believe is ready.** Output: **a tagged version, a rolled
changelog, and an artifact that has been proven to work from a clean install.**

## 0. Does this project ship a versioned artifact at all?

If nothing is versioned — no package, no image, no binary, no tagged deploy —
**stop.** There is no release to cut, and inventing a version scheme is an
architecture decision (`/adr`), not a step in this skill.

If it does ship one, find out **what** and **how**, before anything else: the
manifest's version field, the tag convention (`git tag --list | tail -5`), the
build command from the gate table, and whether publishing is automated on a tag
or done by hand. Read the working agreement's gate table — `AGENTS.md` at the
repo root, or beside these skills.

## 1. Everything in this release must actually be on the trunk

This is the check the whole thing rests on, and it is not "the PRs say merged".

```sh
git fetch -q origin
git log --oneline <last tag>..origin/HEAD          # what is genuinely in this release
git status --porcelain                              # must be empty
git rev-list --count HEAD..origin/HEAD              # must be 0 — you are not behind
```

For anything you intend to claim in the release notes, confirm its merge commit
is an ancestor of the trunk:

```sh
git merge-base --is-ancestor <merge-sha> origin/HEAD && echo "on trunk"
```

**A green gate on a branch whose base is not the trunk has landed nothing.** Work
merged into an integration branch the trunk never heard about will not be in your
artifact, however confidently the tracker says it shipped — and a release that
claims it is a release note that lies.

**Cut from the trunk, never from a local branch or a dirty tree.**

## 2. Run every gate on the exact commit you are about to tag

Not on a branch, not on something rebased since. The commit.

All of them — tests, types, lint, build, smoke. **The build and smoke gates
matter most here**, because they are the only ones that see what you are actually
shipping rather than what is in the source tree.

## 3. Roll the changelog

`/document` owns the changelog's content; this is the release-time operation on
it:

- **Turn `## [Unreleased]` into `## [<version>] — <date>`**, and open a fresh
  empty `[Unreleased]` above it.
- **Read what is there against `git log <last tag>..HEAD`.** Anything
  user-visible that has no entry is a missing entry — write it now, in the user's
  vocabulary, not the commit's. This is the last honest moment to catch it.
- **Do not reconstruct the whole changelog from commits.** If most entries are
  missing, that is a process failure to name in the release notes, not something
  to paper over at release time — a changelog written from `git log` is a `git
  log` with worse recall.
- Update comparison links if the format uses them.

## 4. Bump, commit, tag

In this order, and never a tag without its commit:

```sh
<set the version in the manifest — and the lockfile if it carries one>
git commit -m "chore(release): <version>"
git tag -a <tag> -m "<version>"
```

- **Follow the project's existing convention** — read `git tag --list | tail -5`
  rather than assuming a `v` prefix or a scheme; `<tag>` above is the name that
  convention yields.
- **Semantic versioning is a promise about compatibility, not about effort.** A
  breaking change is a major even if it was one line; a large feature that breaks
  nothing is a minor. If you are unsure whether something is breaking, it is —
  and if the project made an explicit compatibility promise, the decision log
  says so.
- **Never move an existing tag.** A tag that has been pushed is an identity, like
  a decision-record number. If it is wrong, cut a new version.

## 5. Verify the artifact, not the tree

**This is the step that catches what everything else misses.**

Build the artifact, then install it somewhere that has never seen your checkout —
a temp directory, a clean container, a fresh environment — and run it from those
installed files.

```sh
<build the artifact>
<install it into a clean location>
<run it, and exercise the most basic thing it does>
```

A working tree carries files the artifact does not: dev dependencies, untracked
helpers, a populated cache, source that is compiled on the fly. Every one of
those has masked a broken package. **The suite passing in your checkout is not
evidence the artifact works** — only running the installed artifact is.

If the project ships to multiple platforms or runtimes, verify the ones you can
and **say plainly which you could not.**

## 6. Stop before publishing

**Do not publish, do not deploy, do not promote.** Get the release commit to
the trunk through a PR, because merges are the operator's step, unless the
repo's agreement says otherwise. Push the tag only if pushing it publishes
nothing (see the last paragraph of this section).

Publishing is irreversible in a way merging is not: a version pulled from a
registry is a version some machine already fetched, and a deploy is live for
users. That makes it the operator's step, for the same reason landing is —
**the agreement removes the wait, not the check.**

Report instead:

- the version, the tag and the commit it points at;
- every gate that ran, and any that do not exist here;
- **that the artifact was installed clean and exercised**, and on what;
- what is in the release, from §1's ancestry-checked list;
- anything you could not verify.

If publishing is wired to the tag push, **do not push the tag. Stop and ask the
operator** — that makes the push itself the irreversible act, and only the
operator decides that moment.

## 7. After it is out

- If the release needs a decision recorded — a dropped platform, a changed
  compatibility promise, a new distribution channel — **`/adr`**.
- If it needs documenting — an upgrade note, a migration guide — **`/document`**.
- If something is wrong with it: **cut a new version.** Do not retag, do not
  amend, do not republish the same number. The old one exists now.

## Standing rules

| Rule | Why |
|---|---|
| No versioned artifact means no release | inventing a version scheme is a decision, not a step |
| Cut from the trunk, clean tree, not behind | anything else ships something you did not check |
| Confirm ancestry, not "the PR says merged" | work merged elsewhere is not in your artifact |
| Gates on the exact commit being tagged | not a branch, not a rebase ago |
| Roll the changelog, do not reconstruct it | reconstruction is a worse `git log` |
| Major means breaking, regardless of effort | the version is a compatibility promise |
| Never move a pushed tag | it is an identity; cut a new one |
| Verify the installed artifact, not the checkout | the tree carries files the artifact does not |
| Stop before publishing | it is irreversible and it is the operator's |
| Say which platforms you could not verify | an unverified target is a fact, not an embarrassment |

## Anti-patterns

- **Tagging a dirty tree**, or a local branch that is behind the trunk.
- **Trusting the tracker** about what is in the release instead of the ancestry
  check.
- **Reconstructing the changelog from commits** at release time and calling it
  complete.
- **Testing the working tree** and inferring the artifact works.
- **Moving a tag** because the first attempt was wrong.
- **Bumping a minor for a breaking change** because it felt small.
- **Publishing** because everything was green, without being asked.
- **Pushing a tag that auto-publishes** without saying that is what it does.
