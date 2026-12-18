# guide-step-by-step

Walks you through a task **you** carry out — usually commands on your own servers
to install, configure, update or troubleshoot an app — **one checked step at a
time**: it gathers what the task needs, plans the steps, gives you one step with
the exact command, where to run it and what to expect, and waits for you to paste
the output before giving you the next.

## What it does

- Restates the goal, then asks everything it needs to know — hosts, OS, privileges,
  how the app runs, names, ports, constraints — in **one** message, and turns the
  facts your machine can answer into a read-only discovery step instead of
  questions.
- Writes a numbered plan of step titles, with risky, backup and verification steps
  marked, and asks you to confirm it.
- Gives **one step per message**, in a fixed format: `Step N of M — title`, where to
  run it, why, the command ready to copy and paste with every value you gave filled
  in, what success looks like, and what to send back.
- Reads your reply against the step's expected result. A match moves on; an error
  or a warning gets explained and a fix step (`Step 3a`) before anything that
  depends on it; a surprise updates the plan, which it shows you again.
- Ends with a final end-to-end check and a summary: what was done, what changed on
  the machine (files and their backups, packages, services, ports), how to undo the
  risky parts, and follow-ups. If you pause, it gives the same summary plus the step
  to resume from.

## When to use it

Ask with phrases like "walk me through setting up X on my server", "guide me step
by step", "give me the commands one at a time, I'll paste the output", or "let's
migrate this database one step at a time, I'll paste the output".

It is for tasks **you** execute: on a server, container, router, database or cloud
console the agent cannot reach, or one you want to stay in control of — on Linux,
macOS or Windows. Each command comes in the target's own shell: bash or zsh, or
PowerShell on Windows. If the agent
has access and you want it to do the work, just ask for that instead. If you want
the whole runbook at once, say so: you get it in one message, still with an
expected result per step.

## The rules it follows

**One step, then stop.** Never two steps in a message, and never step N+1 before the
result of step N has been seen.

**Safe commands** (from `references/server-safety.md`):

| Rule | In practice |
|---|---|
| Back up before editing | `cp -pL` into `/var/backups` (never beside the file, where a service could load it), then the edit, then a `diff` |
| No editors, no opaque `sed -i` | Files are written whole with a quoted heredoc and `sudo tee` |
| Validate before applying | `nginx -t`, `sshd -t`, `docker compose config -q`, … then reload |
| Don't lose the server | Keep the current SSH session open, allow SSH before enabling a firewall, test from a new session |
| Bounded output | `--no-pager -n 50`, `tail`, `grep`, so the paste fits in the chat |
| No secrets in the chat | It never asks for passwords, tokens or `.env` contents; it asks you to redact output |

## How it works

1. **Understand the goal** — what will work when it's done, and where.
2. **Gather the facts** — one batch of questions, plus a discovery step for what the
   machine can tell.
3. **Plan** — numbered step titles, risky ones marked, confirmed by you.
4. **Hand over one step** — in the fixed format, then stop.
5. **Judge your reply** — continue, fix, re-plan, answer a question, or pause.
6. **Repeat** until the last step, keeping `Step N of M` accurate.
7. **Summarize** — what was done, what changed, how to undo it, what comes next.

## What it refuses to do

| Temptation | What the skill does instead |
|---|---|
| Send the next three "trivial" steps together | One step per message; a failure in the first would go unnoticed |
| Take "done" as success | Asks for the output when the step has something to check |
| Ignore a warning in the output | Explains it, and makes it the next step if it matters |
| Assume the distro, path or port | Asks, or makes finding out the next step |
| Leave `<your-domain>` for you to fill in | Fills in every value you already gave |
| Restart without validating | Validates the config, then reloads |
| Ask you to paste your `.env` | Checks that names are set, never their values |

## Files in this skill

| Path | Purpose |
|---|---|
| `SKILL.md` | The skill instructions. |
| `references/step-format.md` | The step template, what to ask the user to send back, what counts as one step, the discovery step, and a worked exchange. |
| `references/server-safety.md` | The rules for the commands: writing them, changing files and services, not losing access, their Windows and macOS forms, and secrets. |

## What you get back

A conversation of small steps you run yourself, each checked before the next, and
at the end a record of everything that changed on your machine and how to undo it.
