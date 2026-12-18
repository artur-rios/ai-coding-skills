# generate-specs-from-brainstorm

Expands a human-written `Brainstorm.md` into **fourteen structured project
documents** and a **starting GitHub backlog** — an informal `initial/` set you read
to understand the project in ten minutes, a formal `requirements/` set an
implementer (human or agent) builds from, a root README that tracks the milestones
and issues derived from the use cases, and the `CHANGELOG.md` and `CONTRIBUTING.md`
beside it.

## What it does

- Reads your free-form brainstorm and works out what the documents need that the
  brainstorm doesn't say.
- **Asks about every gap before writing** — one batch per phase. It never invents
  a requirement, a business rule, or a library version.
- Writes `initial/` (four documents), moves `Brainstorm.md` in beside them, then
  **stops** so you can review and edit.
- On your go-ahead, re-reads those four files **from disk** — your edits are what
  feed the formal documents — and writes `requirements/` (seven documents).
- Derives a backlog from the use cases: one issue per `UC-xx`, plus one foundation
  issue for the project scaffold and initial infrastructure, grouped into logical
  milestones, plus a README that tracks them, a `CHANGELOG.md` with an empty
  `## [Unreleased]`, and a `CONTRIBUTING.md` with the build, test, branching,
  versioning and release instructions.
- **Stops again** before creating anything on GitHub, then creates the milestones,
  the foundation issue, and the use-case issues, and fills the README with their
  real numbers.
- Runs a traceability and consistency pass before reporting: every requirement is
  exercised by a use case, every use case has exactly one issue, every cross-link
  resolves, no template scaffolding survives.

## When to use it

Ask for it with phrases like "turn my brainstorm into docs", "generate specs from
Brainstorm.md", "create the requirements documents for this project", "expand
these notes into a vision and requirements doc", or "break the specs into
milestones and issues".

It needs a brainstorm or free-form notes to expand. Without them it stops, and
offers to wait while you write one or to interview you into a `Brainstorm.md`.

It is **not** for documenting existing code — for a README and a docs site, use
[generate-project-docs](generate-project-docs.md). This skill writes documents
and a backlog only; it writes no code. The foundation issue it creates is
implemented by [scaffold-project](scaffold-project.md); each use-case issue by
[implement-use-case](implement-use-case.md), or several at once by
[implement-use-cases-batch](implement-use-cases-batch.md).

## What you get

`initial/` and `requirements/` are siblings at the project root, and the brainstorm
ends up inside `initial/` beside the documents it produced:

```text
<project-root>/
├── README.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── initial/
│   ├── Brainstorm.md
│   ├── Project Overview.md
│   ├── Technology Stack.md
│   ├── Workflow.md
│   └── Business Rules.md
└── requirements/
    ├── Vision Document.md
    ├── System Requirements Document.md
    ├── Use Case Specification Document.md
    ├── Development Workflow Document.md
    ├── Operations & Infrastructure Document.md
    ├── Technology Stack Document.md
    └── Testing Specification Document.md
```

The project root is the folder the brainstorm was found in — unless it was already
inside a folder named `initial/`, in which case the root is that folder's parent.

**`initial/`** is deliberately loose — prose and tables, no numbered sections. The
one exception is `Business Rules.md`, whose `BR-xx` rules are traced into the
formal requirements later.

**`requirements/`** is formal — numbered sections, identifier schemes, traceability
tables, and mermaid diagrams (context, ER, state, and flow).

**`README.md`** is the entry point for someone who uses or operates the project:
overview, an index of every specification document, installation (install,
configure, run), the roadmap and backlog tables, and short **Changelog** and
**Contributing** sections linking the other two root files. It carries no
contributor content.

**`CHANGELOG.md`** follows [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/),
states that the project adheres to Semantic Versioning, and starts with an empty
`## [Unreleased]`.

**`CONTRIBUTING.md`** holds what a contributor needs: prerequisites, build, the
test commands from the Testing Specification, the branching model (`feature/` and
`fix/` branches from and into `develop`; `release/x.y.z` snapshots of `develop`
into `main`, merged with a merge commit and tagged `vx.y.z`), Conventional Commits
and the rule to record every noticeable change under `## [Unreleased]` in the same
pull request, versioning (SemVer, with what major / minor / patch mean for this
kind of project and where the version lives), and releasing. It names a Branch
Policy check and rulesets only if the repository already has them; otherwise it
says the model is meant to be enforced by them (branch protection, off GitHub) and
is a convention until they exist.

