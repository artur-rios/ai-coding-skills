# Hugo docs site setup

Creates a Hugo site under `docs/` using the **Docsy** theme (see `references/identity.md`), installed as the
`@docsy/theme` npm package, and deployed to GitHub Pages by a workflow.

Docsy is a technical-documentation theme: the left sidebar is generated automatically from the page
tree under the docs section (ordered by `weight`), so pages are *not* listed one by one in a menu.
`[[menu.main]]` only controls the top navbar.

## What the site holds — and what it never repeats

The site is for **usage and reference**: for a library, overview, installation, usage, per-package pages,
architecture, diagrams; for an application, getting started, configuration, architecture, the API reference and
operations (§Application pages).
Content whose home is the README, `CONTRIBUTING.md` or `CHANGELOG.md` is **not copied** into it:

- No Testing, Build/test/publish, Branching and releases, Versioning or project-info pages — that is `CONTRIBUTING.md`.
- No release history and no migration/upgrade pages — that is `CHANGELOG.md` (upgrade guides live under
  `### Upgrading from <X>.x to <Y>.0` there; link the anchor instead of keeping a page).
- The site gets two pages, **Changelog** and **Contributing**, that render the real root files through the
  `repo-file` shortcode (step 5). The files are written once and shown in both places.

## If a site already exists

A Hugo site is there when `docs/` holds a `hugo.{toml,yaml,yml,json}`, a `config.{toml,yaml,yml,json}` or a
`config/_default/` directory. The configuration snippets in this file are TOML; for a site configured in YAML or JSON,
or split across `config/_default/`, translate each into the site's own format and file rather than adding a
`hugo.toml` beside it (Hugo reads only one).

If a site exists, do NOT re-init. Only:

- Add/update content pages under `docs/content/en/docs/` to match the chosen structure (library pages or
  §Application pages), and their `weight` ordering. Keep pages the site already has that hold real content.
- Remove contributor and release material from site pages (list above) — check that it now lives in
  `CONTRIBUTING.md` / `CHANGELOG.md` first, and link the new Changelog/Contributing pages wherever a page linked the
  removed section.
- Add the `repo-file` shortcode, the two mounts and the Changelog/Contributing pages (step 5) if missing.
- Leave the theme installation alone unless broken. A site that still installs Docsy as a git submodule
  (`docs/themes/docsy`) keeps working; mention the npm package in the report rather than migrating unasked. A
  `docs/package.json` on Docsy 0.17 or later with no Dart Sass is broken: add `sass-embedded` as in step 2.
- If the existing site uses a different theme, say so and ask before switching — swapping themes
  moves content directories and rewrites the config.
- Still ensure the GitHub Actions workflow exists (step 7) — a site can exist without CI. Create it if
  missing; fix it if it is stale (e.g. its `paths` miss `CHANGELOG.md` / `CONTRIBUTING.md`). Any workflow that
  already uses `actions/deploy-pages` is the Pages workflow (step 7, *A Pages workflow already exists*).

## Creating from scratch

Run from the repo root. Docsy needs **Hugo** at a version its release supports (the release notes of the
`@docsy/theme` version you install, and `module.hugoVersion.min` in the package's `hugo.yaml`: Docsy 0.19 needs
**v0.173.1 or newer**, and the author's sites build with **v0.173.2**), **Dart Sass** (0.17 and later compile their
SCSS with it) and **Node.js** at the active LTS release. Docsy 0.19 dropped its requirement of Hugo's extended
edition, which 0.18 and earlier had: either edition builds it, and the workflow below installs the extended one, a
superset. Dart Sass comes from npm, the way Docsy's installation guide
does it: `docs/package.json` pins the `sass-embedded` package (step 2), whose `sass` npm puts on the `PATH` of the
package's scripts — so the site is always built through them (`npm run build`, `npm run serve` in `docs/`), never
with a bare `hugo`, and nothing is installed system-wide. Check `hugo version` before building, and list Hugo and
Node.js under the docs site in CONTRIBUTING's Prerequisites (Dart Sass arrives with `npm ci`).

