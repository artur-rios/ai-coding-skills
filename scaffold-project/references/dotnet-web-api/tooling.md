# Scripts, OpenAPI, CI, docs site, API client

The README, CHANGELOG and CONTRIBUTING are in `repo-docs.md`.

## scripts/

Python 3, standard library only, runnable from the repository root. Commands here
spell it `python`, as the generated `CONTRIBUTING.md` does; on Windows that is `py`
where `python` is not on the path. Every workflow that runs a script sets up
`actions/setup-python` (`python-version: '3.x'`) first, so `python` is Python 3
there too.

### scripts/migrations.py

An interactive menu over `dotnet ef`, and the **only** supported way to touch the
schema. It exists so nobody has to remember which project is the startup project
or which environment file holds the connection string.

- Lists `src/Presentation/<Prefix>.<Name>.WebApi/Environments/.env*`, asks which
  to use, parses it, and puts `<NAME>_DATA_CONNECTIONSTRING` into the subprocess
  environment.
- Menu: **add** a migration (prompts for a name), **remove** the last one,
  **list** them, **apply** pending ones, **generate an idempotent SQL script**.
- Always passes `--project src/Infrastructure/<Prefix>.<Name>.Data
  --startup-project src/Infrastructure/<Prefix>.<Name>.Data` — the Data project
  is its own startup project, which is what `GenerateRuntimeConfigurationFiles`
  in its csproj enables.
- **Masks the password** before printing any connection string.
- Runs `dotnet tool restore` first, so the pinned `dotnet-ef` is used.

Two details the `.env` parser has to get right, because both fail silently:

```python
key, _, value = line.partition("=")     # partition, not split: a connection
                                        # string is full of "=" and only the
                                        # first one separates
```

and a password mask that keys on the whole field name (`password` / `pwd`), not a
substring — `PasswordFile=...` is not a secret.

Put both in module-level functions and cover them in `scripts/test_migrations.py`.
They are pure, they are the parts that leak a password or point at the wrong
database, and the tests workflow runs them before anything else.

### scripts/coverage.py

Runs the suites (or `--report-only`, reusing coverage files CI already wrote),
merges every `coverage.cobertura.xml` with ReportGenerator into
`docs/coverage-report/`, and **fails when merged line coverage is below a
minimum declared in the script**. The threshold lives in the script so a local
run and a CI run answer the same question, and raising it is one edit. Empty the
output directory first — otherwise a page for a deleted class survives forever.

Two things the scaffold has to get right, both measured:

- **Set the floor to what the scaffold actually measures, not to an aspiration.**
  A freshly scaffolded API with both suites collected sits at a little over
  **20%** — `Startup`, the seeder and the design-time factory are large and only
  partly exercised, and there is no domain yet. A 70% floor fails the very first
  CI run, which teaches everyone to ignore the check. Ship `20.0` with a comment
  calling it a ratchet, and raise it as features land.
- **Sum lines across reports; do not average `line-rate`.** Averaging lets a tiny
  fully-covered project offset a large bare one.
- Pass `-filefilters:-**/Migrations/**` — nobody reviews a coverage page for
  EF-generated code, and the model snapshot alone is a fifth of the line count.

### scripts/openapi.py

Runs `tools/<Prefix>.<Name>.OpenApiGen`, writes `docs/openapi/<name>.json`, and
supports `--check`, which regenerates into a temporary directory and **compares
bytes**, exiting non-zero on a difference. That comparison is why
`LineEndingDocumentFilter` exists.

**Pass the output path absolute.** `dotnet run --project` runs with the project's
own directory as the working directory, not the repository root, so a relative
path silently writes `tools/<Prefix>.<Name>.OpenApiGen/docs/openapi/<name>.json`
and `--check` then compares a fresh document against a file nothing updated.

### scripts/vulnerabilities.py

Wraps `dotnet list package --vulnerable --include-transitive`, which exits 0
whether or not it found anything — the script parses what it printed and exits
non-zero on a hit.

The parsing is the check, and it has one trap worth stating: a **top-level** row
carries five columns and a **transitive** row only four, because a package no
project asked for has no "Requested" version. A regex written against the
five-column shape misses every transitive advisory — which are precisely the ones
this exists to catch, since a direct dependency's advisory tends to be noticed
when the version is bumped. Anchor on the right-hand side and make the requested
version optional:

```python
FINDING = re.compile(
    r"^\s*>\s+(?P<package>\S+)"
    r"(?:\s+(?P<requested>\S+))??"
    r"\s+(?P<resolved>\S+)\s+(?P<severity>\S+)\s+(?P<advisory>https?://\S+)\s*$"
)
```

Cover it in `scripts/test_vulnerabilities.py`, with a fixture containing one row
of each shape.

## tools/<Prefix>.<Name>.OpenApiGen

A console app that builds its own minimal host — `AddControllers` with
`ModelBindingConfiguration.Configure`, `AddEndpointsApiExplorer`,
`AddSwaggerGen(SwaggerConfiguration.Configure)` — resolves `ISwaggerProvider`,
serializes the `v1` document as OpenAPI 3.0 JSON, and writes it to the path given
on the command line.

