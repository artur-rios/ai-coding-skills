# Identity & configurable values

This skill does not hardcode any author identity. Resolve each field below from the project's own
git configuration, asking the user only for what git can't provide.

| Field | How to resolve |
|---|---|
| Author name | The project's own authors when it declares them — `<Authors>` in the csproj, `author` in `package.json`, `authors` in `pyproject.toml` / `Cargo.toml` — else `git config user.name`. If neither, ask the user. |
| Author email | `git config user.email`. If unset, ask the user. |
| Author site (menu "Author") | The project's own record of it — `author.url` in `package.json` (or the `(url)` of an `author` string, `Name <email> (url)`), an author entry in `pyproject.toml`'s `[project.urls]` (not `Homepage`, which is the project's) — else the website on the author's GitHub profile when the owner is the author (`gh api users/<owner> --jq .blog`, if `gh` is available). If none is found, ask the user, and only when creating a new site (`SKILL.md` step 2). Optional — omit the "Author" menu item if they don't have one. |
| GitHub owner | Parse from `git remote get-url origin` (the segment before the repo). If `origin` is not on github.com, from the github.com remote `git remote -v` lists; if there is none, or no remote, ask the user. |
| Default branch | `SKILL.md` step 1 (`git symbolic-ref --short refs/remotes/origin/HEAD`, minus `origin/`). It is `<default-branch>` in every GitHub `blob/` link below and in the other references — never assume `main`. |
| GitHub repo URL | `https://github.com/<owner>/<repo>` |
| GitHub Pages base URL | `https://<owner>.github.io/<repo>`; for a repository named `<owner>.github.io`, `https://<owner>.github.io`; with a custom domain, that domain (`gh api repos/<owner>/<repo>/pages --jq .html_url` once Pages is on). Every `https://<owner>.github.io/<repo>` in the templates stands for this URL; the Pages workflow takes it from `actions/configure-pages`. |
| Copyright holder | The holder named in an existing `LICENSE` (its copyright line); otherwise the author name. |

## Docs theme package

The Hugo site uses **Docsy**, the technical-documentation theme (a Linux Foundation project since 0.18.0; it began
at Google), installed from npm as `@docsy/theme`
(declared in `docs/package.json`, loaded with `theme = '@docsy/theme'` and `themesDir = 'node_modules'`).

Docsy is the default for this skill — don't substitute another theme unless the user asks. If they do,
adjust `docs/package.json`, `theme = ` in `hugo.toml`, and the content layout in `references/hugo-setup.md`.

## Helper toolsets (optional, .NET only, referenced in CONTRIBUTING.md)

These are optional public helper repos the author built, linked from the Prerequisites section of a **.NET**
project's `CONTRIBUTING.md` (`references/repo-files.md`) in the author's own repositories only — the author resolved
above is Artur Rios — since the sentence that introduces them says "I built". For anyone else, leave them out; other
stacks don't list them:

- Dotnet Tools — `https://github.com/artur-rios/dotnet-tools`
- Python Dotnet Tools — `https://github.com/artur-rios/python-dotnet-tools`

## Badges (top of README)

Docs and license badges are always applicable when those things exist:

```markdown
[![Docs](https://img.shields.io/badge/docs-website-blue)](https://<owner>.github.io/<repo>)
[![License: Attribution](https://img.shields.io/badge/License-Attribution-blue.svg)](https://github.com/<owner>/<repo>/blob/<default-branch>/LICENSE)
```

The license badge links like the README's other links to root files: absolute for a library (shown above), `./LICENSE`
for an application.

For a library, add one registry version badge per published package — the badge and its link for each stack are
in `references/stacks.md` (*Package id, install command, badge and requirement*), e.g. for NuGet:

```markdown
[![<PkgShortName>](https://img.shields.io/nuget/v/<PackageId>.svg?label=<PkgShortName>)](https://www.nuget.org/packages/<PackageId>)
```

An application gets no version badge.

The badge above is for the Artur Rios Attribution License (the default when the author is Artur Rios; MIT
otherwise). Swap the license badge label/color to match any other license (e.g. `License: MIT` with
`License-MIT-green`, `License-Apache_2.0-blue`).