### 1. Init the site

```bash
hugo new site docs --format toml
```

When `docs/` holds only a `.gitkeep` (a repository from **scaffold-project**), delete the `.gitkeep` first — or run
with `--force` — since `hugo new site` refuses a non-empty directory. Anything else already in `docs/` is handled by
`SKILL.md` step 6.

### 2. Install Docsy and its build dependencies with npm

Write `docs/package.json` (fill `<repo>`, `<Project Title>`, and the license — `SEE LICENSE IN ../LICENSE` for the
Artur Rios Attribution License, the SPDX id such as `MIT` for a standard one):

```json
{
  "name": "<repo>-docs",
  "version": "1.0.0",
  "description": "Documentation site for <Project Title>",
  "private": true,
  "license": "SEE LICENSE IN ../LICENSE",
  "scripts": {
    "build": "hugo --minify --cleanDestinationDir --gc",
    "serve": "hugo server"
  },
  "devDependencies": {
    "@docsy/theme": "^0.19.0",
    "sass-embedded": "1.109.0"
  }
}
```

Use the current release: check `npm view @docsy/theme version` and write that range, and pin `sass-embedded`
**exactly** (no `^`) at the Dart Sass version that release's notes name (Docsy's guide:
`npm install --save-exact --save-dev sass-embedded@<version>`) — 1.109.0 is the one the author's sites build Docsy
0.19 with. Docsy 0.17 and later run PostCSS only when the site has a `postcss.config.*`, so `autoprefixer`,
`postcss` and `postcss-cli` are added only together with one — an older Docsy (0.16 and earlier, which an existing
site may pin) still needs all three. Then install, which writes `docs/package-lock.json`:

```bash
(cd docs && npm install)
```

```powershell
Push-Location docs; npm install; Pop-Location
```

(`npm install --prefix docs` fails on Windows with npm 10 — ENOENT on the root `package.json`; `npm ci --prefix docs`
works everywhere.)

**Commit `docs/package-lock.json`** — CI installs with `npm ci`, which refuses to run without it. Ignore the rest of
what the build produces; add to the root `.gitignore` the lines it doesn't already cover:

```text
node_modules/
# Hugo build output
/docs/public/
/docs/resources/_gen/
/docs/.hugo_build.lock
# Coverage results and report (generated by the docs pipeline)
/coverage/
/docs/coverage-report/
```

(The coverage lines only when a coverage report is published. `/coverage/` stands for what the stack's coverage command
(`references/stacks.md`) leaves outside `docs/coverage-report/`: `/coverage/` for .NET, Rust and Dart / Flutter
(`coverage/lcov.info`), `/coverage.out` for Go in its place, `.coverage` for Python's pytest-cov when the project's
`.gitignore` doesn't already have it; Gradle and Maven already ignore `build/` / `target/`, and Node.js writes straight
into the report folder.)

**Tools that scan the whole repository** pick up `docs/` once it holds a site: Tailwind CSS v4's automatic source
detection adds Docsy's class names to the app's CSS, and a linter or type checker with no `include` may read
`docs/node_modules`. For each such tool at the repository root, exclude `docs/` — for Tailwind v4, add
`@source not "../docs";` (the path relative to the CSS file) next to its `@import "tailwindcss";` — and rebuild the
app to confirm its output did not change.

### 3. Write `docs/hugo.toml`

Fill `<owner>`, `<repo>`, `<default-branch>` (`SKILL.md` step 1), `<Project Title>`, `<one-line project description>`,
`<author-name>`, `<author-site-url>` and `<license-name>` — the title of the repository's license, e.g. `Artur Rios
Attribution License` or `MIT License`. `baseURL` is the GitHub Pages base URL (`references/identity.md`) and only
serves local builds: the workflow (step 7) passes the URL Pages reports. The `coverage-report` mount and the Test
Coverage navbar item apply only when the site publishes a coverage report into `docs/coverage-report` — omit both
otherwise.

```toml
baseURL = 'https://<owner>.github.io/<repo>/'
title = '<Project Title>'

