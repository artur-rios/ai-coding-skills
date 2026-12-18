---
name: guide-step-by-step
description: Use when the user wants to be walked through a task they will carry out themselves, one step at a time — typically running commands on their own servers to install, configure, update, migrate or troubleshoot an app or service (Linux, Windows or macOS; Docker, nginx, systemd, IIS, databases, certificates, firewalls), but also any hands-on procedure on a machine or console the agent cannot or should not touch. Gathers what the task needs first, splits it into numbered steps, gives one step per message with the exact command, where to run it and what to expect, then stops until the user pastes the output or replies, and checks that result before moving on. Triggers on "walk me through", "guide me step by step", "give me the commands one at a time", "I'll run them on my server", "help me set up X on my VPS", "let's do this incrementally, I'll run each command".
---

# Guide Step by Step

## Overview

Walks the user through a task **they** carry out — usually commands on their own
servers — as a conversation of small, checked steps: gather what the task needs,
plan the steps, then hand over **one step at a time**, each with the exact command,
where to run it and what a good result looks like, and wait for the user's reply
before handing over the next.

**Core principle:** never hand over step N+1 until the result of step N has been
seen and judged. The user's pasted output is the only evidence of what the machine
did; a step that was not checked did not succeed, it is unknown.

## When to Use

- The user will run the commands — on a server, VM, container, router, database or
  cloud console this session cannot reach, or one they want to stay in control of.
- The task has more than one or two steps, and later steps depend on what earlier
  ones produce: paths, versions, ports, errors.
- Requests like "walk me through installing X on my server", "give me the commands
  one at a time", "help me configure nginx for my app, I'll paste the output",
  "let's migrate this database step by step".

Precondition: **the user executes, the agent instructs.** If the session has shell
access to the target and the user wants the agent to do the work, this skill does
not apply — do the task directly. Local files the agent *can* read (a
`docker-compose.yml`, a config in the repository) may still be read to fill in
facts, but the steps themselves go to the user.

Skip / adapt if:

- **The user wants the whole runbook at once** — write it in one message, still
  numbered and with an expected result per step, and offer to go through it step by
  step if anything fails.
- **It is a single command** — give it, say what to expect, and skip the plan.
- **The user asks the agent to run the steps itself** partway through, and it
  can — stop guiding, say so, and continue as normal work.

## Red Flags — STOP and Re-read the Procedure

- "These next three steps are trivial, I'll send them together" → NO. One step per
  message. Batching is how a failure in the first goes unnoticed while the user
  runs the other two on a broken state.
- "They replied 'done', so it worked" → Only if the step's success has no output
  to check. If the step said "paste the output", ask for it.
- "The output has a warning but it probably doesn't matter" → Read it and say what
  it means. Either it is harmless and you say why, or it is the next step.
- "I don't know the distro / path / port, I'll assume the usual" → NO. Ask, or make
  the next step the command that finds out.
- "I'll put `<your-domain>` in the command and let them fill it in" → Only for a
  value you were not given. Anything the user already said goes into the command,
  so the block copies and runs as is.
- "I'll edit the config with `sed -i`, it's shorter" → Only for a one-character
  change on a known line. Otherwise show the file's new content, after a backup: a
  regex the user cannot read is an edit they cannot check.
- "Restarting is faster than validating" → NO. Validate the config first
  (`nginx -t`, `sshd -t`, `docker compose config`), then reload.
- "It failed, I'll move on and fix it later" → NO. A failed step is fixed, or
  consciously skipped with the user's agreement, before anything that depends on it.
- "Paste your `.env` so I can check it" → NO. Never ask for secrets; ask for the
  output with secrets redacted, or a command that shows only the names.

| Rationalization | Reality |
|---|---|
| "Waiting for every output is slow" | Each round trip is seconds. Debugging step 7 that was really broken at step 3 is an hour. |
| "The plan already lists the commands, they can read ahead" | The plan lists step *titles*. Commands are written when their step comes up, using what the earlier steps revealed. |
| "I'll ask all the questions as they come up" | Questions known up front are asked in one batch before step 1. Only what the machine reveals comes later. |
| "Expected output is obvious" | Not to someone running a command for the first time. State the success sign, or the user cannot tell you whether it worked. |
| "A one-liner with five `&&` is still one step" | One *action* per step. If it fails, the output must show which part failed. |

## Procedure

