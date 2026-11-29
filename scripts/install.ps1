# Claude Dotnet Toolkit installer. Run from the root of YOUR repository.
# Writes only under .claude/. No network, no admin, runs no project code.
[CmdletBinding()]
param(
    [ValidateSet('install', 'uninstall', 'verify')]
    [string]$Action = 'install',
    [switch]$DryRun,
    [switch]$Force,
    [string[]]$Profiles = @()
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$Version = '0.1.0'
$KnownProfiles = @('aspnetcore', 'library', 'console-worker', 'tests', 'legacy', 'multitarget')
$Src = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$ManifestRel = '.claude/dotnet-toolkit.manifest'
$BackupRoot = '.claude/dotnet-toolkit-backup'
$Utf8 = New-Object System.Text.UTF8Encoding($false)

# "-Profiles a,b" arrives as one string with "pwsh -File", so split it.
$Profiles = @($Profiles | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
foreach ($name in $Profiles) {
    if ($KnownProfiles -cnotcontains $name) { throw "unknown profile: $name" }
}

$Root = (Get-Location).ProviderPath
if (-not (Test-Path -LiteralPath (Join-Path $Root '.git'))) { throw "$Root is not a repository root (no .git). cd to the root first." }
if ($Root -eq $Src) { throw 'run this from your own repository, not from the toolkit folder.' }

function Get-Full([string]$Rel) { return [IO.Path]::Combine($Root, $Rel) }

# Hash ignores CR so a CRLF checkout does not look like a user edit.
function Get-NormalizedHash([string]$Path) {
    $bytes = [byte[]]@([IO.File]::ReadAllBytes($Path) | Where-Object { $_ -ne 13 })
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $hash = $sha.ComputeHash([byte[]]$bytes) } finally { $sha.Dispose() }
    return -join ($hash | ForEach-Object { $_.ToString('x2') })
}

# Only these locations may ever be written or removed, whatever the manifest says.
function Assert-Rel([string]$Rel) {
    if ($Rel.StartsWith('/') -or $Rel.Contains('\') -or $Rel.Contains('..') -or $Rel.Contains('//') -or $Rel.Contains(':')) {
        throw "unsafe path in manifest or payload: $Rel"
    }
    if (-not ($Rel.StartsWith('.claude/rules/') -or $Rel.StartsWith('.claude/skills/') -or $Rel.StartsWith("$BackupRoot/"))) {
        throw "path outside toolkit locations: $Rel"
    }
}

# Refuse to read or write through a symlink or junction below the repository root.
function Assert-NoLink([string]$Rel) {
    $cur = $Root
    foreach ($part in $Rel.Split('/')) {
        $cur = [IO.Path]::Combine($cur, $part)
        $item = Get-Item -LiteralPath $cur -Force -ErrorAction SilentlyContinue
        if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "$cur is a symlink or junction; refusing to follow it"
        }
    }
}

Assert-NoLink $ManifestRel
Assert-NoLink $BackupRoot

# Manifest lines: sha256 <TAB> path <TAB> backup-of-original-or-dash
$Entries = @{}
if (Test-Path -LiteralPath (Get-Full $ManifestRel)) {
    foreach ($line in [IO.File]::ReadAllLines((Get-Full $ManifestRel))) {
        if (-not $line -or $line.StartsWith('#')) { continue }
        $f = $line.Split("`t")
        if ($f.Count -ne 3) { throw "malformed manifest line: $line" }
        Assert-Rel $f[1]
        if ($f[2] -ne '-') {
            Assert-Rel $f[2]
            if (-not $f[2].StartsWith("$BackupRoot/")) { throw "bad backup path: $($f[2])" }
        }
        $Entries[$f[1]] = @{ Hash = $f[0]; Backup = $f[2] }
    }
}

function Save-Manifest {
    if ($DryRun) { return }
    $path = Get-Full $ManifestRel
    if ($Entries.Count -eq 0) {
        if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
        return
    }
    [void][IO.Directory]::CreateDirectory((Get-Full '.claude'))
    $keys = [string[]]@($Entries.Keys)
    [Array]::Sort($keys, [StringComparer]::Ordinal)
    $text = "# claude-dotnet-toolkit $Version`n"
    foreach ($k in $keys) { $text += "$($Entries[$k].Hash)`t$k`t$($Entries[$k].Backup)`n" }
    [IO.File]::WriteAllText($path, $text, $Utf8)
}

$Stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ') + "-$PID"
function Backup-File([string]$Rel) {
    $to = "$BackupRoot/$Stamp/$Rel"
    Assert-NoLink $to
    if (-not $DryRun) {
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName((Get-Full $to)))
        Copy-Item -LiteralPath (Get-Full $Rel) -Destination (Get-Full $to)
    }
    return $to
}