# Docsy is installed as the @docsy/theme NPM package (see package.json)
theme = '@docsy/theme'
themesDir = 'node_modules'

enableRobotsTXT = true
enableGitInfo = false

defaultContentLanguage = 'en'
defaultContentLanguageInSubdir = false
locale = 'en-us'

# Highlighting and Markdown
[markup]
  [markup.goldmark.renderer]
    unsafe = true
  [markup.highlight]
    style = 'tango'
    guessSyntax = true
    lineNos = false
    noClasses = false

[taxonomies]
  tag = 'tags'
  category = 'categories'

# Declaring [module] replaces Hugo's default mounts, so content and static are mounted explicitly.
[module]
  [[module.mounts]]
    source = 'content/en'
    target = 'content'
  # Only if a coverage report is published:
  [[module.mounts]]
    source = 'coverage-report'
    target = 'static/coverage-report'
  [[module.mounts]]
    source = 'static'
    target = 'static'
  # Mounting into assets/ (below) replaces Hugo's default assets mount; keep the project's own.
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

[languages]
  [languages.en]
    label = 'English'
    weight = 1
    title = '<Project Title>'
    [languages.en.params]
      description = "<one-line project description>"

[params]
  copyright.authors = '<author-name> | [<license-name>](https://github.com/<owner>/<repo>/blob/<default-branch>/LICENSE)'
  privacy_policy = ''
  # github_repo and github_branch also tell the repo-file shortcode where to point relative links
  github_repo = 'https://github.com/<owner>/<repo>'
  github_branch = '<default-branch>'
  # points "Edit this page" at the right folder, since the site lives in docs/
  github_subdir = 'docs'
  offlineSearch = true
  prism_syntax_highlighting = false

  [params.ui]
    breadcrumb_disable = false
    navbar_logo = false
    navbar_translucent_over_cover_disable = false
    sidebar_menu_compact = false
    sidebar_menu_foldable = true
    sidebar_search_disable = false
    showLightDarkModeMenu = true

    [params.ui.feedback]
      enable = false

    [params.ui.readingtime]
      enable = false

  [params.links]
    # omit this [[params.links.user]] entry if the user has no site; keep the developer link
    [[params.links.user]]
      name = 'Author'
      url = '<author-site-url>'
      icon = 'fa fa-user'
      desc = "The author's website"
    [[params.links.developer]]
      name = 'GitHub'
      url = 'https://github.com/<owner>/<repo>'
      icon = 'fab fa-github'
      desc = 'Source code, issues and releases'

# Top navbar. Docsy builds the sidebar from the page tree — do NOT list docs pages here.
[[menu.main]]
  name = 'Documentation'
  weight = 10
  url = '/docs/'

# only if a coverage report is published:
[[menu.main]]
  name = 'Test Coverage'
  weight = 20
  url = '/coverage-report/'

[[menu.main]]
  name = 'GitHub'
  weight = 30
  url = 'https://github.com/<owner>/<repo>'
  pre = '<i class="fab fa-github"></i>'
```

Without a license, drop the ` | [<license-name>](…)` part of `copyright.authors`. Hugo skips a mount whose source
does not exist, so a missing `docs/static/`, `docs/assets/` or `docs/coverage-report/` does not fail the build — but git
does not keep empty directories, so put a `.gitkeep` in `docs/static/` and `docs/assets/` if the project's own files are
meant to go there.

### 4. Archetype (`docs/archetypes/default.md`)

```text
+++
date = '{{ .Date }}'
draft = true
title = '{{ replace .File.ContentBaseName "-" " " | title }}'
+++
```

### 5. Content pages (`docs/content/en/`) and the repo-file shortcode

Docsy expects a landing page plus a docs section:

- `content/en/_index.md` — the site landing page (project pitch, links to the docs and GitHub):

```text
---
title: <Project Title>
linkTitle: Home
---

{{< blocks/cover title="<Project Title>" height="auto" color="primary" >}}
<p class="lead mt-4">
<one-line project description>
</p>
<a class="btn btn-lg btn-secondary me-3 mb-4" href="docs/">
  Documentation <i class="fas fa-arrow-alt-circle-right ms-2"></i>
