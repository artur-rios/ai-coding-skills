# Changelog

All notable changes to this skill collection are recorded in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- The README's update recipes say how to run them once a day instead of hourly, for systemd, launchd and Task
  Scheduler, and the Windows task makes up a run the computer was off for.
- `generate-project-docs` gives the docs toolchain of Docsy 0.19 where it gave Docsy 0.18's: `@docsy/theme` `^0.19.0`,
  Hugo 0.173.1 or newer (0.173.2 in the Pages workflow) and `sass-embedded` 1.109.0.
- `scaffold-project`'s functional test fixture starts `postgres:19-alpine`, not `postgres:16-alpine`.
- `generate-project-docs` and `scaffold-project` no longer say Docsy needs Hugo's extended edition, a requirement
  Docsy 0.19.0 dropped, and no longer call Docsy Google's theme: it is a Linux Foundation project since 0.18.0.

## [2.0.0] - 2026-12-18

### Added

- `guide-step-by-step`, which walks the user through a task they carry out themselves, such as configuring an app on
  their own server: it gathers what the task needs, plans numbered steps, and gives one step per message with the exact
  command, where to run it and what to expect, then waits for the output and checks it before the next step. It
  writes each command for the target's own shell, on Linux, macOS or Windows.
- `sync-skills.sh`, which installs the skills on Linux and macOS with nothing but `sh` and `git`, the twin of
  `sync-skills.ps1`.
- `--update` (`-Update`), which pulls the clone (`git pull --ff-only`) before syncing, and the README's recipes to run it
  on a schedule with a systemd user timer, a launchd agent or a Windows scheduled task, so every machine stays on the
  current skills.
- Gemini CLI support: the skills install into `~/.agents/skills`, the folder of the Agent Skills standard that Codex,
  Gemini CLI and opencode read.
- The `lint` check enforces the Agent Skills limits on the front matter: a lowercase, hyphenated `name` of at most 64
  characters and a `description` of at most 1024.

### Changed

- The sync scripts need no `.env`: without one, they install into `~/.claude/skills` and `~/.agents/skills`. A `.env`
  lists its own folders, as any `<NAME>_SKILLS` line, and a folder may start with `~`, so one file works on every OS.
  A path that isn't absolute on the running system is skipped instead of being created under the current folder.
- `sync-skills.ps1` runs in the Windows PowerShell 5.1 built into Windows as well as PowerShell 7. It leaves identical
  copies alone, writes the manifest without a byte order mark, removes only the link of a symlinked skill, and keeps
  syncing the other targets when one fails.
- `create-nuget-publish-workflow` publishes to nuget.org with Trusted Publishing (`NuGet/login`) instead of a stored
  `NUGET_API_KEY`, since nuget.org API keys now expire after 30 days. **Upgrading:** create a Trusted Publishing policy
  on nuget.org for the repository and `publish-package.yml`, add a `NUGET_USER` secret with the nuget.org profile name,
  and remove `NUGET_API_KEY`.
- `generate-specs-from-brainstorm` writes a README backlog with a `Status` column and a roadmap with separate `Closed`
  and `Status` columns, kept current by each use case's pull request; names the tracker and how an issue's stage is
  recorded; gives the Development Workflow Document the same approval gates as `Workflow.md`; specifies operational
  use cases in the Use Case Specification; resumes an earlier run; and hands the foundation issue to `scaffold-project`.
- `implement-use-case` and `implement-use-cases-batch` follow the tracker's status mechanism, close the issue
  themselves after the merge (closing keywords do nothing on a non-default base), read the generated README layout
  without asking, and raise an open foundation issue or earlier milestone first.
- `implement-use-cases-batch` runs on GitHub only, quotes the project's own "an agent must not merge" rule in the
  authorization request, waits for every check (required or not), merges pinned to the checked commit and confirms it
  merged, and merges a moved base into the branch instead of rebasing.
- `scaffold-project` takes over the foundation issue in a repository holding only the specification documents, works
  with remotes other than GitHub (`{{RepoUrl}}`, branch protection instead of rulesets), defaults the Spring Boot Java
  version to the installed JDK, and names Trusted Publishing for NuGet libraries.
