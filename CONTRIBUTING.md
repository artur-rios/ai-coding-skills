# Contributing

This repository lives at <https://git.techcraftsmen.net/artur-rios/ai-coding-skills>; the GitHub repository is a
read-only mirror of it. Open pull requests on the git server.

## Prerequisites

- Git
- To change the sync scripts: a POSIX shell for `sync-skills.sh`, and PowerShell for `sync-skills.ps1`
  ([PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell) on Linux and macOS)
- An agent that loads skills, such as [Claude Code](https://docs.claude.com/en/docs/claude-code),
  [Codex](https://developers.openai.com/codex), [Gemini CLI](https://geminicli.com) or [opencode](https://opencode.ai),
  to try a skill out

## Skill anatomy

Every skill in this repository follows the same shape, so one is readable once you
have read another:

| Section | Contains |
|---|---|
| `# Title` + `## Overview` | What the skill produces, and a **Core principle:** — the one rule that resolves the ambiguous cases. |
| `## When to Use` | Trigger phrases, the **precondition** that scopes the skill to the situations it's for, and a *Skip / adapt if* list naming the skill that handles the neighbouring case. |
| *(domain sections)* | Optional. Anything the reader needs before the red flags make sense — a detection rule, a naming convention, a hard constraint. |
| `## Red Flags — STOP and Re-read the Procedure` | The rationalizations that precede the skill's real failure modes, each with the correction; then a Rationalization / Reality table. |
| `## Procedure` | "Create a todo per step.", then `### N.` steps in execution order. |
| `## Quick Reference` | The decisions and their rules, condensed to tables. |
| `## Common Mistakes` | What goes wrong in practice, phrased as **bold lede** + why it matters. |

Two conventions carry across skills:

- **Preconditions are checked, not assumed.** A skill scoped to a situation says so
  in its `description` and verifies it in step 1, then stops rather than
  improvising. `generate-project-docs` and `create-nuget-publish-workflow` share
  their packable-project rule **verbatim** so they can never disagree about what a
  repository ships.
- **Skills defer to the project.** Where a repository documents its own convention —
  a testing standard, a workflow, a branch pattern — the document wins and the
  skill says which it followed.

## Any agent, any OS

The repository is public and its skills are used beyond the author's machines, so every skill works in any agent that
reads the [Agent Skills](https://agentskills.io/specification) format, on Linux, macOS and Windows:

- **Front matter** holds `name` and `description` only. `name` is the folder's name — lowercase letters, digits and
  single hyphens, at most 64 characters — and `description` is at most 1024 characters. The `lint` check enforces
  both.
- **No agent's own vocabulary.** Instructions describe the action — "ask the user", "create a todo per step", "read
  the file" — never a tool name one agent has and another does not.
- **Commands for every OS** whenever a skill tells the agent or the user to run one that differs between them: the
  PowerShell form next to the POSIX one, or a note on what changes on Windows.
- **Files keep LF line endings** (`.gitattributes`), and the sync scripts copy them byte for byte.

## Adding or editing a skill

A skill is a top-level directory containing a `SKILL.md` file with YAML frontmatter (`name` + `description`) and a set
of instructions, optionally alongside templates and reference files. Agents match skills by the `description` field,
and load the templates and reference files relative to `SKILL.md`.

To add one:

1. Create `<skill-name>/SKILL.md` following the [skill anatomy](#skill-anatomy) above, with any templates or reference
   files in `templates/` and `references/` next to it.
2. Write `docs/<skill-name>.md`, explaining what the skill does, when it triggers, how it works, and what files it
   contains.
3. Add the skill to the [README](./README.md): a row in the *Skills in this repository* table linking its docs page,
   and its folder in the *Repository layout* tree.
4. If it handles a case next to an existing skill's, name it in that skill's *Skip / adapt if* list, and the other
   skill in its own.

When editing a skill, keep its docs page and its README row in step with it.

## Syncing the skills to your agents

Two scripts mirror every skill in this repository (any top-level directory containing `SKILL.md`) into the skill
folders of your agents, and ignore everything else: `sync-skills.sh` for Linux and macOS (POSIX `sh`, so it runs in
bash, dash, zsh and BusyBox alike) and `sync-skills.ps1` for Windows (Windows PowerShell 5.1 and PowerShell 7). They are
twins — the same options, the same `.env`, the same manifest and the same output — so **a change to one is made to the
other in the same pull request**, and tried in both.

Installing and updating are described in the [README](./README.md#using-these-skills). Without a `.env`, both install
into `~/.claude/skills` (Claude Code) and `~/.agents/skills` (Codex, Gemini CLI, opencode); a `.env` copied from
`.env.example` replaces those with its own `<NAME>_SKILLS=<folder>` lines. `.env` is git-ignored; never commit it.

```bash
./sync-skills.sh                          # every target
./sync-skills.sh --target CLAUDE_SKILLS   # only the named targets
./sync-skills.sh --dry-run                # show what would be copied and removed
./sync-skills.sh --update                 # git pull --ff-only first, then sync
```

The PowerShell spellings are `-Target`, `-WhatIf` and `-Update`.

For each target, the script copies every skill (replacing an older copy, leaving an identical one alone), then removes
the skills this repository **no longer ships** — a renamed or merged skill would otherwise keep competing with its
replacement for the same requests — and finally writes `.ai-coding-skills.manifest` there, listing what it installed. A
skill is removed only if this repository shipped it: its name is in that manifest, or it appears in this repository's
git history (which covers copies synced before the manifest existed), and its folder still holds a `SKILL.md`. Skills
from any other source in the same folder are never touched, and a symlinked skill is replaced as a link, never followed.

The sync mirrors the **checked-out branch**. Keep your installs on a separate clone of `main`, updated with `--update`,
and to try a branch's skills out, run the script from your working clone on that branch: the next scheduled update
puts the released skills back.

## Branching and pull requests

`develop` is the integration branch and the base for all new work; `main` only holds released skills.

Branch off `develop` — `feature/<name>` for new skills or behaviour, `fix/<name>` for fixes (lowercase letters, digits,
`.`, `_` and `-` in the name) — and open a pull request back into `develop`. Renovate's `renovate/*` dependency-update
branches are accepted into `develop` too, and `main` only receives `release/<version>` pull requests.

Pull requests into `develop` and `main` must pass the `branch-policy` check, which Jenkins runs; the repository has no
other CI. Jenkins applies the branching model common to the repositories (`scripts/branch-policy.sh` in yggdrasil), then
[`ci/branch-policy.sh`](ci/branch-policy.sh), configured in [`yggdrasil.yml`](yggdrasil.yml), which holds a release to
its changelog. Direct pushes, force pushes and deletion of `develop` and `main` are rejected, and `main` takes merge
commits only.

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) with a lowercase subject, e.g.
`feat: add scaffold-project skill` or `fix: scope skills and align them on one pattern`. The
`commit-staged-changes` skill in this repository writes them.

Record every change a user of the skills would notice under `## [Unreleased]` in [CHANGELOG.md](./CHANGELOG.md), in the
same pull request that makes it.

## Versioning

Semantic Versioning (SemVer). The public API of this collection is what a user of the skills relies on: each skill's
name, the requests that trigger it (its `description`), the inputs it asks for, and the files it generates in their
repositories.

- **Major** — a skill is renamed or removed, stops triggering on requests it used to handle, needs an input it did not
  need before, or generates files a repository built with the previous version cannot keep using as they are.
- **Minor** — a new skill, or new behaviour in an existing one that leaves those things working: a new optional input,
  an additional generated file, a practice brought up to date.
- **Patch** — corrections to instructions, templates or documentation that do not change what a skill asks for or
  generates.

The version is not stored in any file: a release's version is its `## [<version>]` heading in
[CHANGELOG.md](./CHANGELOG.md) and its `v<version>` tag on `main`.

## Releasing

1. A release branch is a snapshot of `develop` and carries no commits of its own, so prepare the release on `develop`
   first, in a `feature/` or `fix/` branch merged like any other: rename `## [Unreleased]` in
   [CHANGELOG.md](./CHANGELOG.md) to `## [<version>] - <yyyy-mm-dd>` above a fresh, empty `## [Unreleased]` and update
   the links at the bottom. Then cut `release/<version>` from the updated `develop` and open a pull request into
   `main`. Only `release/*` branches can be merged into `main`; the branch policy check rejects a release branch that
   carries a commit `develop` does not have, whose CHANGELOG has no section for its version, or whose version is
   already tagged.
2. Once it is merged, tag the merge commit on `main`:

   ```bash
   git switch main
   git pull
   git tag v<version>
   git push origin v<version>
   ```

3. Machines whose install clone of `main` runs `--update` on a schedule pick the release up on their next run; on the
   others, run `sync-skills.sh --update` (`sync-skills.ps1 -Update`) in that clone (see
   [Syncing the skills to your agents](#syncing-the-skills-to-your-agents)).

Only the repository owner can push tags ("Version tags" ruleset).