</a>
<a class="btn btn-lg btn-secondary me-3 mb-4" href="https://github.com/<owner>/<repo>">
  GitHub <i class="fab fa-github ms-2"></i>
</a>
{{< /blocks/cover >}}

{{% blocks/lead color="light" %}}
<one-line project description>
{{% /blocks/lead %}}
```

- `content/en/docs/_index.md` — the docs section root. For a library: overview, installation, usage, "where to
  next". For an application, whose overview has its own page: one paragraph and a "where to next" list linking the
  pages below — no second overview.

```text
---
title: Documentation
linkTitle: Documentation
weight: 20
description: >-
  <one-line project description>
---
```

- One page per package/major component (library) or per topic (application, §Application pages) under
  `content/en/docs/` (e.g. `content/en/docs/architecture.md`), each:

```text
---
title: <Page Name>
weight: 20
description: >-
  <one line — shown in section listings>
---
```

Sidebar order comes from `weight` (ascending, in steps of 10). The filename (minus `.md`) is the slug,
so the page URL is `/docs/<slug>/`. Reuse and expand the README's usage content here — the docs can go deeper
than the README.

#### Application pages

For an application, the docs section holds these pages — each only when the analysis has something true to put on
it (`references/stacks.md`, *Application facts to read*):

| Page (slug) | Weight | Holds |
|---|---|---|
| `overview` | 10 | What it does, for whom, the main capabilities, what it is built with. |
| `getting-started` | 20 | From a clone to a running instance: prerequisites to *run* it (not to develop it), configuration to copy, the run command, the URL, a first request or screen. |
| `configuration` | 30 | Every setting, from the real config: name, required or not, default, what it does; where each is read from (file, environment). Secrets are named, never valued. |
| `architecture` | 40 | Components and layers, data store, integrations, the path of a request; the diagrams the user picked. |
| `api` | 50 | A service's HTTP API — see below. |
| `operations` | 60 | Deploying (images, compose, env files), migrations, health checks, logs, backups — whatever the repository supports. |

**The API page.** When the repository commits an OpenAPI document, render it with Docsy's Swagger UI shortcode
instead of describing endpoints by hand — mount the document into the site, like the root files:

```toml
  [[module.mounts]]
    source = '../<path/to/openapi.json>'
    target = 'static/openapi/<name>.json'
```

`content/en/docs/api.md`:

```text
---
title: API reference
weight: 50
type: swagger
description: Every endpoint, generated from the OpenAPI document.
---

{{< swaggerui src="openapi/<name>.json" >}}
```

`type: swagger` selects the Docsy layout the shortcode needs. The shortcode passes `src` through Hugo's `relURL`, which
puts the site's base path in front of a path with **no leading slash** — `/<repo>/openapi/<name>.json` on
`<owner>.github.io/<repo>/`, `/openapi/<name>.json` for an `<owner>.github.io` repository or a custom domain — and
leaves a path that starts with `/` as it is, so never write the leading slash or the repository name. The build check
in step 8 opens `docs/public/docs/api/index.html` to confirm the URL. Swagger UI loads from unpkg, so the page needs
network access in the browser. Add the document's path to the workflow's `paths` so the page rebuilds when it
changes. Without a committed document, the page lists the endpoints from the controllers / routes — method, path,
what it does, the role it needs — and says where the running service serves its interactive docs (`/swagger`,
`/docs`, springdoc's `/swagger-ui.html`); a spec the service only generates at run time is not a committed document.
A service with no endpoints of its own — only framework ones such as Actuator's — gets no API page: its health and
management endpoints go on the operations page.

- **The Changelog and Contributing pages**, which render the root files. Give them weights above every other page so
  they sit last in the sidebar.

`content/en/docs/changelog/_index.md`:

```text
---
title: Changelog
weight: 900
description: Notable changes in each release.
---

{{< repo-file "CHANGELOG.md" >}}
```

`content/en/docs/contributing/_index.md`:

```text
---
title: Contributing
weight: 1000
description: Building from source, running the tests, branching and releasing.
---