- `generate-project-docs` pins the docs toolchain the way Docsy documents it — `sass-embedded` as an exact dev
  dependency, the site built through npm scripts, Hugo 0.166.0, Node.js LTS — takes the default branch and the Pages
  base URL from the repository, and keeps an existing Pages workflow.
- `scaffold-project` and `generate-project-docs` default to MIT under the author's own name; the Artur Rios Attribution
  License is the default only when the author is Artur Rios.
- `commit-staged-changes` follows a commit convention the repository documents itself, stops when a merge or rebase is
  in progress or a hook fails (never `--no-verify`), and writes the message file without a byte order mark.
- Commands that differ between systems now come with their PowerShell form across the skills.

### Fixed

- `scaffold-project`'s .NET web API: test projects use xUnit v3 (`xunit.v3.mtp-off`), which `ArturRios.Util.Test`
  requires — they did not compile; packages that version with .NET stay on the target runtime's major, so restore no
  longer fails now that .NET 11 is out; EF sensitive-data logging is off outside Development and Local; docker-compose
  defaults to Production; JWT secrets under 32 bytes fail at startup; CORS no longer allows credentials; Docsy's theme
  dependencies install with `npm run install:theme-deps`.
- `scaffold-project`: the TypeScript `tsconfig.json` loads `@types/node` (TypeScript 6 stopped by default), the Spring
  Initializr call URL-encodes its fields, Rust's unit-test command matches the crate kind, the Flutter verification
  runs from the right folder, and Python names are kebab-case.
- `create-nuget-publish-workflow` reads the evaluated project version, takes the SDK from `global.json` or the highest
  target framework, counts `Directory.Build.props` when detecting packable projects, sets `RepositoryUrl` for GitHub
  Packages, and `release.py` keeps a csproj's line endings.
- `generate-project-docs`: the Swagger UI path resolves under the site's base path, Hugo sites configured in YAML or
  JSON are detected, the Go coverage command creates its folder, and links use the default branch, not `main`.
- `generate-specs-from-brainstorm` links issue bodies to the documents by absolute URL, reads existing milestones and
  issues across every page, removes every template comment, and no longer claims a Branch Policy check that does not
  exist yet.
- `implement-use-case` and `implement-use-cases-batch` scope "never `main`" to repositories where `main` takes only
  release pull requests, and read an ambiguous flow by its observable outcome.
- `create-unit-tests` runs Rust unit tests on binary-only crates and drops pytest's `-m unit` when a project doesn't
  mark its suites.
- `guide-step-by-step` backs files up outside the service's config folders and follows symlinks, applies a socket-
  activated SSH port change on Ubuntu, and restarts a systemd unit after `daemon-reload`.

## [1.0.0] - 2026-10-19

The first release. It holds:

### Added

- Skills for .NET work: `create-unit-tests` and `create-nuget-publish-workflow`.
- `generate-project-docs`, which documents an existing project in any stack — a library published as packages
  (NuGet, npm, PyPI, crates.io, Maven Central, pub.dev, Go modules) or an application (API, web app, CLI, worker,
  mobile app) — with a README for its users (a package table, registry badges and install commands for a library;
  configure, run and deploy for an application), a CHANGELOG.md and a CONTRIBUTING.md, plus a Hugo docs site on the
  Docsy theme that renders those two files, with application pages (Swagger UI over a committed OpenAPI document) and
  an optional test coverage report, deployed to GitHub Pages.
- `scaffold-project`, which bootstraps a new repository in any stack — .NET (the layered DDD + CQRS web API, a minimal
  web API, a NuGet library, any `dotnet new` template), Spring Boot, Python, Node.js / TypeScript, React with
  shadcn/ui, Angular with spartan/ui, Rust, Flutter, or another one through a generic path. It asks for the technology
  and the project kind only when the request doesn't name them, asks a NuGet library's package metadata and writes it
  into the csproj, and lands every stack on one shape: `src/`, `tests/`, `docs/`, README, CHANGELOG, CONTRIBUTING,
  LICENSE, `.wakatime-project`, `.editorconfig`, `.gitattributes`, `.gitignore` and the branch policy.
