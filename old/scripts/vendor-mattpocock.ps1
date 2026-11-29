# vendor-mattpocock.ps1
# Vendors the pinned mattpocock/skills release into shared/skills and rewrites the
# provenance records from what is actually on disk.
#
#   # 1. get the release source (any way that works on this machine; the sandbox blocks
#   #    schannel clients, so codeload through curl or node may be the only option)
#   # 2. unpack it, then:
#   pwsh -NoProfile -File .\scripts\vendor-mattpocock.ps1 -Source _vendor\src\skills-<sha>
#
# Optional, and worth it: pass -TreeJson with the recursive git tree of the pinned commit
# (https://api.github.com/repos/mattpocock/skills/git/trees/<sha>?recursive=1). Every source
# file is then checked against the git-blob SHA-1 of that tree before a single file is copied,
# which is what makes the pin mean something.
#
# The skill list comes from the commit's own .claude-plugin/plugin.json, not from a directory
# listing: that file is upstream's definition of what ships.
#
# Messages are ASCII on purpose: Windows PowerShell 5.1 reads a BOM-less .ps1 as ANSI.

[CmdletBinding()]
param(
    # Root of the unpacked release tarball (the directory that holds skills/ and .claude-plugin/).
    [Parameter(Mandatory = $true)]
    [string]$Source,

    # Optional recursive git tree JSON of the pinned commit: enables the SHA-1 check.
    [string]$TreeJson = '',

    [string]$Commit = '24fe0ef7737efae15c87225755e9f6f5965e4888',
    [string]$Tag = 'v1.3.1',
    [string]$CommitDate = '2026-10-04',
    [string]$Retrieved = (Get-Date -Format 'yyyy-MM-dd'),

    [switch]$WhatIfOnly
)

$ErrorActionPreference = 'Stop'

$base = Split-Path -Parent $PSScriptRoot
$skillsRoot = Join-Path $base 'shared\skills'
$sourceRoot = (Resolve-Path -LiteralPath $Source).Path

# Skills of this section that do not come from this repository. Never touched, never removed.
$keep = @('architecture-drift-check', 'karpathy-guidelines')

$pluginPath = Join-Path $sourceRoot '.claude-plugin\plugin.json'
if (-not (Test-Path -LiteralPath $pluginPath)) {
    throw "not a skills release root (no .claude-plugin/plugin.json): $sourceRoot"
}
$plugin = Get-Content -Raw -LiteralPath $pluginPath | ConvertFrom-Json

# ---------------------------------------------------------------- optional SHA-1 verification
function Get-GitBlobSha1 {
    param([string]$Path)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $header = [System.Text.Encoding]::ASCII.GetBytes(('blob {0}' -f $bytes.Length) + [char]0)
    $all = New-Object byte[] ($header.Length + $bytes.Length)
    [System.Array]::Copy($header, 0, $all, 0, $header.Length)
    [System.Array]::Copy($bytes, 0, $all, $header.Length, $bytes.Length)
    $sha1 = [System.Security.Cryptography.SHA1]::Create()
    try { return ([System.BitConverter]::ToString($sha1.ComputeHash($all))).Replace('-', '').ToLowerInvariant() }
    finally { $sha1.Dispose() }
}