{{< repo-file "CONTRIBUTING.md" >}}
```

`docs/layouts/_shortcodes/repo-file.html` (verbatim):

```go-html-template
{{- /*
  Renders a Markdown file from the repository root (CHANGELOG.md, CONTRIBUTING.md)
  so the site shows it without keeping a copy. hugo.toml mounts each file under
  assets/repo/. The file's own H1 is dropped (the page has a title) and relative
  links are pointed at the file on GitHub.
*/ -}}
{{- $name := .Get 0 -}}
{{- with resources.Get (path.Join "repo" $name) -}}
  {{- $text := replaceRE `^\x{FEFF}?# [^\n]*\n+` "" .Content -}}
  {{- $base := printf "%s/blob/%s/" site.Params.github_repo site.Params.github_branch -}}
  {{- $text = replaceRE `\]\((?:\./)?([^)/#:][^):]*)\)` (printf "](%s$1)" $base) $text -}}
  {{- $.Page.RenderString (dict "display" "block") $text -}}
{{- else -}}
  {{- errorf "repo-file: %q is not mounted under assets/repo (see hugo.toml)" $name -}}
{{- end -}}
```

The shortcode depends on the two `[[module.mounts]]` in step 3 and on `github_repo` / `github_branch` in `[params]`:
without the mounts the build fails with the `errorf` message, and without the params relative links (`./LICENSE`)
point nowhere.

### 6. Commit the lockfile, ignore the rest

`docs/package.json` and `docs/package-lock.json` are committed; `docs/node_modules/`, `docs/public/` and
`docs/resources/_gen/` are ignored (step 2). No submodule and no system-wide Sass, so a clone needs only
`npm ci --prefix docs`.

### 7. GitHub Pages workflow

File name: `.github/workflows/build-docs-and-coverage-report.yml` when a coverage report is published
into the site, `.github/workflows/build-docs.yml` when it is not. Keep it in step with the `name:` below
("Build Docs & Coverage Report" / "Build Docs").

It deploys through the GitHub Pages deployment API (`upload-pages-artifact` / `deploy-pages`), so the Pages source
setting is **GitHub Actions** — no `gh-pages` branch. It runs on pushes to the default branch (`SKILL.md` step 1),
the only branch the `github-pages` environment lets deploy by default. `paths` lists `CHANGELOG.md` and `CONTRIBUTING.md` because the
site renders them. `actions/configure-pages` reports the site's real base URL — `https://<owner>.github.io/<repo>`,
the bare `https://<owner>.github.io` for an `<owner>.github.io` repository, or a custom domain — and the build passes
it to Hugo. The build runs through `docs/package.json`'s `build` script, so the pinned Dart Sass is on the `PATH`.
Use the `actions/*` major versions the repository's other workflows already use.

**A Pages workflow already exists** when any file in `.github/workflows/` uses `actions/deploy-pages`, whatever its
name. Then it is the Pages workflow: check that its `paths` cover what the site renders (`docs/**`, `CHANGELOG.md`,
`CONTRIBUTING.md`, the OpenAPI document) and fix what is missing, but keep its name, triggers and structure — do not
write a second one beside it. **scaffold-project**'s `build-docs.yml`, which takes the coverage report from the Tests
run through `workflow_run`, is correct as it is: never rename it to `build-docs-and-coverage-report.yml` or duplicate
it.

