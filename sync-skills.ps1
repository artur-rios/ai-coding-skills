#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Mirrors the skills in this repo into the skill folders of your agents.

.DESCRIPTION
    For Windows, where it runs in the Windows PowerShell 5.1 that ships with
    Windows as well as in PowerShell 7 (pwsh), which also runs it on Linux and
    macOS. sync-skills.sh is its twin for Linux and macOS without PowerShell:
    the same options, .env and manifest, the same behaviour -- change both
    together.

    A skill is any top-level directory containing a SKILL.md file. Everything
    else in the repo (docs, README, LICENSE, .git, ...) is ignored.

    For each target folder the script:
      1. copies every skill in the repo, replacing an older copy (a copy that
         is already identical is left alone);
      2. removes the skills this repo used to ship but no longer does (renamed
         or merged ones), so they stop competing for the same requests;
      3. records what it installed in a manifest file in the target folder.

    Only skills this repo shipped are ever removed: the ones listed in the
    target's manifest, plus every skill that appears in this repo's git history
    (which covers copies synced before the manifest existed), and only if the
    folder still holds a SKILL.md. Skills from other sources in the same folder
    are never touched.

    The targets are the <NAME>_SKILLS=<folder> lines of .env (see .env.example).
    A folder may start with ~ for your home folder. Without a .env they are:
        CLAUDE_SKILLS = ~/.claude/skills   Claude Code
        AGENTS_SKILLS = ~/.agents/skills   Codex, Gemini CLI, opencode and the
                                           other agents that read that folder

.PARAMETER EnvFile
    Path to the env file. Defaults to .env next to this script.

.PARAMETER Target
    Restrict the sync to specific env keys (e.g. -Target CLAUDE_SKILLS).
    Defaults to every target.

.PARAMETER Update
    First fast-forward this clone from its upstream branch (git pull
    --ff-only), then sync what it pulled. Refuses a clone with uncommitted
    changes.

.PARAMETER WhatIf
    Show what would be copied and removed without touching the filesystem.

.EXAMPLE
    .\sync-skills.ps1
    .\sync-skills.ps1 -Update
    .\sync-skills.ps1 -Target CLAUDE_SKILLS
    .\sync-skills.ps1 -WhatIf

    If Windows refuses to run scripts, run it through the execution policy
    bypass for this one process:
    powershell -NoProfile -ExecutionPolicy Bypass -File .\sync-skills.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$EnvFile = (Join-Path $PSScriptRoot '.env'),
    [string[]]$Target = @(),
    [switch]$Update
)

$ErrorActionPreference = 'Stop'

# Lives in each target folder. Agents only load directories that contain a
# SKILL.md, so a plain file next to them is never mistaken for a skill.
$ManifestName = '.ai-coding-skills.manifest'

# A skill name, as the Agent Skills specification allows it. Anything else read
# from a manifest is ignored, so a damaged manifest can never point the removal
# outside the target folder.
$SkillNamePattern = '^[a-z0-9]+(-[a-z0-9]+)*$'

# $IsWindows does not exist in Windows PowerShell 5.1.
$OnWindows = $env:OS -eq 'Windows_NT'

$DefaultTargets = [ordered]@{
    CLAUDE_SKILLS = '~/.claude/skills'
    AGENTS_SKILLS = '~/.agents/skills'
}

function Read-EnvFile {
    param([string]$Path)

    $values = [ordered]@{}
    foreach ($line in Get-Content -LiteralPath $Path) {
        $trimmed = $line.Trim()
        if (-not $trimmed -or $trimmed.StartsWith('#')) { continue }

        $separator = $trimmed.IndexOf('=')
        if ($separator -lt 1) { continue }

        $key = $trimmed.Substring(0, $separator).Trim()
        $value = $trimmed.Substring($separator + 1).Trim().Trim('"', "'")
        if ($key.EndsWith('_SKILLS')) { $values[$key] = $value }
    }

    return $values
}

