# README Issue Tracking

*(Shared verbatim between `implement-use-case` and `implement-use-cases-batch`.
Change it in both or neither.)*

Some projects track their backlog in the repository `README.md` as well as in the
issue tracker — a roadmap of milestones and a per-milestone table of issues. The
layout `generate-specs-from-brainstorm` produces is the common case, but any
equivalent structure counts.

When such tracking exists, finishing a use case means marking its row done there
too. When it does not, this file does not apply — **skip it silently**.

## 1. Does this README track issues?

Read the repository's root `README.md` and look for any of these:

- A `## Roadmap` or `## Backlog` section.
- A table whose rows carry issue references (`#12`, `[#12](…/issues/12)`) or unit
  of work identifiers (`UC-03 — Create order`).
- A milestone table with a status or closed-count column (`2 / 6`, `2 / 6 closed`).
- A checklist of use cases (`- [ ] UC-03 — Create order`).

**One of these present → the README tracks issues.** None present → it does not.

Do not treat a feature list, a "coming soon" paragraph, or a link to the GitHub
issues page as tracking. Those are prose about the project, not a record of work
items, and editing them is not what you were asked to do.

If the README is ambiguous — something that could be a backlog but has no clear
done marker — **ask** rather than inventing one. In a batch, that question belongs
in the authorization request, never mid-batch.

### The generated layout — a known convention

The layout `generate-specs-from-brainstorm` writes needs no question, even before
any row is done:

- A **Roadmap** table with `Closed` (`0 / N`) and `Status` (`planned` / `open` /
  `done`) columns.
- A **Backlog** H3 per milestone, each table ending in a `Status` column
  (`planned` / `open` / `done`).

In it, done is the word `done`, and §2's changes are: the use case's Status cell →
`done`; its milestone's Closed count up by one (`0 / 6` → `1 / 6`); and the
milestone's Status → `done` when this use case closes its last open issue. A README
from an earlier version of that skill carries the count in the Roadmap's Status
column (`0 / 6 closed`) and has no Backlog Status column: update the count where it
is, and mark the row as §3 says.

## 2. What to change

Only the rows this use case actually affects:

| Change | When |
| --- | --- |
| The use case's own row → done | Always, when its row exists |
| The milestone's closed count | When the README shows one (`2 / 6` → `3 / 6`) — this pull request is the one that keeps it current |
| The milestone's status | Only when this use case was the last open one in it |

Nothing else. Do not restructure the tables, do not add columns, do not reorder
rows, do not fix unrelated stale counts. The pull request is about one use case.

## 3. Match the file's own convention

Use the marker the README already uses for completed work. Read a completed row
before writing one — the file will show you the convention:

| If the README uses | Mark done as |
| --- | --- |
| A `Status` column with words | The word the file already uses for done (`done`, `shipped`, `complete`) |
| A `Status` column with emoji | The emoji the file already uses (`✅`) |
| Checkboxes | `- [x]` |
| Strikethrough on closed rows | `~~…~~` |

**If no row is complete yet, there is no convention to copy** — unless the README
is the generated layout (§1), whose done word is `done`. Otherwise pick the most
obvious form for the column that exists — a checked box for checkboxes, `✅` for an
emoji status column — state which you chose at Gate 3 (in a batch, in the
authorization request), and let the user correct it.
Never introduce a second convention into a file that already has one.

## 4. When the row is missing

The README tracks issues but has no row for this use case. That is a real
mismatch, not something to paper over:

- Say so, and show what the README does contain for that milestone.
- Ask whether to add the row or leave the README alone — in a batch, in the
  authorization request, for every use case in scope at once.

Do not silently add the row — a use case missing from the backlog usually means
the README is stale or the use case was never planned, and the user should decide
which.

## 5. Why this happens before the pull request

The README change is committed **on the use case's branch**, so it merges with the
implementation.

Marking the row done pre-merge is not premature: the change is invisible on the
base branch until the pull request merges, and that merge is the moment the use
case is delivered — its issue is closed right after it. Doing it afterwards instead would mean committing straight to the base
branch — outside the one-use-case-one-branch-one-pull-request rule the project's
workflow document defines.

If the pull request is rejected or abandoned, the README change goes with it. That
is the correct outcome.