Create a todo per step of this procedure (not per step of the user's task).

### 1. Understand the goal

Restate the task in one or two sentences: what will exist or work when it is done,
and on which machine(s). If the goal itself is unclear — "set up my server" — ask
what the end state is before anything else.

Confirm the precondition: the user will run the commands. If this session can reach
the target and the user wants the work done for them, say so and do it directly
instead of guiding.

### 2. Gather what the task needs — in one batch

List what you need to know and what you already know (from the request, the
repository, earlier messages). Typical facts for server work:

| Fact | Why it matters |
|---|---|
| Hosts involved, and how the user reaches them (SSH user, jump host, console) | Every step names where it runs |
| OS and version (`/etc/os-release`, `sw_vers`, `(Get-CimInstance Win32_OperatingSystem).Caption`), architecture | Package manager, paths, service names |
| Shell: bash, zsh, or PowerShell | The syntax of every command |
| Privileges: root, `sudo`, an elevated PowerShell, or none | Whether commands carry `sudo`, or need "Run as administrator" |
| The app: how it runs today (systemd, Docker, Compose, PM2, bare process), its version, its paths | What to change and how to restart it |
| Names: domain, ports, users, database names | Filled into the commands |
| Constraints: downtime allowed, production or not, backups available | How careful each step must be |
| What already exists or was tried | Avoids redoing or clobbering it |

Ask everything the user must answer in **one message**. For facts the machine can
answer, don't ask — make **Step 1 a read-only discovery step** that prints them
all (see [references/step-format.md](references/step-format.md)).

Keep a running list of the facts as they are learned, and use them in every later
command.

### 3. Plan the steps and confirm the plan

Write the plan as a numbered list of **step titles**, one line each — no commands
yet. Mark:

- **⚠ risky** steps: anything destructive, a restart of a service people use,
  firewall or SSH changes, database migrations, deletions.
- **backup** steps, placed before the first change to anything that matters.
- **verify** steps, placed after each change that can be checked, and at the end.

Show the plan with the total ("8 steps"), and ask the user to confirm it or change
it. Do not hand over Step 1 in the same message, unless it is the read-only
discovery step and the user already asked to start.

### 4. Hand over one step, then stop

Every step uses the format in
[references/step-format.md](references/step-format.md):

- **Step N of M — title**
- **Where:** host, user, directory.
- **Why:** one line.
- The **command(s)** in one fenced block, in the target's shell (`bash` or
  `powershell`), copy-paste ready: no `$` or `PS>` prompts, every known value
  filled in, any remaining placeholder in `<angle-brackets>` and named right
  below.
- **Expect:** what success looks like — the line to look for, or "no output".
- **Send back:** the output (whole, or the last N lines), or just "done".
- **⚠** warnings when the step is risky: what could go wrong, how to undo it.

Then **stop**. Do not write step N+1, not even "after this we will…" with its
command.

Follow the command rules in
[references/server-safety.md](references/server-safety.md): backup before edit,
validate before reload, no interactive editors, no lock-out from SSH or RDP, bounded
output, no secrets in the chat — with the PowerShell and macOS forms of each.

### 5. Read the reply and judge the step

Compare the reply with the step's **Expect** line, then act on what it shows:

| The reply | Do |
|---|---|
| Output matching the expectation | Say in one line what it confirms, then hand over the next step. |
| An error, or output that contradicts the expectation | Say what it means, and give a **fix step** (`Step 3a`) — or a diagnostic step when the cause isn't clear yet. Re-check the original step's result before moving on. |
| Output that differs but isn't an error (another version, another path) | Record the new fact, say whether the plan changes, then continue. |
| "done" for a step that asked for output | Ask for the output. Don't continue on an unverified step. |
| "done" for a step with nothing to check | Continue. |
| A question | Answer it, then point back to the pending step. Don't advance. |
| "skip this" | Say what depends on it. Skip it if they confirm, and mark it skipped. |
| They ran something else, or ran ahead | Find out what they ran and what it printed, and re-plan from the real state. |
| "stop", "pause", "later" | Give the resume summary (step 7). |

If something learned changes the plan — a step becomes unnecessary, a new one is
needed — say so and show the updated list with the new total before going on.

### 6. Repeat until the last step

Steps 4 and 5 alternate until the plan is done. Keep "Step N of M" accurate on
every step, so the user always knows where they are.

### 7. Finish — or pause — with a summary

At the end, after a final verification step that proves the goal works end to end
(the site answers over HTTPS, the service survives a restart, the backup restores):

- **What was done** — the steps, one line each, with skipped ones marked.
- **What changed on the machine** — files created or edited (and their backups),
  packages installed, services enabled, ports opened, users created.
- **How to undo it**, briefly, for the risky changes.
- **Follow-ups** the user should know about — renewals, log rotation, monitoring,
  removing the backups once they're sure.

When the user pauses instead, give the same summary so far plus the **next step's
number and title**, so the session can resume later — in this conversation or a new
one.

## Quick Reference

| Rule | Value |
|---|---|
| Steps per message | One. Then stop. |
| Before step 1 | Goal restated, missing facts asked in one batch, plan confirmed |
| Step header | `Step N of M — title`, total kept accurate |
| Every step says | Where, why, the command, what to expect, what to send back |
| Commands | In the target's shell, copy-paste ready, known values filled in, no prompts |
| Placeholders | Only for values not yet given, in `<angle-brackets>`, named below the block |
| Advance when | The reply shows the step's expected result |
| On failure | Explain, fix step `Na`, re-verify, then continue |
| Before editing a file | Back it up |
| Before reloading a service | Validate its config |
| Secrets | Never requested; output pasted redacted |
| At the end | Final verification, then what changed and how to undo it |

## Common Mistakes

- **Two steps in one message.** The user runs both; the first failed, and the second
  ran on a broken state. One step, then stop.
- **Assuming success from "done".** If the step had output to check, ask for it.
- **Generic commands.** `sudo systemctl restart <service>` when the user already
  said the service is `myapp` makes them edit the command — and mistype it.
- **No expected result.** Without one the user cannot tell success from a quiet
  failure, and you cannot judge their reply.
- **Asking questions one at a time.** Ten round trips before Step 1. Batch what you
  know you need; let discovery commands answer the rest.
- **Editing in place with an editor, or with `sed -i` beyond a one-character
  change.** Neither leaves a record of the exact change, and both are easy to get wrong. Back up, write the content, show the
  diff, validate.
- **Moving on after a warning.** A warning ignored at step 3 is the error at
  step 6.
- **Unbounded output.** `journalctl -u myapp` dumps thousands of lines into the
  chat. Use `--no-pager -n 50`, `tail`, `grep`.
- **Locking the user out.** A firewall or SSH change applied without keeping the
  current session open and testing a new one can cost them the server.
- **Ending without a summary.** The user is left not knowing what changed on their
  machine or how to undo it.