function Expand-HomePath {
    param([string]$Path)

    if ($Path -eq '~') { return $HOME }
    if ($Path -match '^~[\\/]') { return (Join-Path $HOME $Path.Substring(2)) }
    return $Path
}

function Test-AbsolutePath {
    param([string]$Path)

    if ($OnWindows) { return $Path -match '^([A-Za-z]:[\\/]|\\\\)' }
    return $Path.StartsWith('/')
}

# Every skill name that has ever had a SKILL.md at the top of this repo, on any
# branch. Empty (with a warning) when git or the history is unavailable.
function Get-HistoricSkillNames {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Warning 'git not found: retired skills are detected from the manifests only.'
        return @()
    }

    $paths = & git -C $PSScriptRoot log --all --name-only --format= -- '*/SKILL.md' 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Warning 'Could not read the git history: retired skills are detected from the manifests only.'
        return @()
    }

    return @($paths |
        Where-Object { $_ -match '^[^/]+/SKILL\.md$' } |
        ForEach-Object { $_.Split('/')[0] } |
        Sort-Object -Unique)
}

function Read-Manifest {
    param([string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) { return @() }
    return @(Get-Content -LiteralPath $Path |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ -and -not $_.StartsWith('#') })
}

# File path (relative to the root) -> SHA256 of every file under a folder.
function Get-TreeHashes {
    param([string]$Root)

    $full = (Resolve-Path -LiteralPath $Root).ProviderPath.TrimEnd('\', '/')
    $hashes = @{}
    foreach ($file in Get-ChildItem -LiteralPath $full -Recurse -File -Force) {
        $relative = $file.FullName.Substring($full.Length + 1).Replace('\', '/')
        $hashes[$relative] = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    }
    return $hashes
}

function Test-SameTree {
    param([string]$Source, [string]$Destination)

    if (-not (Test-Path -LiteralPath $Destination -PathType Container)) { return $false }
    if ((Get-Item -LiteralPath $Destination -Force).LinkType) { return $false }

    $expected = Get-TreeHashes -Root $Source
    $actual = Get-TreeHashes -Root $Destination
    if ($expected.Count -ne $actual.Count) { return $false }
    foreach ($key in $expected.Keys) {
        if ($actual[$key] -ne $expected[$key]) { return $false }
    }
    return $true
}

# Removes a folder, or only the link when it is a symlink or a junction: Windows
# PowerShell 5.1's Remove-Item -Recurse would empty the folder it points to.
function Remove-Tree {
    param([string]$Path)

    $item = Get-Item -LiteralPath $Path -Force
    if ($item.LinkType) {
        $item.Delete()
        return
    }
    Remove-Item -LiteralPath $Path -Recurse -Force
}

if ($Update) {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        throw '-Update needs git.'
    }

    $status = & git -C $PSScriptRoot status --porcelain --untracked-files=no
    if ($LASTEXITCODE -ne 0) { throw "-Update needs a git clone: $PSScriptRoot is not one." }
    if ($status) { throw "-Update refuses to pull into a clone with uncommitted changes: $PSScriptRoot" }

    if ($PSCmdlet.ShouldProcess($PSScriptRoot, 'Update the clone (git pull --ff-only)')) {
        Write-Host "Updating $PSScriptRoot (git pull --ff-only)..."
        & git -C $PSScriptRoot pull --ff-only --quiet
        if ($LASTEXITCODE -ne 0) { throw "git pull --ff-only failed in $PSScriptRoot" }

        # Run the freshly pulled script, not this copy: it may have changed.
        $parameters = @{} + $PSBoundParameters
        $parameters.Remove('Update')
        & $PSCommandPath @parameters
        return
    }
}

if (Test-Path -LiteralPath $EnvFile) {
    $targets = Read-EnvFile -Path $EnvFile
}
elseif ($PSBoundParameters.ContainsKey('EnvFile')) {
    throw "Env file not found: $EnvFile"
}
else {
    Write-Host 'No .env next to the script: using the default targets.'
    $targets = $DefaultTargets
}

foreach ($key in $Target) {
    if (-not $targets.Contains($key)) {
        Write-Warning "$key is not a target (see .env.example) - skipping."
    }
}

$skills = Get-ChildItem -LiteralPath $PSScriptRoot -Directory |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } |
    Sort-Object Name