function Copy-Into([string]$From, [string]$Rel) {
    if ($DryRun) { return }
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName((Get-Full $Rel)))
    Copy-Item -LiteralPath $From -Destination (Get-Full $Rel) -Force
}

function Show-Inspection {
    Write-Output "Repository: $Root"
    $skip = '[\\/](\.git|node_modules|bin|obj)([\\/]|$)'
    $found = @(Get-ChildItem -LiteralPath $Root -Recurse -Depth 3 -File -Force -ErrorAction SilentlyContinue |
        Where-Object {
            $_.FullName.Substring($Root.Length) -notmatch $skip -and
            $_.Name -match '(\.sln|\.slnx|\.csproj)$|^(global\.json|Directory\..*\.props|NuGet\.config|\.editorconfig)$'
        } | Select-Object -First 40)
    if ($found.Count -gt 0) {
        Write-Output 'Found .NET files (not modified):'
        $found | ForEach-Object { Write-Output ('  .' + $_.FullName.Substring($Root.Length)) }
    } else {
        Write-Output 'warning: no .NET solution or project files found within 4 levels.'
    }
    foreach ($f in @('CLAUDE.md', '.claude/CLAUDE.md', 'AGENTS.md', '.claude/settings.json')) {
        if (Test-Path -LiteralPath (Get-Full $f)) { Write-Output "Existing $f (will not be touched)" }
    }
}

