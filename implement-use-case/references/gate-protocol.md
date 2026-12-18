# Gate Protocol

The gates are the point of this skill. The workflow documents describe the steps;
this file defines how work is handed back for review between them.

## The rule

**Exactly one stage transition is made unattended:** the one that marks work as
started, immediately after the branch is created. Every other transition — into
testing, into review, into done — requires the user to say go, each time, after
seeing what was completed.

Approval is **per gate**. "Looks good" at the design gate authorizes
implementation, not the pull request. Never bank one approval to spend at a later
gate, and never present two gates at once to save a round trip.

## What a pause looks like

At every gate, give the user three things and then stop:

1. **What the stage produced** — concrete and verifiable. Files, behavior,
   commands run, output observed. Not "implemented the use case".
2. **What is still open** — anything deferred, assumed, or discovered along the
   way that the user should weigh before the work advances.
3. **What happens next if they approve** — named explicitly, so approval is
   informed.

Then ask, and wait. Do not begin the next stage's work "while waiting".

## What never counts as approval

- Silence.
- The user answering an unrelated question in the same message.
- Your own judgment that the stage obviously succeeded.
- An earlier approval at a different gate.
- The tests passing. Green tests are evidence for the gate, not the gate itself.

If the user's reply is ambiguous — "ok" to a message that asked two things — ask
which they meant rather than choosing the interpretation that lets work continue.

## The gates

### Gate 1 — before any code is written

After the design and the implementation plan exist, before the branch.

Show: the design for this repository, the plan sequenced test-first, how each
`AF-xx` alternative flow maps to a failure path, and every assumption the
specification did not settle.

Show too the branch you will create and the base it targets. If a workflow document
disagrees with the branching model the repository enforces — a Development Workflow
Document still saying "branch from `main`" in a repository on the `develop` flow —
name the file and section, and say you will follow the enforced model. Fixing the
document is a separate change, not part of this use case.

Show too what the use case depends on that is not done yet: an open foundation
issue — the project scaffold, which `scaffold-project` implements, not this skill —
or an open issue of an earlier milestone. Ask whether to go ahead anyway or do that
first.

This is the cheapest gate. A misread requirement caught here costs a paragraph; it
costs a rewrite at Gate 2.

### Gate 2 — implementation complete, before the testing stage

Show: what was built, how it maps to the plan, which alternative flows are
implemented, and anything you had to decide that the plan did not cover.

State plainly whether the main flow **and every** alternative flow are done. A
partially implemented use case that advances to testing wastes the testing stage.

### Gate 3 — suite green, before the pull request

Show: the test command actually run and its real output — the counts, not a
paraphrase. Coverage of the main flow and each applicable `AF-xx`.

Never claim green without having run the suite in this session and read the
result. If tests were skipped, filtered, or excluded, say which and why.

Opening a pull request is outward-facing and hard to retract. It waits for a yes.

Approval here also clears the README tracking update and the CHANGELOG entry,
since both ship inside the same pull request. Say at this gate:

- whether the README tracks issues and which row you will mark — including the
  marker you chose when the file has no completed row to copy;
- the exact CHANGELOG entry and the `## [Unreleased]` subsection it goes under — or
  that the repository has no `CHANGELOG.md`, so none will be written;
- the base branch the pull request targets (`develop` on the `develop` flow; never
  a `main` that takes only release pull requests).

### Gate 4 — after the human merges, before closing out

The user reviews, merges, and deletes the branch. You do none of those. When they
confirm the merge, ask before moving the issue to done and closing it. On a yes,
move it with the status mechanism (`doc-discovery.md` §4) and close it —
`gh issue close <n>` on GitHub; or, if the user closes it themselves, confirm it is
closed. Do not assume the merge closed it: a closing keyword works only for pull
requests into the repository's default branch.

Confirm the README tracking and the CHANGELOG entry landed with the merge. If they
did not, report it and ask — editing either outside a pull request is a change to
the base branch, and that is the user's call.

## Actions that are always the human's

- **Approving a pull request.** Never self-approve.
- **Merging.** Never merge, even with approval to open the pull request.
- **Deleting the branch.** It goes with the merge.
- **Force-pushing** to a shared branch, or rewriting published history.
- **Releasing.** Cutting `release/*`, opening or merging a pull request into a
  `main` that takes only release pull requests, and tagging a version are the
  repository owner's steps, per `CONTRIBUTING.md`. A use case ends at its merge into
  the integration branch.

You may prepare and push a branch, and open a pull request once Gate 3 clears.
That is the boundary.

## When the user asks you to skip a gate

They may. It is their project. Confirm what they are authorizing and how far it
extends — "straight through to the pull request without stopping at testing?" —
then proceed, and still stop at the actions listed above as always-human.

A blanket "just do the whole thing" does not authorize merging, self-approving, or
deleting branches. Those are not gates in the flow; they are the human's role in
it.

## Scope

One invocation implements **one** use case. If the user names several, they are
describing `implement-use-cases-batch` — the same workflow and the same
verifications, run unattended across a series, authorized once up front. Point at
it rather than quietly running this skill several times.

If they do want this skill's gates on each one, implement the first and ask before
starting the next — each gets its own branch, issue, and pull request, and each
gets its own four gates.