- `commit-staged-changes`, which commits the staged files with a lowercase Conventional Commits message.
- A specs-to-delivery chain: `generate-specs-from-brainstorm` (project documents, README backlog, GitHub milestones and
  issues), `implement-use-case` (one use case to a review-ready pull request, with approval gates) and
  `implement-use-cases-batch` (a range of use cases, unattended).
- A documentation page per skill in `docs/`, and `sync-skills.ps1` to copy every skill to the agents' skill folders
  configured in `.env`.
- The `develop` / `release/<version>` / `main` branching model for this repository, enforced by the Branch Policy
  workflow, with the versioning and release process described in CONTRIBUTING.md.

### Changed

The skills now generate and follow the practices the author's repositories use: a README for consumers and operators
only, a Keep a Changelog `CHANGELOG.md` and a `CONTRIBUTING.md` beside it, docs sites that render those two files
instead of copying them, and the `develop` / `release/<version>` / `main` branching model.

- `generate-nuget-lib-docs` writes `CHANGELOG.md` (SemVer, `## [Unreleased]`, compare links from the real tags,
  upgrade guides under `### Upgrading from <X>.x to <Y>.0`) and `CONTRIBUTING.md` (build, `Category` Unit / Functional
  tests, branching, versioning, releasing), and moves contributor material out of the README. The README's fixed
  sections are now Upgrading (when there is a guide), Changelog, Contributing and Legal Details, linking the files by
  absolute GitHub URL because the README is packed into the package; the Versioning and Build-test-publish sections
  are gone, and SemVer is no longer asked about.
- `generate-nuget-lib-docs` builds the Hugo site on the `@docsy/theme` npm package instead of a git submodule, adds
  Changelog and Contributing pages that render the root files through a `repo-file` shortcode, removes contributor and
  release pages from existing sites, and deploys through the GitHub Pages actions, rebuilding when `CHANGELOG.md` or
  `CONTRIBUTING.md` change.
- `create-nuget-publish-workflow`'s workflows refuse to publish a tag whose commit is not on `main`. The multi-package
  `release.py` bumps versions on the release branch, never on `main`, and tags and pushes only commits on
  `origin/main`; its one-step `release` command is gone. The skill aligns the repository's CONTRIBUTING Releasing
  section with it.
- `scaffold-dotnet-project` writes `CHANGELOG.md`, `CONTRIBUTING.md` and `.github/workflows/branch-policy.yml` — a
  library variant for `classlib` and an application variant otherwise — keeps build and test instructions out of the
  README, asks for the GitHub repository when there is no remote, and lists the remote branch and ruleset setup in its
  report.
- `scaffold-dotnet-web-api` writes a consumer- and operator-only README ending in Changelog and Contributing sections,
  plus `CHANGELOG.md` and a `CONTRIBUTING.md` holding the build, test, migration, branching, versioning and release
  instructions. It adds `branch-policy.yml`, runs CI on pull requests into and pushes to `develop` and `main`, lists the
  remote branch and ruleset setup in its report, and its docs site renders `CHANGELOG.md` and `CONTRIBUTING.md` instead
  of a Testing page.
- `generate-specs-from-brainstorm` also writes `CHANGELOG.md` and `CONTRIBUTING.md`; its README keeps only consumer
  and operator content plus the roadmap and backlog, and ends with short Changelog and Contributing sections. Its
  Development Workflow Document and `Workflow.md` branch from and merge into `develop`, record each change under
  `## [Unreleased]` in the same pull request, and point at CONTRIBUTING.md for releases.
- `implement-use-case` and `implement-use-cases-batch` follow the branching model a repository enforces
  (CONTRIBUTING.md, the Branch Policy workflow, a `develop` branch, rulesets): use-case work is cut from `develop` as
  `feature/` or `fix/` and its pull request targets `develop`, never `main`; a workflow document that still says `main`
  is reported. Both add the use case's entry under `## [Unreleased]` in CHANGELOG.md next to the README backlog
  update, and never create a CHANGELOG or touch released sections.
- `implement-use-cases-batch` checks rulesets as well as branch protection for a required review and the allowed merge
  methods, waits for the Branch Policy check, merges only into the integration branch and leaves releases to the owner.