function Get-Payload {
    $base = Join-Path $Src 'toolkit'
    if (-not (Test-Path -LiteralPath (Join-Path $base '.claude'))) { throw "payload not found next to this script: $base" }
    Get-ChildItem -LiteralPath (Join-Path $base '.claude') -Recurse -File -Force -Filter '*.md' |
        Sort-Object FullName |
        ForEach-Object { @{ From = $_.FullName; To = $_.FullName.Substring($base.Length + 1).Replace('\', '/') } }
    $names = @($Profiles)
    foreach ($k in @($Entries.Keys)) {
        if ($k -match '^\.claude/rules/dotnet-profile-([a-z-]+)\.md$') { $names += $Matches[1] }
    }
    foreach ($n in @($names | Sort-Object -Unique)) {
        $from = [IO.Path]::Combine($Src, 'profiles', "$n.md")
        if (Test-Path -LiteralPath $from) { @{ From = $from; To = ".claude/rules/dotnet-profile-$n.md" } }
    }
}

function Install-Toolkit {
    Show-Inspection
    if ($DryRun) { Write-Output 'DRY RUN: nothing will be written.' }
    $list = @(Get-Payload)
    # Validate every destination before writing anything.
    foreach ($item in $list) { Assert-Rel $item.To; Assert-NoLink $item.To }
    $created = 0; $updated = 0; $same = 0; $skipped = 0
    foreach ($item in $list) {
        $dst = $item.To
        $new = Get-NormalizedHash $item.From
        $entry = $Entries[$dst]
        $oldBackup = '-'
        if ($entry) { $oldBackup = $entry.Backup }
        $full = Get-Full $dst
        if (-not (Test-Path -LiteralPath $full)) {
            Write-Output "  create    $dst"; Copy-Into $item.From $dst
            $Entries[$dst] = @{ Hash = $new; Backup = $oldBackup }; $created++
        } elseif (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
            Write-Output "  CONFLICT  $dst is not a regular file; skipped"; $skipped++
        } else {
            $cur = Get-NormalizedHash $full
            if ($cur -eq $new) {
                Write-Output "  unchanged $dst"; $same++
                if ($entry) { $Entries[$dst] = @{ Hash = $new; Backup = $oldBackup } }
            } elseif ($entry -and $cur -eq $entry.Hash) {
                $b = Backup-File $dst
                Write-Output "  update    $dst (previous: $b)"; Copy-Into $item.From $dst
                $Entries[$dst] = @{ Hash = $new; Backup = $oldBackup }; $updated++
            } elseif ($Force) {
                $b = Backup-File $dst
                Write-Output "  overwrite $dst (backup: $b)"
                # Remember the first user-owned original so uninstall can restore it.
                if (-not $entry) { $oldBackup = $b }
                Copy-Into $item.From $dst
                $Entries[$dst] = @{ Hash = $new; Backup = $oldBackup }; $updated++
            } else {
                Write-Output "  SKIP      $dst differs from the toolkit version (use -Force to replace, with backup)"; $skipped++
            }
        }
        Save-Manifest
    }
    Write-Output "Summary: created=$created updated=$updated unchanged=$same skipped=$skipped"
    if (-not $DryRun) {
        Write-Output 'Review with: git status --short .claude'
        Write-Output "Add to .gitignore if you commit .claude/: $BackupRoot/"
    }
}

function Uninstall-Toolkit {
    if ($Entries.Count -eq 0) { Write-Output "No manifest ($ManifestRel); nothing to uninstall."; return }
    if ($DryRun) { Write-Output 'DRY RUN: nothing will be written.' }
    $keys = [string[]]@($Entries.Keys)
    [Array]::Sort($keys, [StringComparer]::Ordinal)
    foreach ($p in $keys) {
        Assert-NoLink $p
        if ($Entries[$p].Backup -ne '-') { Assert-NoLink $Entries[$p].Backup }
    }
    $removed = 0; $kept = 0
    foreach ($p in $keys) {
        $h = $Entries[$p].Hash; $b = $Entries[$p].Backup; $full = Get-Full $p
        if (-not (Test-Path -LiteralPath $full)) {
            Write-Output "  gone      $p"
        } else {
            $edited = (Get-NormalizedHash $full) -ne $h
            if ($edited -and -not $Force) {
                Write-Output "  KEEP      $p was edited after install (use -Force to remove, with backup)"; $kept++; continue
            }
            if ($edited) { $saved = Backup-File $p; Write-Output "  backup    $saved" }
            if ($b -ne '-' -and (Test-Path -LiteralPath (Get-Full $b))) {
                Write-Output "  restore   $p"; Copy-Into (Get-Full $b) $p
            } else {
                Write-Output "  remove    $p"
                if (-not $DryRun) { Remove-Item -LiteralPath $full -Force }
            }
            $removed++
        }
        $Entries.Remove($p); Save-Manifest
    }
    if (-not $DryRun) {
        $dirs = @()
        $skills = Get-Full '.claude/skills'
        if (Test-Path -LiteralPath $skills) {
            $dirs += @(Get-ChildItem -LiteralPath $skills -Directory -Filter 'dotnet-*' | ForEach-Object { $_.FullName })
        }
        $dirs += @($skills, (Get-Full '.claude/rules'), (Get-Full '.claude'))
        foreach ($d in $dirs) {
            if ((Test-Path -LiteralPath $d) -and -not (Get-ChildItem -LiteralPath $d -Force)) { Remove-Item -LiteralPath $d -Force }
        }
    }
    Write-Output "Summary: removed=$removed kept=$kept"
    if (Test-Path -LiteralPath (Get-Full $BackupRoot)) { Write-Output "Backups remain in $BackupRoot/ (delete when no longer needed)." }
}

function Test-Toolkit {
    Show-Inspection
    $script:Bad = $false
    if ($Entries.Count -eq 0) {
        Write-Output 'Toolkit: no manifest (not installed by script, or copied manually).'; $script:Bad = $true
    } else {
        foreach ($p in @($Entries.Keys | Sort-Object)) {
            Assert-NoLink $p
            if (-not (Test-Path -LiteralPath (Get-Full $p) -PathType Leaf)) { Write-Output "  MISSING   $p"; $script:Bad = $true }
            elseif ((Get-NormalizedHash (Get-Full $p)) -ne $Entries[$p].Hash) { Write-Output "  edited    $p" }
            else { Write-Output "  ok        $p" }
        }
        Write-Output "Toolkit files tracked: $($Entries.Count)"
    }
    if (Get-Command dotnet -ErrorAction SilentlyContinue) {
        Write-Output 'Installed .NET SDKs:'
        & dotnet --list-sdks | ForEach-Object { Write-Output "  $_" }
    } else {
        Write-Output 'dotnet not found on PATH: install the SDK your repository requires: https://dotnet.microsoft.com/download'
    }
    if (Test-Path -LiteralPath (Get-Full 'global.json')) {
        Write-Output 'global.json (root):'
        Get-Content -LiteralPath (Get-Full 'global.json') | ForEach-Object { Write-Output "  $_" }
    }
    Write-Output 'No build, restore or test was run.'
}

switch ($Action) {
    'install' { Install-Toolkit }
    'uninstall' { Uninstall-Toolkit }
    'verify' { Test-Toolkit; if ($script:Bad) { exit 1 } }
}
