<#
.SYNOPSIS
    Counts every KAF saved file on this PC for the format conversion (docs/work/2026-12-07-saved-data-owners, stage 3):
    characters, rows, empty slots, entries of characters the registry does not know (orphans) and broken entries.

.DESCRIPTION
    Finds H:\World of Warcraft\*\WTF\Account\*\SavedVariables\Krowi_AchievementFilter.lua (or takes -Files), copies
    each into a folder under the system temp folder, and runs .claude\tools\headless\convert-files.lua in the kit's
    Lua 5.1.5 on the copies, never on the game's own file. Prints one line per file, labelled by client and account
    folder, and a total. Counts only: no value, name or GUID, so the output may go into a report or a PR.
    A client that runs may rewrite its file at a reload: pass a copy of it through -Files instead. The counts read the
    format before the conversion: a converted file shows its id-keyed entries as broken.

.PARAMETER RoundTrip
    Runs the conversion the game runs (this checkout's Settings/Conversion.lua) on each copy instead, converts it back and
    compares entry by entry: characters, entries skipped, orphans dropped, differences (must be 0) and the time taken.
    Fails when a file has a difference or the conversion raises.

.PARAMETER Files
    The saved files to count instead of every one on the PC: label=path, or a path (labelled by its client folder).

.EXAMPLE
    & ".claude\tools\Test-Conversion.ps1"
#>
param([string[]] $Files, [switch] $RoundTrip)
. "$PSScriptRoot\KitPath.ps1"
$ErrorActionPreference = 'Stop'

function Get-Label([string] $path) {
    if ($path -match '\\(_[a-z_]+_)\\WTF\\Account\\([^\\]+)\\') { return "$($Matches[1])$($Matches[2] -replace '^\d+', '')" }
    return [IO.Path]::GetFileNameWithoutExtension($path)
}

$entries = if ($Files) {
    foreach ($f in $Files) {
        if ($f -match '^([^=]+)=(.+)$') { [pscustomobject]@{ Label = $Matches[1]; Path = $Matches[2] } }
        else { [pscustomobject]@{ Label = Get-Label $f; Path = $f } }
    }
} else {
    Get-ChildItem 'H:\World of Warcraft\*\WTF\Account\*\SavedVariables\Krowi_AchievementFilter.lua' -File |
        ForEach-Object { [pscustomobject]@{ Label = Get-Label $_.FullName; Path = $_.FullName } }
}
if (-not $entries) { throw 'Test-Conversion.ps1: no KAF saved file found' }
# two accounts with the same folder number on one client: the second is (2)
$seenLabels = @{}
foreach ($e in $entries) {
    $n = ++$seenLabels[$e.Label]
    if ($n -gt 1) { $e.Label = "$($e.Label)($n)" }
}

$work = Join-Path ([IO.Path]::GetTempPath()) "kaf-conversion-$PID"
New-Item -ItemType Directory $work -Force | Out-Null
try {
    $i = 0
    $luaArgs = @(foreach ($e in $entries) {
        $i++
        $copy = Join-Path $work "$i.lua"
        Copy-Item -LiteralPath $e.Path $copy
        "$($e.Label)=$copy"
    }) # a list also for one file, so the splat passes it whole
    if ($RoundTrip) {
        $repo = (Resolve-Path "$PSScriptRoot\..\..").Path
        & $KitLua "$PSScriptRoot\headless\convert-files.lua" roundtrip $repo @luaArgs
    } else {
        & $KitLua "$PSScriptRoot\headless\convert-files.lua" count @luaArgs
    }
    if ($LASTEXITCODE -ne 0) { throw "convert-files.lua exited with $LASTEXITCODE" }
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}