if (-not $skills) {
    throw "No skills found in $PSScriptRoot (a skill is a directory containing SKILL.md)."
}

$skillNames = @($skills.Name)
$historicNames = Get-HistoricSkillNames

Write-Host "Skills found ($($skills.Count)): $($skillNames -join ', ')"

$failed = $false

foreach ($key in @($targets.Keys)) {
    if ($Target -and $key -notin $Target) { continue }

    $destinationRoot = Expand-HomePath -Path $targets[$key]

    if ([string]::IsNullOrWhiteSpace($destinationRoot)) {
        Write-Warning "$key is empty in $EnvFile - skipping."
        continue
    }
    if (-not (Test-AbsolutePath -Path $destinationRoot)) {
        Write-Warning "$key=$destinationRoot is not an absolute path on this system - skipping."
        continue
    }

    Write-Host ""
    Write-Host "-> $key : $destinationRoot"

    # A failure stops this target, then the next one is tried.
    try {
        if ($PSCmdlet.ShouldProcess($destinationRoot, 'Create destination root')) {
            if (-not (Test-Path -LiteralPath $destinationRoot)) {
                New-Item -ItemType Directory -Path $destinationRoot -Force | Out-Null
            }
        }

        foreach ($skill in $skills) {
            $destination = Join-Path $destinationRoot $skill.Name

            if (Test-SameTree -Source $skill.FullName -Destination $destination) {
                Write-Host "   = $($skill.Name) (unchanged)"
                continue
            }

            if ($PSCmdlet.ShouldProcess($destination, "Copy skill '$($skill.Name)'")) {
                if (Test-Path -LiteralPath $destination) {
                    Remove-Tree -Path $destination
                }
                Copy-Item -LiteralPath $skill.FullName -Destination $destination -Recurse -Force
            }

            Write-Host "   + $($skill.Name)"
        }

        # Retired = shipped by this repo once (manifest or git history), not shipped now.
        $manifestPath = Join-Path $destinationRoot $ManifestName
        $shippedNames = @(Read-Manifest -Path $manifestPath) + $historicNames | Sort-Object -Unique
        $retiredNames = @($shippedNames | Where-Object { $_ -cmatch $SkillNamePattern -and $_ -notin $skillNames })

        foreach ($name in $retiredNames) {
            $stale = Join-Path $destinationRoot $name

            # Only a directory that still looks like a skill is removed.
            if (-not (Test-Path -LiteralPath (Join-Path $stale 'SKILL.md'))) { continue }

            if ($PSCmdlet.ShouldProcess($stale, "Remove retired skill '$name'")) {
                Remove-Tree -Path $stale
            }

            Write-Host "   - $name (no longer in this repo)"
        }

        if ($PSCmdlet.ShouldProcess($manifestPath, 'Write manifest')) {
            $header = "# Skills installed by $(Join-Path $PSScriptRoot 'sync-skills.ps1'). Do not edit;"
            $note = '# the next sync uses this list to remove skills the repo no longer ships.'
            # UTF-8 without a byte order mark, which Windows PowerShell 5.1's Set-Content would add.
            [System.IO.File]::WriteAllLines($manifestPath, [string[]](@($header, $note) + $skillNames))
        }
    }
    catch {
        Write-Warning "$key failed: $($_.Exception.Message)"
        $failed = $true
    }
}

Write-Host ""
if ($failed) {
    throw 'Done, with errors.'
}
Write-Host "Done."