## The backlog

| Concept | Rule |
|---|---|
| Issue | Exactly one per `UC-xx`, plus exactly one foundation issue — `issue count = use cases + 1`. Nothing else; a third kind of issue is invented work. |
| Foundation issue | Created first, so every use-case issue has a codebase to land in. Covers the project scaffold and initial infrastructure — repository layout, dependencies, configuration, persistence bootstrap, test project, CI — as far as the Operations & Infrastructure and Technology Stack documents specify them. The `IR-xx` requirements become its Definition of Done, not issues of their own. |
| Milestone | A deliverable slice, not a sprint or a category. 3–7 for a typical project, dependency-ordered: `M-01 — Foundation` holds the foundation issue alone, then one milestone per domain area, then cross-cutting and hardening where the documents define them. |
| Who implements them | The foundation issue: [scaffold-project](scaffold-project.md). The use-case issues: [implement-use-case](implement-use-case.md) and [implement-use-cases-batch](implement-use-cases-batch.md). |
| Operational use cases | A health endpoint or a maintenance job is a `UC-xx` in the Use Case Specification Document, continuing its numbering, and gets an issue like any use case; the Operations & Infrastructure Document links to it. |
| Issue bodies | Their links into the documents are absolute (`https://github.com/<owner>/<repo>/blob/<default-branch>/requirements/…`), so the documents must be pushed for them to resolve — the skill checks first, and asks you to push. |
| README tracking | Roadmap: `Closed` (`0 / N`) and `Status` columns. Backlog: a `Status` column per issue. `planned` before the issues exist, `open` once they do; from then on, the pull request that closes an issue sets its row to `done` and updates its milestone's count — the convention the implement skills follow. |
| Due dates | Never invented. Omitted unless you give real ones. |
| Re-runs | Milestones and issues whose titles already exist are skipped, not recreated. Existing titles are read across every page. |

Creating them on GitHub happens only after you approve the plan. If you decline —
or if `gh` isn't available, isn't authenticated, the repo has no GitHub remote, or
the tracker you named in Phase 1 is on another host (GitLab, Azure DevOps, Jira) —
the README roadmap stands as the plan and the skill says so. It does not improvise
another tracker's API.

## The two workflow documents

They are complementary, not duplicates:

| Document | Answers |
|---|---|
| `initial/Workflow.md` | *How do I deliver one unit of work?* — the operational, step-by-step flow an implementer follows, with the pause gates where an agent must stop and ask. |
| `requirements/Development Workflow Document.md` | *What is the process?* — the normative branch pattern, issue status lifecycle, testing gate, and Definition of Done. |

The formal document **formalizes** the approved `initial/Workflow.md`. Where the
two could disagree, the version you approved wins. Both carry the same approval
gates — the design and plan before the branch, then before Testing, before the
pull request, and before Done, with only Todo → In Progress made unattended — and
the same rule for tests: grown with the implementation, in the order the Testing
Specification sets.

Both name the **tracker** (host and repository URL) and the **status mechanism**
you gave in Phase 1 — a project board's Status field, existing labels, or none.
With none, issues are only open or closed, and closing the issue is the only
tracker action.

Both default to the `develop` flow: each unit of work is branched from `develop`,
records its change under `## [Unreleased]` in `CHANGELOG.md` and marks its README
backlog row done on the same branch, and is merged into `develop` through a
reviewed pull request. Releases — `release/x.y.z` into `main` — are described in
`CONTRIBUTING.md`, which the Development Workflow Document links.

## Identifier schemes

| Identifier | Meaning | Defined in |
|---|---|---|
| `BR-xx` | Business rule | `initial/Business Rules.md` |
| `F-xx` | Feature | Vision Document |
| `FR-<AREA>-xx` | Functional requirement (area code per domain area) | System Requirements Document |
| `NFR-xx` | Non-functional requirement | System Requirements Document |
| `IR-xx` | Platform requirement | Operations & Infrastructure Document |
| `UC-xx` | Use case | Use Case Specification Document |
| `AF-xx` | Alternative flow, numbered within its use case | Use Case Specification Document |
| `M-xx` | Milestone | GitHub milestone titles and the README roadmap |

