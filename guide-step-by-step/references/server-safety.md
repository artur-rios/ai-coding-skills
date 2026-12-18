# Server Safety

Rules for the commands a step hands over. The user runs them on machines that
matter to them, often in production, and trusts that a copied command is safe to
paste.

## Writing commands

- **Copy-paste ready.** No `$`, `#` or `PS>` prompts, no line numbers, no "…".
  Long commands are split with `\` at the end of a line (a backtick in
  PowerShell), never wrapped by hand.
- **Explicit privileges.** Put `sudo` on the commands that need it, rather than
  telling the user to become root.
- **Non-interactive where it is safe.** `apt-get install -y` for a package the plan
  named. Where a command will prompt anyway (`certbot`, `passwd`,
  `mysql_secure_installation`), list the questions it asks and the answers to give.
- **No editors.** Not `nano`, not `vim`: the exact change is unrecorded and easy to
  get wrong. Write files with a quoted heredoc, so `$` and backticks in the content
  are written as they are:

  ```bash
  sudo tee /etc/nginx/sites-available/app.example.com > /dev/null <<'EOF'
  server {
      listen 80;
      server_name app.example.com;
      location / {
          proxy_pass http://127.0.0.1:3000;
      }
  }
  EOF
  ```

- **No `sed -i` for anything a person must read.** A one-character substitution
  in a known line is fine; anything else, write the whole file or the whole block.
- **No commands that never return.** No `tail -f`, `journalctl -f`, `docker logs -f`
  or apps started in the foreground. If one is needed, say "press Ctrl+C after you
  see …".
- **Bounded output.** `--no-pager`, `-n 50`, `| tail -n 20`, `| grep -i error`, so
  the paste fits in the chat and the relevant part is in it.
- **Idempotent where possible.** `mkdir -p`, `ln -sf`, `cp -n`, so a step the user
  runs twice does no harm.

## Changing things

- **Back up before editing**, in the same step as the edit and before it, into a
  folder no service reads its configuration from, following symlinks:

  ```bash
  B=/var/backups/$(basename <file>).$(date +%Y%m%d-%H%M%S)
  sudo mkdir -p /var/backups && sudo cp -pL <file> "$B" && echo "backup: $B"
  ```

  Not next to the file: a copy in `sites-enabled/` or `conf.d/` is loaded as a
  second configuration. And not `cp -a`, which copies a symlink (Debian's
  `sites-enabled/*` are symlinks) as a link — the edit then changes the "backup"
  too. Ask for the `backup:` line back, and name the backup in the summary at the
  end.
- **Show the change.** After writing a file that existed, `diff -u "$B" <file>` in
  the same step, so the user and you both see what changed.
- **Validate before applying.**

  | Service | Validate | Then |
  |---|---|---|
  | nginx | `sudo nginx -t` | `sudo systemctl reload nginx` |
  | Apache | `sudo apachectl configtest` | `sudo systemctl reload apache2` |
  | SSH | `sudo sshd -t` | `sudo systemctl reload ssh` (or `sshd`); after changing `Port` or `ListenAddress` on Ubuntu 22.10 and later, where sshd is socket-activated: `sudo systemctl daemon-reload`, then `sudo systemctl restart ssh.socket` |
  | sudoers | `sudo visudo -c` | — |
  | systemd unit | `sudo systemd-analyze verify <unit>` | `sudo systemctl daemon-reload`, then `sudo systemctl restart <unit>` — a daemon-reload alone leaves the running service on the old unit |
  | Docker Compose | `docker compose config -q` | `docker compose up -d` |
  | Caddy | `caddy validate --config <file>` | `sudo systemctl reload caddy` |

- **Reload rather than restart** when the service supports it, and say when a
  restart causes downtime. A unit without a reload action answers `reload` with
  "Job type reload is not applicable": restart it instead.
- **Check that the change took effect**, in the next step: the port listens
  (`ss -tlnp`), the site answers (`curl -I`), the service runs the new
  configuration. A successful reload is not proof.
- **Snapshot before the irreversible.** Before a database migration, a package
  upgrade across major versions or a deletion, a backup step comes first — a dump,
  a VM snapshot, a copy — and a step that confirms it exists and isn't empty.
- **Say what a destructive command removes.** Before `rm -rf`, `docker volume rm`,
  `DROP`, `docker system prune`: a step that lists what would be removed, then the
  removal as its own step.

## Not losing the server

- **Firewall and SSH changes keep the current session open.** Tell the user, in the
  step, to leave their current SSH session connected and to test from a **new**
  one before closing it.
- **Allow before you deny.** Open the SSH port (`sudo ufw allow OpenSSH`, or the
  custom port) before enabling a firewall or changing a default policy.
- **Know the way back in.** Before a risky change on a remote machine, ask whether
  they have console access (the provider's web console, IPMI), and say what to run
  from it if access is lost.

## On Windows and macOS

The rules are the same; the commands change. On Windows the step's block is
PowerShell, and **Where** says whether it needs "Run as administrator".

| Rule | Linux | Windows (PowerShell) | macOS |
|---|---|---|---|
| Back up | `sudo cp -pL <file> "$B"`, `B` under `/var/backups` (above) | `$B = "$env:ProgramData\backups\$(Split-Path -Leaf <file>).$(Get-Date -Format yyyyMMdd-HHmmss)"`, `New-Item -ItemType Directory -Force (Split-Path $B)`, `Copy-Item <file> $B` | as on Linux |
| Write a file | `sudo tee <file> > /dev/null <<'EOF'` | a single-quoted here-string, `@' … '@ \| Set-Content -Encoding utf8 <file>` | as on Linux |
| Show the change | `diff -u "$B" <file>` | `Compare-Object (Get-Content $B) (Get-Content <file>)` | as on Linux |
| Service state | `systemctl status <svc> --no-pager` | `Get-Service <svc>` | `brew services list`, `sudo launchctl print system/<label>` |
| Reload / restart | `sudo systemctl reload <svc>` (`restart` when the unit has no reload) | `Restart-Service <svc>` | `brew services restart <svc>` |
| Logs, bounded | `journalctl -u <svc> --no-pager -n 50` | `Get-WinEvent -LogName Application -MaxEvents 50` | `log show --last 10m --predicate 'process == "<name>"' \| tail -n 50` |
| Output, bounded | `\| tail -n 20` | `\| Select-Object -Last 20` | `\| tail -n 20` |
| Firewall | `ufw` / `firewalld` | `New-NetFirewallRule` | `socketfilterfw` or `pf` |
| Read a secret | `read -rs VAR` | `$secret = Read-Host -AsSecureString` | `read -rs VAR` |

- **PowerShell 5.1 or 7.** Windows ships Windows PowerShell 5.1; `pwsh` (7) may not
  be installed. Ask, or check with `$PSVersionTable.PSVersion`, and keep to what
  5.1 has unless 7 is there: `Set-Content -Encoding utf8` writes a byte order
  mark in 5.1, which some configs reject — use
  `[IO.File]::WriteAllText(<absolute path>, <text>)` for those. The path must be
  absolute: .NET resolves a relative one against the process's folder, not
  PowerShell's current location (`"$PWD\<name>"` turns one into the other).
- **Remote Desktop is the SSH of Windows.** A firewall or network change keeps the
  current RDP or WinRM session open and is tested from a new one.
- **`Set-ExecutionPolicy`** is never changed machine-wide to run one script;
  `powershell -ExecutionPolicy Bypass -File <script>` runs it once.

## Secrets

- **Never ask for secret values**: passwords, tokens, private keys, `.env` contents,
  connection strings.
- To check a secret is **set**, print names, not values:
  `grep -oE '^[[:space:]]*(export[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*=' .env`, or
  `test -n "$VAR" && echo set`. PowerShell:
  `Select-String -Path .env -Pattern '^\s*(export\s+)?([A-Za-z_]\w*)=' | ForEach-Object { $_.Matches[0].Groups[2].Value }`,
  or `[bool]$env:VAR`.
- To have the user **enter** a secret, use a command that reads it without echoing
  or keeping it in the history: `read -rs DB_PASSWORD`, then use `"$DB_PASSWORD"`,
  or write it to a file with `chmod 600`.
- Remind the user to **redact** tokens, keys and passwords from any output before
  pasting it, when a step's output may contain them (`docker inspect`, `env`,
  connection errors).