```yaml
name: Build Docs & Coverage Report

on:
  push:
    branches:
      - <default-branch>
    paths:
      - 'docs/**'
      - 'CHANGELOG.md'
      - 'CONTRIBUTING.md'
      - 'src/**'
      - 'tests/**'
      - '.github/workflows/build-docs-and-coverage-report.yml'
  workflow_dispatch:
    inputs:
      reason:
        description: 'Reason for manual run'
        required: false
        default: 'Test run from GitHub UI'

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: "pages"
  cancel-in-progress: false

jobs:
  build:
    name: Build site
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v7
        with:
          fetch-depth: 0

      # --- coverage report: only when one is published; drop this block otherwise ---
      # The stack's setup step(s) and coverage command, from references/stacks.md. For .NET:
      - name: Setup .NET SDK
        uses: actions/setup-dotnet@v6
        with:
          dotnet-version: '<sdk>.x'

      - name: Run tests with coverage
        run: |
          dotnet test src/<Solution>.sln \
            --configuration Release \
            --collect:"XPlat Code Coverage" \
            --results-directory coverage

      - name: Install ReportGenerator
        run: |
          dotnet tool install --global dotnet-reportgenerator-globaltool
          echo "$HOME/.dotnet/tools" >> "$GITHUB_PATH"

      - name: Generate coverage report
        run: |
          reportgenerator \
            "-reports:coverage/**/coverage.cobertura.xml" \
            "-targetdir:docs/coverage-report" \
            "-reporttypes:Html"
      # For another stack, e.g. Python:
      #   - uses: astral-sh/setup-uv@v10
      #   - run: uv run pytest --cov=<package> --cov-report=html:docs/coverage-report
      # Whatever the stack, the report's index.html must end up in docs/coverage-report/.
      # --- end of coverage report ---

      # The newest Hugo the installed Docsy release is tested with (its release notes). Docsy 0.19 needs 0.173.1 or
      # newer; 0.173.2 is what the author's sites build with. Docsy 0.19 no longer requires the extended edition;
      # it is installed because it is a superset of the standard one.
      - name: Setup Hugo
        uses: peaceiris/actions-hugo@v3
        with:
          hugo-version: '0.173.2'
          extended: true

      - name: Setup Node
        uses: actions/setup-node@v7
        with:
          node-version: 'lts/*'
          cache: 'npm'
          cache-dependency-path: docs/package-lock.json

      # Installs the Docsy theme and the pinned Dart Sass (sass-embedded).
      - name: Install docs dependencies
        run: npm ci
        working-directory: docs

      - name: Setup Pages
        id: pages
        uses: actions/configure-pages@v6

      # Through the npm script, so the sass from sass-embedded is on the PATH.
      - name: Build Hugo site
        run: npm run build -- --environment production --baseURL "${{ steps.pages.outputs.base_url }}/"
        working-directory: docs

      - name: Upload Pages artifact
        uses: actions/upload-pages-artifact@v5
        with:
          path: docs/public

  deploy:
    name: Deploy to GitHub Pages
    needs: build
    runs-on: ubuntu-latest
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v5
```

With a coverage report, `paths` lists what the tests read — `src/**` and `tests/**` in the shared layout (the component
folders otherwise), plus the build manifests (`*.sln`/`*.csproj`, `package.json`, `pyproject.toml`, `Cargo.toml` and
`Cargo.lock`, …) when they sit outside those folders. Without one: name it "Build Docs", drop the marked block, drop those folders from
`paths`, and change the workflow's own entry in `paths` to `.github/workflows/build-docs.yml` — the file's new name.

(.NET only) If the user holds a ReportGenerator PRO license, the author's libraries pin the tool
(`--version "$REPORTGENERATOR_VERSION"`, set under `env:`) and pass `"-license:$REPORTGENERATOR_LICENSE"` from a
`REPORTGENERATOR_LICENSE` secret; add both only when the user says they have one.

### 8. Verify locally

Build once through the npm script (so the pinned Dart Sass is on the `PATH`):

```bash
(cd docs && npm ci && npm run build)
```

```powershell
Push-Location docs; npm ci; npm run build; Pop-Location
```

Check the output has zero `ERROR` lines and that the Changelog and Contributing pages contain the root files' text.
With an API page, open `docs/public/docs/api/index.html` and confirm the `url:` given to Swagger UI resolves under the
site's base path — the `baseURL`'s path followed by `openapi/<name>.json` (`/<repo>/openapi/<name>.json` for a
project site) — and not at the host root. `npm run serve` in
`docs/` previews the site. Then remind the user: set GitHub Pages to deploy from **GitHub Actions**
(Settings → Pages → Source) if this is the repo's first docs deploy.