Identifiers are never renumbered. A dropped requirement is marked withdrawn rather
than shifting everything below it.

## How it works

1. **Locate** the brainstorm and derive the project root. If `initial/`,
   `requirements/`, or a root README, CHANGELOG or CONTRIBUTING already has
   content, offer to resume an earlier run — at step 7 when `initial/` is complete
   and `requirements/` absent, at step 11 when `requirements/` is complete — and
   otherwise stop and ask.
2. **Inventory Phase 1 gaps** against the per-document checklists.
3. **Ask** everything missing, in one batch.
4. **Write `initial/`** — three inline outlines plus the `Workflow.md` template.
5. **Move `Brainstorm.md`** into `initial/` (with `git mv` when it's tracked).
6. **Stop for review.** This gate is the point of the phased design: a misreading
   caught here doesn't contaminate seven formal documents.
7. **Re-read from disk** on your go-ahead.
8. **Inventory Phase 2 gaps** and ask in one batch.
9. **Write `requirements/`** in dependency order — Technology Stack first, so
   every later document links to it instead of restating versions.
10. **Verify** traceability, links, leftover scaffolding — no `TBD`, `TODO`,
    `{{token}}` or HTML comment, found with `grep` or `Select-String` — and
    workflow consistency.
11. **Derive** the issues — one per use case plus the foundation issue — and group
    them into milestones.
12. **Write the README, CHANGELOG and CONTRIBUTING**, with the roadmap and
    backlog as a plan.
13. **Stop for approval** before anything is created on GitHub.
14. **Create** the milestones and issues — after checking the documents they link
    to are pushed — then fill the README with real numbers and `open` statuses.
15. **Verify and report** the files, the backlog, who implements what (the
    foundation issue is `scaffold-project`'s), any defaults applied, any deferred
    decisions, and the repository set-up CONTRIBUTING describes but the skill does
    not perform — creating `develop` and making it the default branch, a Branch
    Policy workflow, and the *Develop: PRs only*, *Main: release PRs only* and
    *Version tags* rulesets.

## What it refuses to guess

Only three things are defaulted without asking, and each is named in the final
report so you can correct it: the project name, the two-letter requirement area
codes, and which entities appear in a diagram.

Everything else — the database, the auth model, the deployment target, a library
version, the install, build and test commands in the README and CONTRIBUTING —
is a question. When you
don't know a version yet, it records `latest stable at implementation time` rather
than inventing a number.

## Files in this skill

| Path | Purpose |
|---|---|
| `SKILL.md` | The skill instructions and the three-phase procedure. |
| `references/doc-conventions.md` | ID schemes, traceability rules, cross-link encoding, diagram and table style. |
| `references/gap-questions.md` | Per-document checklists of required inputs, and the questions to ask when they're missing. |
| `references/github-backlog.md` | How use cases become issues, how issues group into milestones, the `gh` commands, and the README tracking format. |
| `templates/README.md` | Skeleton for the project README, roadmap, and backlog. |
| `templates/CHANGELOG.md` | Skeleton for the Keep a Changelog file with an empty `## [Unreleased]`. |
| `templates/CONTRIBUTING.md` | Skeleton for prerequisites, build, tests, branching, commits and the changelog, versioning, and releasing. |
| `templates/Workflow.md` | Skeleton for the agent-facing delivery workflow. |
| `templates/Vision Document.md` | Skeleton for the Vision Document. |
| `templates/System Requirements Document.md` | Skeleton for functional/non-functional requirements, data model, and traceability. |
| `templates/Use Case Specification Document.md` | Skeleton for actors, use cases, alternative flows, and state diagrams. |
| `templates/Development Workflow Document.md` | Skeleton for the normative delivery process. |
| `templates/Operations & Infrastructure Document.md` | Skeleton for platform, configuration, logging, health, and delivery. |
| `templates/Technology Stack Document.md` | Skeleton for the single-source-of-truth technology and version tables. |
| `templates/Testing Specification Document.md` | Skeleton for how tests are written, named, and run. |

## What you get back

Fourteen documents, a GitHub backlog of milestones and issues, a list of the defaults
applied, the decisions explicitly deferred, and the verification results — with
review gates where your edits actually change what gets generated next, and before
anything is created outside your working tree.
