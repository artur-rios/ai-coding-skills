<!--
GUIDANCE — delete this comment block in the generated file.

Source: the APPROVED initial/Workflow.md. This document is its normative
formalization — same stages, same gates, same Definition of Done, expressed as
process rather than as instructions to an implementer.

Do NOT re-derive the process. If this document and initial/Workflow.md disagree on
a stage, a branch name, or a gate, the approved initial/Workflow.md wins and this
document is corrected to match. Change a rule only where the initial documents
specify something different.

Substitutions mirror the Workflow template: {{unit of work}}, {{UNIT}},
{{branch pattern}}, {{branch pattern example}}, {{test command}}, {{tracker}},
{{status mechanism}}. Use the SAME values here as in initial/Workflow.md. Two
more are used only here:
  {{Name}}            the name of {{UNIT}}-01 in the Use Case Specification
                      Document, e.g. Create order
  {{branch example}}  the branch for {{UNIT}}-01 under {{branch pattern}}, e.g.
                      feature/uc-01-create-order — the same value CONTRIBUTING.md
                      uses for its own {{branch example}}

When {{status mechanism}} is "none", keep the status moves in the steps below as
they are: §3 says they record nothing, and that closing the issue (Step 9) is the
only tracker action.

`develop` is the integration branch: every unit of work is branched from it and
merged back into it. `main` only receives `release/x.y.z` branches; the branching
model, how it is enforced, and the release process are in CONTRIBUTING.md, which
Step 10 links. Do not name a Branch Policy check or a ruleset here.
-->

# Development Workflow Document — {{Project Name}}

## 1. Purpose

This document defines **how a {{unit of work}} moves from backlog to merged** —
the design, the branch, the issue status transitions, the approval gates, the
testing gate, and the pull request. It is the standard every contributor (human or
agent) follows so that each {{unit of work}} in the
[Use Case Specification Document](Use%20Case%20Specification%20Document.md) is
delivered the same way.

It complements the
[Testing Specification Document](Testing%20Specification%20Document.md), which
defines *how* the tests themselves are written; this document defines *when* they
happen in the delivery flow.

> **One {{unit of work}} = one branch = one issue = one pull request.**

## 2. Workflow at a glance

```mermaid
flowchart TD
    A["Pick a {{unit of work}}<br/>(issue in Todo)"] --> P["Refine the design and plan"]
    P --> G1{"Design and plan<br/>approved?"}
    G1 -->|Changes requested| P
    G1 -->|Yes| B["Create branch from develop<br/>{{branch pattern}}"]
    B --> C["Move issue → In Progress<br/>(the one unattended change)"]
    C --> D["Implement, growing the tests with it"]
    D --> G2{"Approved for<br/>Testing?"}
    G2 -->|Changes requested| D
    G2 -->|Yes| E["Move issue → Testing"]
    E --> F["Complete the tests"]
    F --> G["Run the full suite"]
    G --> H{All pass?}
    H -->|No| I["Fix code / tests"]
    I --> G
    H -->|Yes| G3{"Approved to open<br/>the pull request?"}
    G3 -->|Changes requested| I
    G3 -->|Yes| J["Record the change in CHANGELOG.md and the README backlog<br/>open pull request into develop"]
    J --> K["Human review"]
    K --> L{Approved?}
    L -->|Changes requested| I
    L -->|Yes| M["Human merge to develop<br/>delete branch"]
    M --> G4{"Approved to<br/>close out?"}
    G4 -->|Yes| N["Move issue → Done and close it"]
```

## 3. Issue status lifecycle

| Tracker | Status mechanism |
| --- | --- |
| {{tracker}} | {{status mechanism}} |

Every "move the issue to …" step in §5 records the stage with the status mechanism.
When the mechanism is *none*, those moves record nothing in the tracker, and closing
the issue in Step 9 is the only tracker action.

| Order | Status | Set when |
| --- | --- | --- |
| 1 | **Todo** | The {{unit of work}} has not been started (default). |
| 2 | **In Progress** | A branch has been created and implementation has begun. |
| 3 | **Testing** | Implementation is finished and approved; the tests are being completed, run, and fixed until green. |
| 4 | **Done** | The pull request has been reviewed and merged into `develop`; the issue is then **closed**. |

An issue only ever moves **forward** during normal flow. If review requests
changes, work continues on the same branch (still linked to the same issue) until
tests pass again and the pull request is re-reviewed.

## 4. Approval gates

The work is reviewed before it advances. **The only transition made without
approval is Todo → In Progress**, right after the branch is created. Every other
one waits for an explicit approval, given after seeing what the stage produced:

| Gate | Approved before | What is shown |
| --- | --- | --- |
| 1 | Creating the branch | The design and the step-by-step plan (Step 1) |
| 2 | Moving the issue to **Testing** | The implementation: every flow and any deviation from the plan (Step 5) |
| 3 | Opening the pull request | The full suite's passing output (Step 7) |
| 4 | Moving the issue to **Done** and closing it | The merged pull request (Step 9) |

