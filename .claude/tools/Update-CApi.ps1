<#
.SYNOPSIS
    Rebuilds .claude\tools\Check-Repo.c-api, the C_X.Y functions the Retail client has, for the Check-Repo `c-api`
    rule, from the local wow-ui-source clones.

.DESCRIPTION
    A C_X.Y function Blizzard removes errors in game ("attempt to call a nil value") wherever the addon still calls
    it, and the `removed-api` and `deprecated-api` rules see bare globals only (docs/work/2026-12-07-blizzard-api-lint).
    The live clone says what Retail has: every function its API documentation lists under a C_ namespace, plus every
    C_X.Y its own code names outside the deprecation files (the documentation leaves out some that exist, such as
    C_PetJournal.GetPetInfoBySpeciesID). A name only a deprecation file defines is not counted: it is nil with the
    loadDeprecationFallbacks CVar off.

    The PTR clone is read too while its build is newer than live's: a live name it lacks is written with
    "live-only", which the rule reports as a warning. An older PTR clone (between patch cycles) is skipped and named
    in the header.

    Only the namespaces the addon reads are written (any C_X. in an own Lua file outside Libs\), which keeps the list
    short; the rule reports a read from a namespace the list lacks, so a new namespace needs a run of this script.

    The list is committed, so the rule runs offline. Run this after the kit's Update-UiSource.ps1 on a patch day,
    with Update-DeprecatedApi.ps1, and commit the diff; a run on unchanged clones writes the same bytes. The clones
    are untrusted data: they are only read.

.PARAMETER UiSource
    The folder holding the clones. Default: ..\wow-ui-source next to the main checkout.

.EXAMPLE
    & "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\Update-UiSource.ps1" -Branch live, ptr
    & ".claude\tools\Update-CApi.ps1"
#>
[CmdletBinding()]
param(
    [string]$UiSource
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'KitPath.ps1')
. (Join-Path $KitTools 'DeprecatedApi.ps1')
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent   # .claude\tools -> repo root (this checkout or worktree)
if ($UiSource) {
    $UiSource = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($UiSource)
}
else {
    $main = $repo
    try {
        # a worktree lives elsewhere; the main checkout is the parent of the shared .git folder
        $common = git -C $repo rev-parse --path-format=absolute --git-common-dir
        if ($LASTEXITCODE -eq 0 -and $common) { $main = Split-Path ($common.Trim() -replace '/', '\') -Parent }
    } catch { }
    $UiSource = Join-Path (Split-Path $main -Parent) 'wow-ui-source'
}
$out = Join-Path $PSScriptRoot 'Check-Repo.c-api'
$cName = [regex]::new('\bC_[A-Za-z0-9_]+\.[A-Za-z_][A-Za-z0-9_]*', 'Compiled')

# The C_X.Y functions one clone has: documented under a namespace, or named by its own code outside deprecation files
function Read-CloneCApi([string]$ClonePath) {
    $names = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $addOns = Join-Path $ClonePath 'Interface\AddOns'
    $paths = [IO.Directory]::GetFiles((Join-Path $ClonePath 'Interface'), '*.lua', 'AllDirectories')
    [Array]::Sort($paths, [StringComparer]::Ordinal)
    foreach ($path in $paths) {
        $text = [IO.File]::ReadAllText($path)
        if (Test-DeprecationFile $path $text $addOns) { continue }
        if ($path -like '*\Blizzard_APIDocumentationGenerated\*') {
            $ns = [regex]::Match($text, '(?m)^\s*Namespace\s*=\s*"(C_[A-Za-z0-9_]+)"')
            if ($ns.Success) {
                foreach ($dm in [regex]::Matches($text, 'Name = "([A-Za-z_]\w*)",\s*\r?\n\s*Type = "Function"')) {
                    [void]$names.Add($ns.Groups[1].Value + '.' + $dm.Groups[1].Value)
                }
            }
            continue
        }
        foreach ($m in $cName.Matches($text)) { [void]$names.Add($m.Value) }
    }
    , $names
}

function Get-Build([string]$Version) {
    $m = [regex]::Match("$Version", '\((\d+)\)')
    if ($m.Success) { [int]$m.Groups[1].Value } else { 0 }
}

# --- The namespaces the addon reads -------------------------------------------------------------------------------
$namespaces = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
$skipDirs = @('Libs', '.claude', '.git', 'docs', 'raw', '_Packaging', '.vscode', 'wiki')
$own = @(Get-ChildItem -LiteralPath $repo -Directory | Where-Object { $skipDirs -notcontains $_.Name } |
    Get-ChildItem -Recurse -File -Filter '*.lua') + @(Get-ChildItem -LiteralPath $repo -File -Filter '*.lua')
foreach ($file in $own) {
    foreach ($m in $cName.Matches([IO.File]::ReadAllText($file.FullName))) { [void]$namespaces.Add($m.Value.Split('.')[0]) }
}

# --- The clones -------------------------------------------------------------------------------------------------
$livePath = Join-Path $UiSource 'live'
if (-not (Test-Path -LiteralPath (Join-Path $livePath 'Interface\AddOns'))) {
    throw "No wow-ui-source clone 'live' in $UiSource; run `"$KitTools\Update-UiSource.ps1`" -Branch live"
}
$liveVersion = Get-CloneVersion $livePath
$live = Read-CloneCApi $livePath
$ptrPath = Join-Path $UiSource 'ptr'
$ptr = $null
$ptrNote = 'not read: no clone'
if (Test-Path -LiteralPath (Join-Path $ptrPath 'Interface\AddOns')) {
    $ptrVersion = Get-CloneVersion $ptrPath
    if ((Get-Build $ptrVersion) -gt (Get-Build $liveVersion)) {
        $ptr = Read-CloneCApi $ptrPath
        $ptrNote = $ptrVersion
    }
    else { $ptrNote = "$ptrVersion, not read: not newer than live" }
}

# --- Write the list ---------------------------------------------------------------------------------------------
$names = [string[]]@($live | Where-Object { $namespaces.Contains($_.Split('.')[0]) })
[Array]::Sort($names, [StringComparer]::Ordinal)
$nsList = [string[]]@($namespaces)
[Array]::Sort($nsList, [StringComparer]::Ordinal)
$lines = [Collections.Generic.List[string]]::new()
$lines.Add('# The C_X.Y functions the Retail client has, for the Check-Repo.ps1 `c-api` rule. Generated by')
$lines.Add('# .claude/tools/Update-CApi.ps1: do not edit by hand, regenerate after Krowi_ClaudeKit/tools/Update-UiSource.ps1 on')
$lines.Add('# a patch day and commit the diff. One "<name>" per line, or "<name> live-only" when the newer PTR lacks it, sorted')
$lines.Add('# ordinally; only the namespaces the addon reads. What the live clone documents, plus what its own code names outside')
$lines.Add('# the deprecation files.')
$lines.Add('#')
$lines.Add("# Clients: live $liveVersion, ptr $ptrNote")
$lines.Add('# Namespaces: ' + ($nsList -join ' '))
$lines.Add('')
foreach ($name in $names) {
    if ($ptr -and -not $ptr.Contains($name)) { $lines.Add("$name live-only") } else { $lines.Add($name) }
}
[IO.File]::WriteAllText($out, ($lines -join "`r`n"), [Text.UTF8Encoding]::new($false))
"Check-Repo.c-api: $($names.Count) names in $($nsList.Count) namespaces; live $liveVersion, ptr $ptrNote"