- `create-unit-tests` works in any stack and kind of project: a per-stack reference covers framework detection, where
  tests go (`tests/` in a scaffold-project repository), the Given-When-Then spelling per language, unit markers and
  their CI filters, mocks, data-driven tests and run commands, and the edge-case taxonomy adds async / time and what
  UI components, HTTP handlers, CLIs and data access add.
- `create-unit-tests` marks new test classes with the project's category (`[Trait("Category", "Unit")]` or its own
  marker) when CI runs unit and functional tests as separate filtered jobs.
- `sync-skills.ps1` also removes the skills this repository no longer ships from each target folder — only skills it
  installed (listed in the `.ai-coding-skills.manifest` it now writes there, or found in the repository's git
  history), never anything else in the folder — and syncs to opencode (`OPENCODE_SKILLS`,
  `~/.config/opencode/skills`) as well as Claude Code and Codex. `.env.example` points Codex at `~/.agents/skills`,
  the folder current releases read. The README lists the three agents' skill folders.

### Removed

- `generate-nuget-lib-docs`, generalized into `generate-project-docs`; a .NET library is documented as before.
- `scaffold-dotnet-project` and `scaffold-dotnet-web-api`, merged into `scaffold-project` — the generic `dotnet new`
  scaffold and the layered web API are two of its .NET paths. The next `sync-skills.ps1` run removes the two old
  folders from your agents' skill directories.

### Fixed

- `scaffold-dotnet-project`'s `SKILL.md` frontmatter is valid YAML again (a `: ` in the description broke strict
  parsers), and its template table lists only templates the .NET 10 SDK ships — `blazorserver`, `blazorserver-empty`,
  `blazorwasm-empty`, `angular` and `react` are gone, so `dotnet new` no longer fails on them.
- `scaffold-dotnet-project`'s library variant adds a `<Version>` to the csproj (`dotnet new classlib` writes none), and
  its branch policy reports a missing `<Version>` with an error instead of failing silently.
- `scaffold-dotnet-web-api` follows `ArturRios.Util.WebApi` 5.x: controllers return `result.ToActionResult(…)`,
  the actor plumbing reads the caller with the non-generic `GetUser()` (the generic form returned `null` with the
  default mapper), `Program` / `Startup` use the 5.x `WebApiStartup`, repositories and fakes take the key type
  (`IAsyncRepository<T, long>`, `Entity<long>`), and a command with no payload returns `DataOutput` with an empty
  command output. Step 2b reads the resolved package version instead of every cached one.
- `scaffold-dotnet-web-api` also: pins every `docs/openapi/*.json` to LF instead of heimdall's file name, applies
  `tests/default.runsettings` through `tests/Directory.Build.props` so the `.trx` files CI uploads exist, sets
  `<NAME>_DATA_DATABASETYPE` in the container smoke test, and no longer lists an identity mapper and token issuer it
  does not write.
- `implement-use-cases-batch` no longer stops on a Definition of Done item that asks for a human review: the batch
  authorization stands in for it, and the report says so.
- `create-nuget-publish-workflow`'s single-package workflow asks only for `contents: read` and says to run a manual
  publish from the tag instead of failing the version check on a branch name.
- `create-unit-tests`' examples compile: the quick example passes the payment gateway the worked example's
  `CartService` requires, and the worked example defines `IPaymentGateway`, `Receipt` and `PaymentDeclinedException`.
- `generate-nuget-lib-docs` no longer refers to a Technology Stack Document a library repository does not have, its
  README skeleton renders (nested fences, a real HTML comment), the no-coverage Pages workflow points its own path
  filter at the renamed file, CONTRIBUTING's tag command follows the existing tag prefix, and the Hugo notes no longer
  claim a missing mount source fails the build.
- `generate-specs-from-brainstorm`'s README template changes into the repository directory, not the project name.
- `implement-use-case` and `implement-use-cases-batch` find the workflow documents with a `find` that really skips
  `node_modules` and `.git`.

[Unreleased]: https://github.com/artur-rios/ai-coding-skills/compare/v2.0.0...HEAD
[2.0.0]: https://github.com/artur-rios/ai-coding-skills/compare/v1.0.0...v2.0.0
[1.0.0]: https://github.com/artur-rios/ai-coding-skills/releases/tag/v1.0.0
