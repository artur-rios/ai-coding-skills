# ai-coding-skills

[![License: Attribution](https://img.shields.io/badge/License-Attribution-blue.svg)](./LICENSE)

A collection of reusable **agent skills** for AI coding assistants such as
[Claude Code](https://docs.claude.com/en/docs/claude-code),
[Codex](https://developers.openai.com/codex), [Gemini CLI](https://geminicli.com) and [opencode](https://opencode.ai),
on Linux, macOS and Windows. Each skill packages a focused, repeatable
workflow — instructions, templates, and reference material — that the agent loads
on demand when your request matches the skill's purpose.

## What's a skill?

A skill is a directory containing a `SKILL.md` file with YAML frontmatter
(`name` + `description`) and a set of instructions, optionally alongside
templates and reference files. The agent reads the descriptions of the skills
available to it and invokes the matching one automatically — you don't call it by
hand, you just describe what you want.

## Skills in this repository

| Skill | What it does | Docs |
|---|---|---|
| **create-unit-tests** | Generates a thorough unit-test suite for a target project in any stack (.NET, JS / TS, Python, JVM, Rust, Go, Dart / Flutter) and any kind of project (library, API, front end, CLI, mobile), using Given-When-Then test names spelled the language's way, the project's own framework, test location and unit marker, and covering happy paths plus edge cases. | [docs/create-unit-tests.md](docs/create-unit-tests.md) |
| **create-nuget-publish-workflow** | Generates a tag-triggered GitHub Actions workflow that publishes a .NET library's NuGet package(s) to nuget.org (through Trusted Publishing, no stored API key) and GitHub Packages, only from tags on `main` that match the project's version. Requires a repo that actually ships a package. | [docs/create-nuget-publish-workflow.md](docs/create-nuget-publish-workflow.md) |
| **generate-project-docs** | Documents an existing project in any stack — a library published as packages (NuGet, npm, PyPI, crates.io, Maven Central, pub.dev, Go) or an application (API, web app, CLI) — with a README for its users, a CHANGELOG.md and a CONTRIBUTING.md, plus a Hugo docs site (Docsy theme) that renders those two files, with an optional test coverage report, deployed to GitHub Pages via CI. | [docs/generate-project-docs.md](docs/generate-project-docs.md) |
| **scaffold-project** | Bootstraps a new repository in any stack — .NET (layered DDD + CQRS web API, minimal web API, NuGet library with its package metadata, any `dotnet new` template), Spring Boot, Python, Node.js / TypeScript, React with shadcn/ui, Angular with spartan/ui, Rust, Flutter — all on one shape: `src/`, `tests/`, `docs/`, README, CHANGELOG, CONTRIBUTING, LICENSE, `.wakatime-project` and the develop / release branch policy, verified with a build and the tests. | [docs/scaffold-project.md](docs/scaffold-project.md) |
| **commit-staged-changes** | Commits the already-staged files with a lowercase Conventional Commits message that follows the 50/72 rule. | [docs/commit-staged-changes.md](docs/commit-staged-changes.md) |
| **generate-specs-from-brainstorm** | Expands a `Brainstorm.md` into fourteen project documents — an informal `initial/` set, a formal `requirements/` set, and a README, CHANGELOG and CONTRIBUTING — then derives GitHub milestones and issues from the use cases, pausing for review at each hand-off. The foundation issue it plans is `scaffold-project`'s. | [docs/generate-specs-from-brainstorm.md](docs/generate-specs-from-brainstorm.md) |
| **implement-use-case** | Drives one use case from backlog to a review-ready pull request into the integration branch (`develop` where the repository enforces that model), following the project's own workflow documents, marking it done in the README backlog, adding its Unreleased CHANGELOG entry, and pausing for approval at every stage boundary. | [docs/implement-use-case.md](docs/implement-use-case.md) |
| **implement-use-cases-batch** | Runs that same workflow across a range of use cases unattended — the four approval gates become automated verifications, and it merges its own pull requests into the integration branch (never a release-only `main`) once every check is green, on GitHub repositories. Authorized once up front; stops the batch on any failed check. | [docs/implement-use-cases-batch.md](docs/implement-use-cases-batch.md) |
| **guide-step-by-step** | Walks you through a task you carry out yourself — typically commands on your own servers — one step per message: it gathers what the task needs, plans the steps, gives the exact command with where to run it and what to expect, and waits for your output before the next step, checking it first. | [docs/guide-step-by-step.md](docs/guide-step-by-step.md) |

Each linked page explains what the skill does, when it triggers, how it works,
and what files it contains.

## Repository layout

```text
.
├── README.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── yggdrasil.yml                      # The release version gate Jenkins runs after the branch policy
├── ci/branch-policy.sh
├── sync-skills.sh                     # Installs and updates the skills on Linux and macOS
├── sync-skills.ps1                    # The same, on Windows
├── .env.example                       # Optional: other skill folders to install into
├── docs/                              # Per-skill documentation (linked above)
│   ├── create-unit-tests.md
│   ├── create-nuget-publish-workflow.md
│   ├── generate-project-docs.md
│   ├── generate-specs-from-brainstorm.md
│   ├── guide-step-by-step.md
│   ├── implement-use-case.md
│   ├── implement-use-cases-batch.md
│   ├── scaffold-project.md
│   └── commit-staged-changes.md
├── create-unit-tests/
│   ├── SKILL.md
│   └── references/
├── create-nuget-publish-workflow/
│   ├── SKILL.md
│   └── templates/
├── generate-project-docs/
│   ├── SKILL.md
│   └── references/
├── generate-specs-from-brainstorm/
│   ├── SKILL.md
│   ├── references/
│   └── templates/
├── guide-step-by-step/
│   ├── SKILL.md
│   └── references/
├── implement-use-case/
│   ├── SKILL.md
│   └── references/
├── implement-use-cases-batch/
│   ├── SKILL.md
│   └── references/
├── scaffold-project/
│   ├── SKILL.md
│   ├── references/
│   └── templates/
└── commit-staged-changes/
    └── SKILL.md
```

## Using these skills

Every skill follows the open [Agent Skills](https://agentskills.io) format, so the same folder works in any agent that
supports it, on Linux, macOS and Windows. An agent discovers skills by scanning its **skill folders**; each skill is its
whole folder — the directory containing `SKILL.md` — because the templates and reference files are loaded relative to
it. Once a skill is in place, start a session and describe your task: the agent picks the matching skill from its
`description`.

| Agent | Personal folder (all your projects) | Project folder (shared via a repo) |
|---|---|---|
| [Claude Code](https://docs.claude.com/en/docs/claude-code) | `~/.claude/skills/` | `.claude/skills/` |
| [Codex](https://developers.openai.com/codex) | `~/.agents/skills/` (older releases: `~/.codex/skills/`) | `.agents/skills/` |
| [Gemini CLI](https://geminicli.com) | `~/.agents/skills/` or `~/.gemini/skills/` | `.agents/skills/` or `.gemini/skills/` |
| [opencode](https://opencode.ai) | `~/.config/opencode/skills/`, and it reads `~/.claude/skills/` and `~/.agents/skills/` too | `.opencode/skills/` |

On Windows, `~` is `%USERPROFILE%`. Two folders cover all four agents: `~/.claude/skills` for Claude Code and the
shared `~/.agents/skills` for the others — which is what the sync scripts install into by default.

### Install every skill

Clone the repository somewhere it can stay — it is the source the skills are copied from — and run the sync script for
your system. No configuration is needed.

Linux and macOS:

```bash
git clone --branch main https://git.techcraftsmen.net/artur-rios/ai-coding-skills.git ~/.local/share/ai-coding-skills
~/.local/share/ai-coding-skills/sync-skills.sh
```

Windows (PowerShell):

```powershell
git clone --branch main https://git.techcraftsmen.net/artur-rios/ai-coding-skills.git "$env:LOCALAPPDATA\ai-coding-skills"
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\ai-coding-skills\sync-skills.ps1"
```

`sync-skills.sh` needs only `sh` and `git`, and `sync-skills.ps1` runs in the Windows PowerShell built into Windows or
in PowerShell 7; the two behave the same. Each run copies every skill, leaves alone the copies that are already
identical, and **removes the skills this repository no longer ships** — renamed or merged ones — so they stop competing
for the same requests. It only ever removes skills this repository installed; anything else in those folders is left
alone. `--dry-run` (`-WhatIf`) shows what would change, and `--target CLAUDE_SKILLS` (`-Target CLAUDE_SKILLS`) limits
the run to one folder. To install into other folders, copy `.env.example` to `.env` and list them there.

The GitHub mirror, `https://github.com/artur-rios/ai-coding-skills.git`, works as the clone's URL too.

### Keep them up to date

`--update` (`-Update` on Windows) first pulls the latest commits into the clone (`git pull --ff-only`) and then syncs, so
a scheduled run keeps every agent on the current skills. It refuses a clone with uncommitted changes, so keep this
clone for installing only and do your editing elsewhere. The clone follows the branch it was cloned with: `main` holds
the released skills.

Each recipe below runs hourly. The skills change only with a release, so once a day is enough for most machines: the
lines to change for a daily run follow each recipe.

Linux (a systemd user timer):

```bash
mkdir -p ~/.config/systemd/user
cat > ~/.config/systemd/user/ai-coding-skills.service <<'UNIT'
[Unit]
Description=Update the ai-coding-skills clone and sync its skills to the agents

[Service]
Type=oneshot
ExecStart=%h/.local/share/ai-coding-skills/sync-skills.sh --update
UNIT
cat > ~/.config/systemd/user/ai-coding-skills.timer <<'UNIT'
[Unit]
Description=Update the agent skills every hour

[Timer]
OnCalendar=hourly
RandomizedDelaySec=10min
Persistent=true

[Install]
WantedBy=timers.target
UNIT
systemctl --user daemon-reload
systemctl --user enable --now ai-coding-skills.timer
```

Daily: in the `[Timer]` section, use `OnCalendar=daily` and `RandomizedDelaySec=1h`. To switch an installed timer,
edit the file, then run `systemctl --user daemon-reload` and `systemctl --user restart ai-coding-skills.timer`.
`Persistent=true` makes up a run the machine was off for.

On a server, where nobody stays logged in, also run `sudo loginctl enable-linger "$USER"` so the timer runs without a
session. `systemctl --user list-timers ai-coding-skills.timer` shows the next run, and
`journalctl --user -u ai-coding-skills.service` the last ones.

macOS (a launchd agent):

```bash
cat > ~/Library/LaunchAgents/net.techcraftsmen.ai-coding-skills.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>net.techcraftsmen.ai-coding-skills</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/sh</string>
    <string>$HOME/.local/share/ai-coding-skills/sync-skills.sh</string>
    <string>--update</string>
  </array>
  <key>StartInterval</key><integer>3600</integer>
  <key>RunAtLoad</key><true/>
  <key>StandardOutPath</key><string>/tmp/ai-coding-skills.log</string>
  <key>StandardErrorPath</key><string>/tmp/ai-coding-skills.log</string>
</dict>
</plist>
PLIST
launchctl bootstrap "gui/$(id -u)" ~/Library/LaunchAgents/net.techcraftsmen.ai-coding-skills.plist
```

Daily: use `<integer>86400</integer>` for `StartInterval`. To switch an installed agent, run
`launchctl bootout "gui/$(id -u)/net.techcraftsmen.ai-coding-skills"`, edit the file, and bootstrap it again.

Windows (a scheduled task):

```powershell
$script = "$env:LOCALAPPDATA\ai-coding-skills\sync-skills.ps1"
$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`" -Update"
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Hours 1)
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable
Register-ScheduledTask -TaskName 'ai-coding-skills' -Action $action -Trigger $trigger -Settings $settings `
    -Description 'Update the ai-coding-skills clone and sync its skills to the agents'
```

Daily: use `$trigger = New-ScheduledTaskTrigger -Daily -At 9am` instead. `-StartWhenAvailable` makes up a run the
computer was off for. To switch an installed task, run `Set-ScheduledTask -TaskName 'ai-coding-skills' -Trigger
$trigger` with the new trigger.

Agents read their skill folders when a session starts, so a session already running picks up an update when it is
restarted.

### Install one skill by hand

Copy its folder into the agent's skill folder, for example:

```bash
mkdir -p ~/.claude/skills && cp -r generate-project-docs ~/.claude/skills/
mkdir -p ~/.agents/skills && cp -r generate-project-docs ~/.agents/skills/
```

Then ask something like *"generate docs for this project"* from a repository and the skill is invoked
automatically. In Claude Code and Gemini CLI, `/skills` lists the skills the agent loaded. If Gemini CLI lists
none, check that skills are enabled in its settings: early releases shipped them as an experimental feature.

## Changelog

Notable changes are recorded in [CHANGELOG.md](./CHANGELOG.md). Releases follow
[Semantic Versioning](https://semver.org/).

## Contributing

The shape every skill follows, how to add or edit a skill, how to sync the skills to your agents' skill folders, the
branching model and the release process are described in [CONTRIBUTING.md](./CONTRIBUTING.md).

The GitHub repository is a read-only mirror for the real, open-source code of ai-coding-skills. Its home is Forgejo, at
<https://git.techcraftsmen.net/artur-rios/ai-coding-skills>. If you want to contribute, e-mail me at <arturdev@duck.com>.

## Author

Artur Rios · <arturdev@duck.com>

## Legal

This project is licensed under the [Artur Rios Attribution License](./LICENSE). It is free and open source: you may view, use, fork, modify, and extend it, provided you credit the author, Artur Rios, with a link to [artur-rios.tech](https://artur-rios.tech) or [github.com/artur-rios](https://github.com/artur-rios).
