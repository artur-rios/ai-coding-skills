# Step Format

Every step the user receives has the same shape, so they always know where to look
for the command, where to run it and what to send back.

## The template

````markdown
### Step <N> of <M> — <title>

**Where:** <host>, as <user> (with `sudo` | as root | in PowerShell run as administrator), in <directory | any directory>
**Why:** <one line: what this step achieves>

```<bash | powershell>
<command(s), copy-paste ready>
```

<Only when the block has placeholders:> Replace `<placeholder>` with <what it is>.

**Expect:** <the line to look for | "no output" | the exit status that means success>
**Send back:** <"the whole output" | "the last 20 lines" | "just 'done'">

<Only when risky:> ⚠ <what could go wrong, and how to undo it>
````

Leave out the lines that have nothing to say (no placeholders, no risk). Keep the
rest, even when it feels obvious.

## Choosing what the user sends back

| The step | Ask for |
|---|---|
| Discovery or diagnosis | The whole output, bounded by the command itself |
| A change whose command prints its result (`apt install`, `docker compose up -d`) | The last 10–20 lines |
| A change that prints nothing on success (`tee`, `cp`, `chmod`) | "done", or the error if one appears — and verify it in a later step |
| A validation (`nginx -t`, `sshd -t`) | The whole output: it is short and it is the verdict |
| A verification (`systemctl status`, `curl -I`) | The whole output |

## What counts as one step

One **action** whose result can be checked. A step may hold several commands when
they form that action and the output still shows which part failed:

- Fine: back up a file, write its new content, show the diff — one action, "edit
  the config", and each part prints or fails visibly.
- Fine: a read-only discovery step that prints several facts, each under a
  heading (below).
- Not fine: install a package, edit its config and restart it — three actions, each
  with its own way to fail.

## The discovery step

When the plan needs facts the machine can answer, make Step 1 a read-only command
that prints them all, each under its own heading, so one paste answers everything:

```bash
echo '== os';      cat /etc/os-release | head -n 4
echo '== arch';    uname -m
echo '== user';    id
echo '== disk';    df -h / | tail -n 1
echo '== docker';  docker --version 2>&1; docker compose version 2>&1
echo '== nginx';   nginx -v 2>&1
echo '== ports';   sudo ss -tlnp | head -n 30
```

Tailor the list to the task — only what later steps will use. `2>&1` keeps
"command not found" in the output instead of losing it, since its absence is a
fact too.

On macOS, `sw_vers` replaces `/etc/os-release`, and `sudo lsof -iTCP -sTCP:LISTEN -nP`
replaces `ss`. On Windows, the same step in PowerShell:

```powershell
'== os';      Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture
'== shell';   $PSVersionTable.PSVersion.ToString()
'== admin';   ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
'== disk';    Get-PSDrive C | Select-Object Used, Free
'== docker';  docker --version 2>&1; docker compose version 2>&1
'== ports';   Get-NetTCPConnection -State Listen | Sort-Object LocalPort | Select-Object -First 30 LocalAddress, LocalPort, OwningProcess
```

## A worked exchange

The user asked to put their Node app, running on port 3000, behind nginx with
HTTPS on `app.example.com`. The discovery step showed Ubuntu 24.04 and nginx not
installed; the plan was confirmed with 7 steps.

> ### Step 2 of 7 — Install nginx
>
> **Where:** `web-01`, as your SSH user (with `sudo`), any directory
> **Why:** nginx will receive HTTPS traffic and forward it to the app on port 3000.
>
> ```bash
> sudo apt-get update && sudo apt-get install -y nginx
> systemctl is-active nginx
> ```
>
> **Expect:** the install finishes without `E:` lines, and the last line is
> `active`.
> **Send back:** the last 10 lines.

The user pastes output ending in `active`. The next message opens with one line —
"nginx is installed and running." — then Step 3. Had the last line been `failed`,
the next message would explain that, and give `Step 2a` to read
`sudo journalctl -u nginx --no-pager -n 30`, instead of Step 3.