Approval is given per gate and never carried over to a later one. Reviewing,
approving and merging the pull request and deleting the branch are **human
actions** (Step 8).

## 5. Step-by-step

### Step 1 — Refine the design and plan

The specification is the *what*; a repository-specific *how* is needed before
coding. Turn the {{unit of work}}'s specification and its traced requirements into a
concrete design for this codebase — components, interfaces, validation, domain
behavior, entry points, and how each `AF-xx` alternative flow maps to an error or
failure response — and capture it as a written, step-by-step plan, sequenced per the
[Testing Specification Document](Testing%20Specification%20Document.md).

**The design and plan are approved before the branch is created** (Gate 1).

### Step 2 — Branch from `develop`

Every {{unit of work}} is implemented on its own branch, created from an
up-to-date `develop`, the integration branch. `main` only ever receives release
branches (see [Step 10](#step-10--releases)):

```bash
git switch develop
git pull
git switch -c {{branch pattern example}}
```

**Branch naming pattern:**

```
{{branch pattern}}
```

| {{unit of work}} | Branch |
| --- | --- |
| {{UNIT}}-01: {{Name}} | {{branch example}} |

### Step 3 — Move the issue to **In Progress**

As soon as the branch exists and work starts, move the issue to **In Progress**.
This is the one status change made without approval.

### Step 4 — Implement

Implement per its specification (main flow and every alternative flow) and the
project's architecture and technology stack. Grow the implementation and its tests
together, in the order the
[Testing Specification Document](Testing%20Specification%20Document.md) sets for each
{{unit of work}}. All commits go on the branch.

### Step 5 — Move the issue to **Testing**

When the implementation is code-complete, it is reviewed (Gate 2). **Only after
approval** is the issue moved to **Testing**, signalling that the work is
code-complete and the testing gate is in progress.

### Step 6 — Test until green

Following the
[Testing Specification Document](Testing%20Specification%20Document.md):

1. Complete the tests for the main flow and each applicable `AF-xx` alternative flow.
2. **Run the full suite** (`{{test command}}`).
3. **Fix** any failures — in the implementation or the tests.
4. **Re-run**, and repeat until every test passes.

A {{unit of work}} does not leave the Testing stage until the full suite is green.

### Step 7 — Record the change and open a pull request

With all tests passing **and approval to open the pull request** (Gate 3), record
the change on the same branch:

- Add an entry under `## [Unreleased]` in [CHANGELOG.md](../CHANGELOG.md), under
  the heading that fits (`Added`, `Changed`, `Fixed`, …), describing what a user
  or operator would notice.
- If the root README tracks the backlog, mark the {{unit of work}}'s row done: its
  Status cell becomes `done`, its milestone's Closed count goes up by one, and the
  milestone's Status becomes `done` when this was its last open issue.

Both land with the implementation, in the same pull request. Then push the branch
and open a pull request into `develop`. The description references the
{{unit of work}} and its issue (e.g. `Closes #<issue-number>`). A closing keyword
closes the issue on merge only when the pull request targets the repository's
default branch; Step 9 closes it either way.

### Step 8 — Human review and merge

- The pull request is **reviewed by a human**. Requested changes are addressed on
  the same branch (back to Step 6 whenever code changes, so the suite stays green).
- Once approved, a human **merges the pull request into `develop`**.
- The **branch is deleted** after the merge.

> Review and merge are **human actions**. An agent may prepare and push the pull
> request, but must not self-approve or merge it.

### Step 9 — Close the issue

After the merge, and with approval (Gate 4), move the issue to **Done** and
**close** it, unless the merge already closed it.

### Step 10 — Releases

A {{unit of work}} is done once it is merged into `develop`; it reaches users in
the next release. Releases are cut from `develop` as `release/x.y.z` branches
and merged into `main`, where the release is tagged `vx.y.z`. The branching model,
how it is enforced, and the release steps are in
[CONTRIBUTING.md](../CONTRIBUTING.md).

## 6. Definition of Done

A {{unit of work}} is done only when **all** of the following hold:

- [ ] Implemented on a `{{branch pattern}}` branch created from `develop`.
- [ ] Main flow and every alternative flow from the specification are implemented.
- [ ] Tests cover it per the Testing Specification.
- [ ] The full test suite passes.
- [ ] The change is recorded under `## [Unreleased]` in `CHANGELOG.md`, and the
      README backlog row (if the README tracks one) is marked done, in the same
      pull request.
- [ ] A pull request into `develop` was reviewed by a human and merged.
- [ ] The branch was deleted.
- [ ] The issue is in **Done** and closed.

## 7. References

- [Use Case Specification Document](Use%20Case%20Specification%20Document.md) — the {{unit of work}} definitions and their flows.
- [Testing Specification Document](Testing%20Specification%20Document.md) — how the tests are written.
- [System Requirements Document](System%20Requirements%20Document.md) — functional/non-functional requirements.
- [Technology Stack Document](Technology%20Stack%20Document.md) — technologies and versions used.
- [CONTRIBUTING.md](../CONTRIBUTING.md) — building, testing, the branching model, versioning, and releasing.
