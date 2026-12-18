# Batch Control

Resolving what the user asked for into an ordered list, and the cycle each use case
goes through.

---

## 1. Resolving the batch

### Parsing the request

| The user says | Resolves to |
| --- | --- |
| "use cases from 01 to 11" | `UC-01` … `UC-11`, **inclusive** at both ends |
| "UC-03 through UC-07" | `UC-03` … `UC-07`, inclusive |
| "UC-02, UC-05 and UC-09" | Exactly those three, in that order |
| "everything in milestone 2" | Every use case the milestone's issues reference |
| "the rest of the backlog" | Every use case whose issue is still open — and any open issue that is not a use case (the foundation issue) is reported, not implemented |
| "all the use cases" | Every `UC-xx` in the specification |

Zero-padding follows the specification's own convention. "1 to 11" and "01 to 11"
mean the same thing.

### Resolving against reality

Check every identifier against the Use Case Specification **before** asking for
authorization:

- **Does not exist** → report it in step 1 and exclude it. A range that overshoots
  the specification is a typo, not an instruction to invent use cases.
- **Already implemented** (its issue is closed, or the code plainly exists) → report
  it and exclude it. Do not re-implement; do not silently skip either.
- **No issue in the tracker** → report it. Ask whether to create the issue or
  exclude the use case; this is part of the authorization request, not a mid-batch
  interruption.
- **Waits on unfinished work** — the foundation issue (the project scaffold, `M-01`
  in the layout `generate-specs-from-brainstorm` writes) or an issue of an earlier
  milestone is still open → raise it in the authorization request. The foundation
  issue is `scaffold-project`'s; the batch does not implement it, and goes ahead
  without it only on the user's word.
- **No README backlog row** while the README tracks issues → raise it in the
  authorization request (`readme-tracking.md` §4).

### Ordering

Use the **specification's own order** — `UC-01`, `UC-02`, … — unless the documents
state dependencies, in which case a dependency is implemented before its dependent.

Do not reorder on your own judgment of what seems foundational. If the ordering
looks wrong, say so in the authorization request and let the user decide; they may
know something the documents do not say.

## 2. The per-use-case cycle

Every use case runs this cycle from the top. No step is skipped because the
previous use case did something similar.

### a. Load the specifications — fresh

Read this use case's specification and everything it traces to, from disk. Never
work from memory of the previous use case; that is how a misreading spreads across
a batch.

**Stop** if the specification is missing, or cites a requirement that does not exist.

### b. Design and plan → Gate 1 verification

Produce the repository-specific design and a test-first plan. Then verify, and stop
if any of it fails:

- [ ] Every `AF-xx` in the specification maps to a concrete failure path.
- [ ] Every cited `FR-<AREA>-xx` exists in the System Requirements Document.
- [ ] The plan sequences tests before implementation, per the Testing Specification.
- [ ] No flow leaves its observable outcome (result, error, status code, state
      change) open to more than one reading.

### c. Branch and mark started

Create the branch from an **up-to-date** base branch, using the project's pattern —
on the `develop` flow:

```bash
git switch develop
git pull
git switch -c feature/uc-##-use-case-name
```

Move the issue to the project's "work started" status, with the status mechanism
(`doc-discovery.md` §4) — nothing to record when it is *none*.

### d. Implement

Main flow and **every** alternative flow, following the repository's existing
patterns. Commit as you go.

### e. Gate 2 verification

- [ ] The main flow is implemented.
- [ ] Every `AF-xx` is implemented — not stubbed, not deferred.
- [ ] Any deviation from the plan is noted for the report.

Then move the issue to the project's testing status, with the status mechanism.

### f. Test until green

Write the tests per the project's Testing Specification, run the **full** suite,
fix, re-run — within the retry budget in `autonomy-protocol.md` §3.

### g. Gate 3 verification

- [ ] The suite was run in this session and its output read.
- [ ] The run was the full suite — not filtered, not a subset.
- [ ] Every test passes. Zero skipped tests that this use case should have covered.

### h. README tracking and CHANGELOG entry, then the pull request