It builds its own host rather than running `Startup` deliberately: `Startup`
requires a database and a signing secret, and generating a document must not. The
cost is that any MVC configuration must be applied in both places — which is
exactly why `ModelBindingConfiguration` and `SwaggerConfiguration` are separate
static classes rather than inline lambdas.

Three things it must get right:

- **`Microsoft.NET.Sdk.Web`, not `Microsoft.NET.Sdk`**, with `<OutputType>Exe</OutputType>`.
  `WebApplication.CreateBuilder` and `ISwaggerProvider` need the ASP.NET Core
  shared framework; a plain console SDK does not reference it.
- **Dispose the writer before the process exits.** `OpenApiJsonWriter` wraps a
  buffering `StreamWriter`; without disposing it the document is silently
  truncated at 4096 bytes, which looks like a valid file until something parses
  it:

  ```csharp
  await using (var stream = File.Create(outputPath))
  {
      await using var text = new StreamWriter(stream);

      document.SerializeAsV3(new OpenApiJsonWriter(text));
  }
  ```

- **Resolve the argument with `Path.GetFullPath`** and refuse to run without one,
  for the working-directory reason above.

Outside the solution, so a solution-wide `dotnet test` never builds it.

## .github/workflows/

### tests.yml

On `push` to `develop` and `main`, and on `pull_request` into `develop` and
`main`. **No path filters** — a test suite is the one workflow that should run for
every change; a filter lets a change to an unlisted path merge without evidence
that anything still passes.

One job, `test`, in this order, so the cheapest signal arrives first:

1. `python -m unittest discover -s scripts -p "test_*.py"` — milliseconds, no build.
2. `dotnet restore src/<Prefix>.<Name>.sln`
3. `python scripts/vulnerabilities.py` — needs the resolved graph and nothing else.
4. `dotnet build --configuration Release --no-restore` — once, so both test steps use `--no-build`.
5. `dotnet test --filter "Category=Unit" --collect:"XPlat Code Coverage"`
6. `dotnet test --filter "Category=Functional" --collect:"XPlat Code Coverage"` —
   these start a real PostgreSQL container through Testcontainers, which is why
   the job must stay on `ubuntu-latest`.
7. Install `dotnet-reportgenerator-globaltool` and add `$HOME/.dotnet/tools` to
   `$GITHUB_PATH` — `setup-dotnet` does not.
8. `python scripts/coverage.py --report-only`
9. Upload `docs/coverage-report` as `coverage-report`, and `**/TestResults/*.trx`,
   both with `if: always()` — a coverage failure is exactly the run whose report
   somebody needs to open.

A second job, `docker`, builds the container image (`push: false`). Nothing else in CI does,
and the Dockerfile restores from a hand-listed set of project files rather than
the whole tree — so a new file restore depends on is missing from the build
context and fails there while every other job stays green.

Set `concurrency: { group: tests-${{ github.ref }}, cancel-in-progress: true }`.

Leave both jobs without a `name:`. Their ids, `test` and `docker`, are then the
check names the rulesets require (see `overview.md` step 10) — renaming a job silently
un-requires it.

### check-openapi.yml

Runs `python scripts/openapi.py --check` and fails when the committed document
is stale. Without it a controller change keeps being published with the old
document, because the docs site only rebuilds on changes under `docs/`.

On `push` to `develop` and `main` and on `pull_request`, both filtered to the
paths that can change the document: `src/**`, the generator under `tools/`,
`scripts/openapi.py`, `docs/openapi/**` and the workflow itself. Because of the
path filter it is not a required check — a required check that does not run
blocks the merge forever.

### branch-policy.yml

Copied verbatim from the skill's `templates/branch-policy-app.yml`. On every pull
request into `develop` or `main` it enforces the branching model the generated
`CONTRIBUTING.md` describes: into `develop` only from `feature/<name>`,
`fix/<name>` or `dependabot/…`, and only from a branch cut from `develop`; into
`main` only from `release/<major>.<minor>.<patch>`, which must be a snapshot of
`develop` and whose `v` tag must not exist yet. Its job is named
`branch-policy`, which is the check name the rulesets require. Change nothing in
it — it has no project-specific values.

### build-docs.yml

On pushes to `main` that touch `docs/**`, `CHANGELOG.md`, `CONTRIBUTING.md` or
the workflow itself — the site renders the two root files, so a change to either
must rebuild it — plus `workflow_run` on **Tests** completing on `main`, because a
change under `src/` moves the coverage numbers without touching `docs/`. Only a
successful Tests run triggered by a `push` continues; check
`github.event.workflow_run.event == 'push'` too, or a pull request opened from a
branch named `main` could deploy the site.

