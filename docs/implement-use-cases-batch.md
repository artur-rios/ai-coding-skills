# implement-use-cases-batch

Implements a **series** of use cases end to end, unattended — the same workflow and
the same verifications as [implement-use-case](implement-use-case.md), but the four
human approval gates become automated checks and the skill merges its own pull
requests — into the integration branch, `develop` where the repository enforces
that model — before starting the next use case.

## What it does

- Resolves what you asked for ("use cases from 01 to 11") into a concrete, ordered
  list, checked against the specification **before** anything starts.
- Reads the project's workflow documents once, exactly as `implement-use-case` does,
  including the branching model the repository enforces — which sets the base
  branch even when a workflow document still says `main`.
- Verifies it can actually run unattended: a GitHub remote (on any other forge it
  stops before asking anything — its merge safety checks are defined for GitHub
  only), authenticated tooling, merge permission, a clean tree, a test command, a
  base branch that is not a release-only `main`, and no branch-protection rule **or
  ruleset** requiring a human approval, plus a merge method the base branch's
  ruleset allows.
- **Asks once**, for the whole batch, then runs without further approval.
- Per use case: loads the specs fresh, designs, branches, implements every flow,
  tests until green, updates the README backlog, adds its `## [Unreleased]` entry
  to `CHANGELOG.md`, opens the pull request, merges a moved base into the branch
  (never rebasing it) and re-tests, waits until **every** check is green (the Branch
  Policy check included, required or not), merges pinned to the checked commit,
  confirms the merge, deletes the branch, moves the issue to done and closes it
  itself, checks the Definition of Done — reporting its "reviewed by a human" item
  as merged under the batch authorization rather than as a review that happened —
  syncs, and moves on.
- Logs one line per completed use case, and stops the whole batch the moment a
  verification fails.

## When to use it

It triggers on a range or a set: "implement use cases from 01 to 11", "UC-03
through UC-07", "do everything in milestone 2", "implement the rest of the
backlog".

For a **single** use case, use [implement-use-case](implement-use-case.md) — it
stops for your review at each stage boundary. Don't reach for the batch skill to
avoid those gates on one unit of work; that's not what it's for.

The foundation issue — the project scaffold — is
[scaffold-project](scaffold-project.md)'s. If the batch's use cases wait on it, or
on an earlier milestone still open, the authorization request says so; "the rest
of the backlog" reports an open foundation issue rather than implementing it.

## The trade it makes

> Autonomy replaces the approval, never the verification.

Every check `implement-use-case` runs still runs here. What changes is who acts on
the result: instead of handing work back, the batch must prove the condition and
continues only if it holds.

| `implement-use-case` gate | Becomes | The batch stops when |
|---|---|---|
| **1** — design and plan approved | Every `AF-xx` mapped to a failure path, every cited `FR-xx` exists, plan sequenced test-first, no flow's outcome open to two readings | A cited requirement doesn't exist, a flow has no mapping, or a flow is ambiguous |
| **2** — implementation complete | Main flow **and every** `AF-xx` implemented | Any flow is stubbed or deferred |
| **3** — suite green | The full suite, run in this session, unfiltered, output read | Tests still fail after the retry budget, or the run was filtered |
| **4** — you merged | Every check on the pull request green — required or not, the Branch Policy check included — then the batch merges into the integration branch, confirms it merged, and closes the issue | A check fails or is cancelled, the merge conflicts, or is refused or blocked |

A verification that **cannot** be performed counts as failed. No test command in
the documents is a stop, not permission to skip testing.

## The one approval

The batch is authorized once, up front, with the resolved scope on the table — and
the request says plainly that it will **merge its own pull requests, close the
issues, and delete the branches**. It also names the README's done marker and any
use case with no backlog row, any open foundation issue or earlier milestone the
scope waits on, and — when your workflow documents reserve merging for a human, as
the generated ones do — quotes that rule with its file and section. Your yes
overrides it for this batch only; the documents aren't edited.

> "11 use cases, UC-01 through UC-11, in specification order. Each gets its own
> branch, issue and pull request, cut from `develop`; I'll merge each into
> `develop` and close its issue before starting the next. Each pull request marks
> its row in the README backlog and adds its entry under `## [Unreleased]` in
> CHANGELOG.md, with `done` as the README marker. CI runs on pull requests — the
> tests and the Branch Policy check — and every check must be green to merge. Your
> `initial/Workflow.md` §The golden rule says an agent must not merge; this batch
> will, for these use cases only. Releasing to `main` stays yours.
> I stop the batch on a failing suite after 3 fix attempts, red CI, a merge
> conflict, an ambiguous spec, or a dangling requirement — already-merged use cases
> stay merged. Go ahead?"