On **this branch**, so both changes merge with the implementation:

- If the repository's README carries a backlog, mark this use case's row done, per
  [readme-tracking.md](readme-tracking.md).
- If `CHANGELOG.md` exists, add this use case's entry under `## [Unreleased]`, per
  [changelog-entry.md](changelog-entry.md). If it does not exist, do not create
  one — the batch report says so.

Then push and open the pull request into the base branch — `develop` on the
`develop` flow, never a `main` that takes only release pull requests — referencing
the issue. Do not count on a closing keyword: GitHub honours it only for pull
requests into the default branch, so §2i closes the issue.

### i. Merge

First, **if the base moved** since the branch was cut — after `git fetch origin`,
`git merge-base --is-ancestor origin/<base> HEAD` fails — merge it in:
`git merge origin/<base>`, never a rebase of the pushed branch. Re-run the full
suite (§2f, §2g) and push. A conflict stops the batch; it is never resolved
unattended.

Then, with `<n>` the pull request's number:

1. **Wait for every check.** `gh pr checks <n> --watch --fail-fast`. Every check
   must conclude green — required or not, the tests and the Branch Policy check
   included. Red or cancelled stops the batch; do not merge on pending.
2. **"No checks reported" is not "no CI".** If the repository has CI — workflow
   files, required checks in the ruleset, checks on earlier pull requests — the
   checks have not registered yet: wait, and poll again. Only a repository step 2
   found without CI merges on the local suite alone.
3. **Read the merge state.**
   `gh pr view <n> --json reviewDecision,mergeStateStatus,mergeable,headRefOid`.
   Stop on `reviewDecision` `REVIEW_REQUIRED`, `mergeStateStatus` `BLOCKED` or
   `DIRTY`, or `mergeable` `CONFLICTING`. `BEHIND` means the base moved: merge it
   in as above and start again at 1. `UNKNOWN` means GitHub is still computing it:
   poll again.
4. **Merge, pinned to the checked commit.**
   `gh pr merge <n> --merge --delete-branch --match-head-commit <headRefOid>` — or
   `--squash`, whichever method the base branch's ruleset allows. The pin refuses
   the merge if anything was pushed after the checks ran.
5. **Confirm it merged.** `gh pr view <n> --json state` must be `MERGED`. If a merge
   queue only enqueued it, wait for `MERGED` before continuing; a queue that ejects
   it stops the batch.
6. **Close the issue.** Move it to the done status with the status mechanism, then
   `gh issue close <issue>`.

Never `--admin`, never force, never self-approve. Never open or merge a pull request
into a `main` that takes only release pull requests: releasing is the repository
owner's step, per `CONTRIBUTING.md`.

### j. Definition of Done

Walk the checklist from the project's Development Workflow Document and confirm each
item against evidence. A failed item stops the batch — the use case is not done, and
the next one would build on it.

The items that name the human's review and merge — "reviewed by a human and
merged", "a human merged the pull request" — are the ones the batch authorization
replaced. They hold when the pull request merged into the base branch with every
check green, and the report lists them as *merged under the batch
authorization*, never as a review that happened. Every other item must hold as
written.

### k. Sync and continue

Return to the base branch and pull — on the `develop` flow:

```bash
git switch develop
git pull
```

Confirm the working tree is clean (`git status --porcelain` prints nothing). Then
start the next use case.

## 3. Progress reporting

One line per completed use case, as it completes:

```text
UC-03 — Create order · PR #14 merged · issue #7 closed · 42 tests passed
```

The user is not approving anything; they are reading a log. Keep it scannable and
factual — no summaries of what you are about to do, no reassurance.

## 4. Resuming a stopped batch

A stopped batch is resumed by invoking the skill again with the remaining use
cases. It is **not** resumed by continuing from memory:

- The already-merged use cases are done and are not revisited.
- The use case that failed starts over from step a, on a fresh branch, unless the
  user says to continue the existing branch.
- Preconditions and authorization are checked again. The base branch has moved and
  the previous authorization covered a different scope.