if ($TreeJson) {
    $tree = Get-Content -Raw -LiteralPath $TreeJson | ConvertFrom-Json
    $blobs = @($tree.tree | Where-Object { $_.type -eq 'blob' })
    Write-Host ("verifying {0} files against the git tree of {1}" -f $blobs.Count, $Commit.Substring(0, 8))
    $bad = @()
    $missing = @()
    foreach ($blob in $blobs) {
        $local = Join-Path $sourceRoot ($blob.path -replace '/', '\')
        if (-not (Test-Path -LiteralPath $local)) { $missing += $blob.path; continue }
        if ((Get-GitBlobSha1 -Path $local) -ne $blob.sha) { $bad += $blob.path }
    }
    # A symlink in the tree (AGENTS.md -> CLAUDE.md) cannot be unpacked on Windows and is never
    # vendored, so a missing entry is tolerated but reported.
    if ($bad.Count -gt 0) { throw ("{0} file(s) do not match the tree: {1}" -f $bad.Count, ($bad -join ', ')) }
    if ($missing.Count -gt 0) { Write-Host ("  not unpacked, not vendored: {0}" -f ($missing -join ', ')) }
    Write-Host "  all present files match the tree"
}

# ---------------------------------------------------------------- per-skill provenance text
$defaultDeviation = @(
    'None: the folder is vendored as it is in the source. `agents/openai.yaml` is the provider',
    'companion the source ships next to `SKILL.md`; DSH does not read it.'
)

$deviations = @{
    'diagnosing-bugs' = @(
        'None: the folder is vendored as it is in the source. `scripts/hitl-loop.template.sh` is a',
        'template the skill fills in, not a script that runs on its own. `agents/openai.yaml` is the',
        'provider companion the source ships next to `SKILL.md`; DSH does not read it.'
    )
    'prototype'       = @(
        'None: the folder is vendored as it is in the source. `LOGIC.md` and `UI.md` are the two',
        'variants the skill chooses between. `agents/openai.yaml` is the provider companion the',
        'source ships next to `SKILL.md`; DSH does not read it.'
    )
    'teach'           = @(
        'None: the folder is vendored as it is in the source. The four `*-FORMAT.md` files are the',
        'document templates the skill writes. `agents/openai.yaml` is the provider companion the',
        'source ships next to `SKILL.md`; DSH does not read it.'
    )
    'pr'              = @(
        'None: the folder is vendored as it is in the source. `CREDITS.md` records where the',
        'summary-visual technique came from. `agents/openai.yaml` is the provider companion the',
        'source ships next to `SKILL.md`; DSH does not read it.'
    )
    'wizard'          = @(
        'None: the folder is vendored as it is in the source. `template.sh` is the fixed library the',
        'generated wizard is built on, and it needs bash: on Windows that is Git for Windows or WSL,',
        'which the skill itself says nothing about. `agents/openai.yaml` is the provider companion',
        'the source ships next to `SKILL.md`; DSH does not read it.'
    )
}

$notes = @{
    'grill-me' = @(
        'Thin by design in the source: the skill is a one-line wrapper that hands over to `grilling`.',
        'It is kept as it is; the substance lives in `../grilling`.'
    )
    'grill-with-docs' = @(
        'Thin by design in the source: two lines that call `grilling` and `domain-modeling`, both of',
        'which sit in this section as separate skills.'
    )
    'handoff' = @(
        'Thin by design in the source: the skill describes handing a session over to a file; it does',
        'not depend on a non-vendored document.'
    )
    'implement' = @(
        'Thin by design in the source: a short procedure that hands over to `tdd` and `code-review`,',
        'both of which sit in this section.'
    )
    'implement-spec' = @(
        'The parallel alternative to `implement`: it drives implementer sub-agents over the ticket',
        'graph and lands them on one integration branch. It needs a ticket tracker the project has',
        'already settled, so it is user-invoked and never fires on its own.'
    )
    'research' = @(
        'Short by design in the source: the skill is a three-step brief for a background agent, not a',
        'pointer to a non-vendored document.'
    )
    'retro' = @(
        'Reads the session, not the code: every suggestion is about the agent environment. A',
        'mechanical rule violation is turned into a check (linter rule, hook, CI job) rather than',
        'into prose, which is what keeps a project standard from rotting into advice.'
    )
    'setup-matt-pocock-skills' = @(
        'A one-off setup skill: it prepares a repository for the upstream process and writes',
        '`AGENTS.md`, not `CLAUDE.md`. It is not part of day-to-day work, and a project that already',
        'has its own `.dsh/AGENTS.md` does not need it.'
    )
    'wait-what' = @(
        'Thin by design in the source: one sentence. It reads the project''s own `GLOSSARY.md` (and',
        '`GLOSSARY-MAP.md` when there is more than one), not a file from the source repository.'
    )
}

# ---------------------------------------------------------------- vendor
$entries = @($plugin.skills | ForEach-Object { $_ -replace '^\./', '' })
if ($entries.Count -eq 0) { throw "plugin.json lists no skills" }
$vendored = @()
$manifestSkills = @()

foreach ($rel in $entries) {
    $srcDir = Join-Path $sourceRoot ($rel -replace '/', '\')
    if (-not (Test-Path -LiteralPath $srcDir)) { throw "skill directory missing in the source: $rel" }
    $name = Split-Path -Leaf $srcDir
    $dest = Join-Path $skillsRoot $name

    if ($WhatIfOnly) {
        Write-Host ("would vendor {0} -> shared/skills/{1}" -f $rel, $name)
        continue
    }

    # Copy the folder as it is in the source. SOURCE.md is ours, not the source's: it is written
    # below, after the copy, from the files that actually landed.
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
    Copy-Item -LiteralPath $srcDir -Destination $dest -Recurse -Force
    $vendored += $name

    $hashes = [ordered]@{}
    $files = @()
    foreach ($file in (Get-ChildItem -Recurse -File -LiteralPath $dest)) {
        $relFile = $file.FullName.Substring($dest.Length + 1).Replace('\', '/')
        $hashes[$relFile] = (Get-FileHash -Algorithm SHA256 -LiteralPath $file.FullName).Hash.ToLowerInvariant()
        $files += [pscustomobject]@{ Rel = $relFile; Bytes = $file.Length }
    }

    $manifestSkills += [ordered]@{
        name   = $name
        source = $rel
        sha256 = $hashes
    }

    # SKILL.md first, then the rest alphabetically, then the provider companion last.
    $ordered = @($files | Where-Object { $_.Rel -eq 'SKILL.md' })
    $ordered += @($files | Where-Object { $_.Rel -ne 'SKILL.md' -and $_.Rel -notlike 'agents/*' } | Sort-Object Rel)
    $ordered += @($files | Where-Object { $_.Rel -like 'agents/*' } | Sort-Object Rel)

    $dev = if ($deviations.ContainsKey($name)) { $deviations[$name] } else { $defaultDeviation }
    $out = New-Object System.Collections.Generic.List[string]
    $out.Add("# Skill source: $name")
    $out.Add('')
    $out.Add('- **Repository:** [mattpocock/skills](https://github.com/mattpocock/skills)')
    $out.Add(('- **Path in the repository:** `{0}`' -f $rel))
    $out.Add(('- **Branch:** `main`, tag `{0}`, commit `{1}` ({2})' -f $Tag, $Commit, $CommitDate))
    $out.Add(('- **Version:** `{0}` in `package.json` and `.claude-plugin/plugin.json` at that' -f $plugin.version))
    $out.Add('  commit. The tag points at this commit, so the pin is a release rather than a point')
    $out.Add('  past one.')
    $out.Add(('- **Retrieved:** {0}' -f $Retrieved))
    $out.Add('- **Licence:** MIT (the `LICENSE` file in the repository root)')
    $out.Add('- **Retrieval method:** folder copied from the release tarball, without `.git`')
    $out.Add('- **Integrity:** per-file SHA-256 of the whole set is in `../SOURCES.json`;')
    $out.Add('  `../verify-set.cmd` re-checks it')
    $out.Add('')
    $out.Add('## Files')
    $out.Add('')
    $out.Add('| File | Bytes |')
    $out.Add('|---|---|')
    foreach ($file in $ordered) { $out.Add(('| `{0}` | {1} |' -f $file.Rel, $file.Bytes)) }
    $out.Add('')
    $out.Add('## Deviations')
    $out.Add('')
    foreach ($line in $dev) { $out.Add($line) }
    if ($notes.ContainsKey($name)) {
        $out.Add('')
        $out.Add('## Notes')
        $out.Add('')
        foreach ($line in $notes[$name]) { $out.Add($line) }
    }
    $out.Add('')
    $out.Add('Local copy, no auto-update: refresh by hand when the source changes.')
    $out.Add('')

    $text = ($out -join "`n")
    [System.IO.File]::WriteAllText((Join-Path $dest 'SOURCE.md'), $text, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host ("vendored {0,-32} files: {1}" -f $name, $files.Count)
}

if ($WhatIfOnly) { return }

# ---------------------------------------------------------------- stale skills
$stale = @(Get-ChildItem -LiteralPath $skillsRoot -Directory | Where-Object {
    $vendored -notcontains $_.Name -and $keep -notcontains $_.Name
})
foreach ($dir in $stale) {
    Write-Host ("removing skill no longer in the release: {0}" -f $dir.Name)
    Remove-Item -LiteralPath $dir.FullName -Recurse -Force
}

# ---------------------------------------------------------------- manifest
$manifest = [ordered]@{
    repository   = 'mattpocock/skills'
    ref          = 'main'
    pinnedRelease = $Tag
    commit       = $Commit
    commitDate   = $CommitDate
    plugin       = $plugin.name
    version      = $plugin.version
    license      = 'MIT'
    fetchedAt    = $Retrieved
    pinNote      = ('The pin is the release tag {0}, not the head of main: "ref" stays main only so that verify-set.ps1 -CheckUpstream reports how far main has moved past the release. Commit, version and the sha256 map below are what the files are checked against.' -f $Tag)
    sourceOfTruth = 'the list of skills is taken from the upstream .claude-plugin/plugin.json'
    installedVia  = 'manual copying of skill folders from the release tarball (without .git and without npx skills)'
    provenance    = 'a SOURCE.md sits next to every skill in this set; it records the same repository, path, commit, date and licence, and points back at this manifest for the hashes'
    skills       = $manifestSkills
    notInstalled = @(
        [ordered]@{
            name   = 'skills/in-progress/*'
            source = 'skills/in-progress'
            reason = 'beta channel, published on purpose but not in the plugin; the set is 7 skills and changes with every release'
        }
        [ordered]@{
            name   = 'skills/misc/*'
            source = 'skills/misc'
            reason = 'frozen and unmaintained upstream: git-guardrails-claude-code (Claude Code hooks), migrate-to-shoehorn (TS), scaffold-exercises, setup-pre-commit'
        }
        [ordered]@{
            name   = 'skills/deprecated/*'
            source = 'skills/deprecated'
            reason = 'empty: a retired skill is deleted upstream, and the changeset names whatever replaced it'
        }
        [ordered]@{
            name   = 'docs/*'
            source = 'docs'
            reason = 'one human-facing page per skill; it restates SKILL.md, which would break "one meaning, one place"'
        }
        [ordered]@{
            name   = '.agents/*'
            source = '.agents'
            reason = 'the source repository''s own instructions: invocation contract, docs style, install block, ADRs. The parts this base needs are restated in shared/principles/skills.md, not copied'
        }
        [ordered]@{
            name   = 'resolving-merge-conflicts'
            source = 'skills/engineering/resolving-merge-conflicts'
            reason = 'removed upstream in 1.3.0; it was vendored here until this refresh and nothing replaces it'
        }
    )
}

$json = $manifest | ConvertTo-Json -Depth 8
[System.IO.File]::WriteAllText((Join-Path $skillsRoot 'SOURCES.json'), ($json -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding($false)))

""
"vendored skills: {0} (removed as stale: {1})" -f $vendored.Count, $stale.Count
"manifest written: shared/skills/SOURCES.json"