Silence isn't authorization. Neither is "do whatever you think is best" given
before the scope was known, nor an approval for a previous batch — each run is
authorized on its own scope.

## Stop conditions

| Stop | Fires when |
|---|---|
| Failing suite | Still red after the retry budget (3 fix attempts by default) |
| Red CI | Any check on the pull request — required or not — fails or is cancelled |
| Merge conflict | Merging the moved base into the branch conflicts, or the pull request reports a conflict |
| Dangling reference | A use case cites an `FR-<AREA>-xx` that doesn't exist |
| Missing specification | The use case has no entry to implement |
| Ambiguous flow | A flow leaves its observable outcome (result, error, status code, state change) open to more than one reading |
| Branch protection | A required approving review, or a rule the merge would violate — classic protection or a ruleset |
| Not merged | The pull request isn't `MERGED` after the merge — a merge queue ejected it |
| A question | A shared reference says to ask, after authorization — there's nobody to ask |
| Dirty tree | The working tree isn't clean between use cases |

A stop ends the **batch**, not just the current use case — a failure at use case 4
usually means 5 through 11 fail the same way, and eight broken merges are far worse
than one honest halt.

When a stop fires: merged use cases stay merged, the failing branch stays pushed,
the pull request stays open, and you get a report of what landed, what failed and
how, and what never started. It never reverts merged work to tidy up — that's your
call, made on the evidence.

## What stays forbidden

Authorization to merge is not authorization for any of these, and "no human
intervention" never implies them:

- Force-pushing, rebasing a pushed branch, or rewriting published history
- `gh pr merge --admin`, or any flag whose purpose is bypassing a protection
- Approving its own pull request to satisfy a required-review rule
- Disabling, skipping, filtering, or deleting a test to make a suite green
- Merging on red, cancelled or unread CI, or on a head commit the checks didn't run on
- Opening or merging a pull request into a `main` that takes only release pull
  requests, cutting `release/*`, or pushing a tag — releasing is yours
- Using another forge's CLI or API when the remote isn't on GitHub
- Editing branch protection, repo settings, or CI config to smooth its own path
- Reverting merged work, or continuing past a stop condition

Each of those turns a verification into a formality — and the batch's whole claim
to being safe unattended is that its checks are real.

## How it works

1. **Resolve** the range into identifiers; validate the workflow documents.
2. **Extract** the project's parameters once, and verify the automation
   preconditions.
3. **Authorize** — the one and only approval.
4. **Loop**, one use case at a time, through the full cycle.
5. **Log** one line per completed use case.
6. **Report** the batch, finished or stopped.

## Requirements

The same workflow documents [implement-use-case](implement-use-case.md) needs —
typically the set [generate-specs-from-brainstorm](generate-specs-from-brainstorm.md)
produces — plus a GitHub remote, and a repository where the agent may merge.

Document discovery, README tracking and the CHANGELOG entry are **shared
verbatim** with `implement-use-case`, so the two skills can never read or record
the same project differently.

## Files in this skill

| Path | Purpose |
|---|---|
| `SKILL.md` | The procedure, the red flags, and the gates-to-verifications mapping. |
| `references/autonomy-protocol.md` | Preconditions, what counts as authorization, the stop conditions, and the forbidden actions. |
| `references/batch-control.md` | Resolving a range into identifiers, the per-use-case cycle, progress logging, and resuming a stopped batch. |
| `references/doc-discovery.md` | Finding the workflow documents, the enforced branching model, and extracting parameters — shared verbatim with `implement-use-case`. |
| `references/readme-tracking.md` | Marking the use case's README backlog row — shared verbatim with `implement-use-case`. |
| `references/changelog-entry.md` | Writing the use case's `## [Unreleased]` CHANGELOG entry — shared verbatim with `implement-use-case`. |

## What you get back

A series of merged use cases, each on its own branch with its own issue and pull
request, each with a green suite and green CI behind it — or an honest halt partway
with everything that landed still landed, the failing branch preserved for
inspection, and a report of exactly where it stopped and why.