The `build` job checks out with `submodules: recursive` (the Docsy theme) and
`fetch-depth: 0` (`enableGitInfo`), runs `npm run install:theme-deps` in
`docs/themes/docsy` (Docsy 0.17 and later have no `postinstall`, so a plain
`npm install` leaves the theme's own dependencies — Bootstrap, Font Awesome —
missing and the build fails on the SCSS imports),
sets up Hugo (the extended edition, which Docsy required through 0.18 and no
longer does), runs `actions/configure-pages` for the base URL, downloads
the `coverage-report` artifact from the latest successful `tests.yml` run pushed
to `main` into `docs/coverage-report` (failing rather than publishing without
it), builds with Hugo and uploads `docs/public` with
`actions/upload-pages-artifact`. A separate `deploy` job publishes it with
`actions/deploy-pages` — Pages source "GitHub Actions", no `gh-pages` branch.
Permissions: `contents: read`, `pages: write`, `id-token: write`, `actions: read`.
**Renaming the artifact breaks this job** — say so in a comment in both files.

## docs/ — the Hugo site

Docsy as a git submodule at `docs/themes/docsy`, pinned to its latest release
tag — a submodule on Docsy's default branch moves under the site with every
`git submodule update --remote`. Find the tag (the highest `vX.Y.Z`, skipping
anything with a pre-release suffix), then add and pin:

```bash
git ls-remote --tags https://github.com/docsy/docsy.git
git submodule add https://github.com/docsy/docsy.git docs/themes/docsy
git -C docs/themes/docsy checkout v<latest>
git add docs/themes/docsy
```

The repository is `docsy/docsy` (it moved from `google/docsy`, which only
redirects). Check that the tag's `package.json` has an `install:theme-deps`
script — every release from v0.17.0 does — since the workflow and
`CONTRIBUTING.md` run it. Docsy ships the theme in a `theme/` subdirectory of its
repository (v0.16.0+), so `hugo.toml` sets `theme = 'docsy/theme'`, not `'docsy'`.

`docs/hugo.toml` sets `baseURL` to `https://<owner>.github.io/<repo>/`,
`contentDir = 'content/en'`, and under `[params]` `github_repo = '<repo-url>'`,
`github_branch = 'main'`, `github_subdir = 'docs'` and `repo_file_base` — the
file-link base for `main` from `SKILL.md` step 3 (`<repo-url>/blob/main` on GitHub,
`<repo-url>/src/branch/main` on Forgejo / Gitea, `<repo-url>/-/blob/main` on GitLab),
which `repo-file.html` points the rendered files' relative links at — and the
`[module]` mounts below. The `baseURL`, `build-docs.yml` and the Pages settings are
GitHub Pages'; on another forge, say in the report that the site needs that host's
own pages setup. **Declaring any mount replaces Hugo's defaults**, so
every directory the site relies on is mounted explicitly — the content, the
project stylesheet under `assets/`, the coverage report and the OpenAPI
document — before the two root files:

```toml
[module]
[[module.mounts]]
source = 'content/en'
target = 'content'
[[module.mounts]]
source = 'coverage-report'
target = 'static/coverage-report'
[[module.mounts]]
source = 'openapi'
target = 'static/openapi'
[[module.mounts]]
source = 'assets'
target = 'assets'
# CHANGELOG.md and CONTRIBUTING.md live at the repository root; the site renders them
# (see layouts/_shortcodes/repo-file.html) instead of keeping copies.
[[module.mounts]]
source = '../CHANGELOG.md'
target = 'assets/repo/CHANGELOG.md'
[[module.mounts]]
source = '../CONTRIBUTING.md'
target = 'assets/repo/CONTRIBUTING.md'
```

Content pages under `docs/content/en/docs/`: `overview`, `getting-started`
(configure and run — operator content, the same ground as the README),
`architecture`, `api-explorer` (Swagger UI over `docs/openapi/<name>.json`) and
`operations`. Each starts as a short page saying what belongs there — a stub with
a heading is honest; a stub that reads as finished documentation is not.

**The site never repeats what `CONTRIBUTING.md` or `CHANGELOG.md` holds** — no
testing page, no branching or release page, no release history. Instead, copying
`files/` to the repository root adds:

- `docs/layouts/_shortcodes/repo-file.html` — renders a mounted root file, drops
  its H1 (the page has a title) and points its relative links at the file in the
  repository, using `repo_file_base` (falling back to GitHub's
  `github_repo` + `/blob/` + `github_branch`);
- `docs/content/en/docs/changelog/_index.md` and `contributing/_index.md` — one
  `{{< repo-file "…" >}}` call each, weighted 900 and 1000 so they sit last in
  the sidebar.

Keep the other pages' weights below 900.

`docs/openapi/` gets a `.gitkeep`; the document appears the first time
`scripts/openapi.py` runs.

## api-client/

Ready-to-send requests for every endpoint, in both formats, covering the two
health endpoints and nothing else.

- `api-client/http/healthcheck.http` and `http-client.env.json` (JetBrains HTTP
  Client). The private overlay `http-client.private.env.json` is gitignored.
- `api-client/bruno/` — `bruno.json`, `collection.bru`, `environments/Local.bru`,
  and a `Health/` folder with one `.bru` per endpoint. Bruno reads real values
  from `bruno/.env`, which is gitignored.
- `api-client/README.md` explaining both and where the credential overlays go.
