# create-nuget-publish-workflow

Generates a tag-triggered GitHub Actions workflow that packs a .NET project and
publishes its NuGet package(s) to **nuget.org** and **GitHub Packages**.

## What it does

It writes `.github/workflows/publish-package.yml` into the target repository and
picks one of two strategies based on how many packable projects the solution has:

| Strategy | When | Tag format | Extras |
|---|---|---|---|
| **Single-package** | Exactly one packable project | any version tag — `1.2.3` or `v1.2.3` | none |
| **Multi-package** | More than one packable project | `<PackageId>@<version>` | copies `scripts/release.py` helper |

A project counts as **packable** when it opts in — an explicit `<PackageId>`,
`<IsPackable>true</IsPackable>`, or `<GeneratePackageOnBuild>true</GeneratePackageOnBuild>`
— and isn't excluded as an `<IsPackable>false</IsPackable>` project, a test project,
or an executable without a package id. The signals are read from the csproj
together with the `Directory.Build.props` above it, so a property set once for a
whole folder counts. So a repo with one library plus several test
projects is still *single-package*. The same rule lives verbatim in
[generate-project-docs](generate-project-docs.md) (its .NET section), so the two skills never
disagree about what a repository ships.

The **multi-package** strategy additionally needs an explicit `<PackageId>` per
project, because its tags are `<PackageId>@<version>`. A project that packs under
the default id is packable but not addressable — the skill says so and asks you to
set the id rather than guessing one.

## When to use it

Ask for it when you want to:

- "publish to NuGet" / "add a release or publish workflow"
- "set up the GitHub Action to publish the package(s)"

**It requires a repository that actually ships a package.** If nothing is packable,
it stops and says so rather than generating a workflow with nothing to publish —
making a project packable is your decision, not its.

Skip or adapt it when:

- the repo publishes somewhere other than nuget.org and GitHub Packages — adapt
  the publish steps;
- you want a README, a CONTRIBUTING.md or a documentation site — that is
  [generate-project-docs](generate-project-docs.md);
- there is no project yet — that is [scaffold-project](scaffold-project.md), whose
  NuGet library path offers to run this skill afterwards.

## How it works

1. **Analyze the repo.** Detects packable projects from the repository root — not
   just `src/`, since not every repo has one — with a `grep` or its PowerShell
   equivalent, and reads each for `<PackageId>`, `<Version>`, and
   `<TargetFramework>` / `<TargetFrameworks>`. Stops here if nothing is packable.
   A project whose version is not a literal `<Version>` in its csproj (set in
   `Directory.Build.props`, via `<VersionPrefix>`, or by MinVer or
   Nerdbank.GitVersioning) is called out; in a multi-package repo the skill stops,
   because `release.py bump` edits `<Version>` in the csproj.
2. **Count them** to pick single- vs. multi-package.
3. **Write the workflow** from the matching template in `templates/`, filling the
   `__UPPER_CASE__` placeholders. The SDK comes from `global.json`
   (`global-json-file`) when the repo has one; otherwise it is the highest
   `netN.0` the packable projects target (`N.0.x`), and for `netstandard*` /
   `net4*`-only targets the skill asks.
4. For multi-package, also copy `templates/release.py` to `scripts/release.py`.
5. **Align `CONTRIBUTING.md`'s Releasing section**, when the repo has one, with
   what the workflow now enforces.
6. **Report the follow-ups** you must do yourself (see below).

Both jobs otherwise behave identically: checkout the tag → **verify the tagged
commit is on `main`** → set up .NET → validate the tag version against the
project's evaluated version (`dotnet msbuild -getProperty:Version`) → restore →
pack (Release, with `RepositoryUrl` set to the GitHub repository so GitHub Packages
links the package to it) → log in to nuget.org with
[Trusted Publishing](https://learn.microsoft.com/nuget/nuget-org/trusted-publishing)
(`NuGet/login`) → `dotnet nuget push` to nuget.org then GitHub Packages, each with
`--skip-duplicate`. Only released code — what reached
`main` through a `release/*` pull request — can be published.

## What it refuses to do

| Temptation | What the skill does instead |
|---|---|
| Add `<PackageId>` so there's something to publish | Stops and asks — making a project packable is a release decision |
| Count test projects toward the strategy | Excludes them; one library plus three test projects is *single-package* |
| Use multi-package "for flexibility" | Lets the count decide; one package gets the simpler tag flow |
| Hardcode the SDK version | Uses `global.json` when there is one, otherwise the highest `netN.0` the packable projects target |
| Store a nuget.org API key as a secret | Uses Trusted Publishing — keys created since 2026-08-17 expire after 30 days |
| Infer the package id from the folder name | Reads `<PackageId>` — a guessed id produces tags nothing responds to |
| Skip `release.py` as mere ergonomics | Copies it; it is what makes per-package tagging usable, and it pushes tags one at a time on purpose |
| Drop the tag-on-main check because only the owner tags | Keeps it, before the build; a tag on any other branch publishes unreleased code |

## Files in this skill

| Path | Purpose |
|---|---|
| `SKILL.md` | The skill instructions. |
| `templates/single-package.yml` | Workflow for a one-package repo. |
| `templates/multi-package.yml` | Workflow for a multi-package repo. |
| `templates/release.py` | Interactive bump/tag/push helper for multi-package repos: bumps on the release branch (refuses `main`), tags and pushes only commits on `origin/main`. |

## After it runs — your responsibilities

- **Set up Trusted Publishing on nuget.org** — the workflow stores no API key:
  create a Trusted Publishing policy on nuget.org for the repository owner, the
  repository, and the workflow file `publish-package.yml`; add a `NUGET_USER`
  repository secret holding your nuget.org profile name (the user name, not the
  email address). The policy must be activated by a first publish within 7 days
  of its creation. `GITHUB_TOKEN` is automatic, and the workflow already requests
  `packages: write` and `id-token: write`.
- **Release, single-package:** set `<Version>` and finalize `CHANGELOG.md` on a
  `release/<version>` branch, merge its pull request into `main`, then tag the merge
  commit (the tag must equal the project's version):

  ```bash
  git switch main
  git pull
  git tag 1.2.3
  git push origin 1.2.3
  ```

  Use the form of the repository's newest version tag (`1.2.3` or `v1.2.3`; see
  `git tag --sort=-creatordate`); with no version tags yet, the bare `1.2.3`. The
  workflow accepts both.
- **Release, multi-package:** on the release branch,
  `python3 scripts/release.py bump <project> patch`; after the merge, on `main`,
  `python3 scripts/release.py` (interactive) or `tag <project>` and `push <project>`.
  On Windows, run `py scripts/release.py`.
- Restrict who can create version tags (a tag ruleset, for example "Version
  tags"), since a tag is a publish.

> The release helper pushes tags one at a time on purpose — GitHub drops the push
> event past three tags in a single push, so batch-pushing would publish nothing.
