<#
.SYNOPSIS
    Lists the scenario suites a branch's changes can reach, in game per client, the matrix steps, and what it leaves to
    the session, each with its reason (docs/work/2026-12-12-affected-suites; its plan.md holds the spec).

.DESCRIPTION
    Run it when the code is done. It reads the diff from the merge base of -Base and HEAD to the working tree
    (committed, uncommitted and untracked files), measures which functions each headless suite runs on each client
    (every suite of the tree's run-tests.lua under .claude/tools/headless/coverage.lua, about 2 minutes, kept in
    %TEMP%\KrowiAF-coverage until the code changes), and places each changed path by the first rule that matches:
      1 selects nothing in game   docs, raw, _Packaging, .md, .claude (the headless models also: every headless suite),
                                  and a file whose every changed line is a comment or blank (or whose stripped bytecode
                                  is unchanged)
      2 data                      DataAddons: no in-game suite; the data pipeline and snapshots prove it
      3 locales                   Localization: help
      4 the shared load           Tests/ files that are no suite's own, the .toc, a Files.xml, Libs, a deleted or
                                  renamed Lua file's old path, a Lua file that does not compile: for the session
      5 a suite's own file        Tests/<Suite>.lua: that suite
      6 Lua code                  each changed line's innermost function: the suites that ran it; a top-level line:
                                  every suite that loads the file. Code that every suite loading the file also runs (its
                                  top level, what every boot calls), in 6 suite runs or more, is the shared load: for
                                  the session
      7 XML                       the suites that run a function of a Lua file in its folder
      8 anything else             for the session
    On top of rules 6 to 8, Get-AffectedSuites.reach adds the suites whose game-only steps reach a path.
    What no in-game suite reaches is listed for the session, which decides and records "decided: <suites or none>,
    because <reason>" in its plan.md (Krowi, 2026-12-12). A client no suite reaches runs nothing there.

    The matrix: every step for Features.lua, Slots.lua or a file directly under Features/; all-on, all-off and
    <X>-alone for a changed feature X (a folder under Features/, or a plugin part Plugins/<P>/<X>.lua) on each client
    whose measurement ran X; no matrix otherwise. Its suites: that client's in-game suites plus features.

.PARAMETER Base
    The branch the diff is taken against, from its merge base with HEAD. Default main, used as it is.

.PARAMETER Root
    The checkout to read and measure. Default: the checkout of the current folder.

.PARAMETER Exclude
    Git-style globs relative to the root (** any depth, * within a folder) of paths to leave out of the diff; a rename
    is left out when either path matches.

.PARAMETER Measurement
    For the tests: a folder of <suite>.<Retail|Classic>.txt measurements to use instead of measuring.

.PARAMETER ReachFile
    For the tests: another .reach file than the one beside this tool.

.PARAMETER Json
    Prints the result as JSON instead of text.

.EXAMPLE
    & ".claude\tools\Get-AffectedSuites.ps1"
    & ".claude\tools\Get-AffectedSuites.ps1" -Root <merge worktree> -Base <first parent> -Exclude 'Tests/**', '.claude/**'
#>
[CmdletBinding()]
param(
    [string]$Base = 'main',
    [string]$Root,
    [string[]]$Exclude = @(),
    [string]$Measurement,
    [string]$ReachFile,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'KitPath.ps1')
$clients = @('Retail', 'Classic')
$clientName = @{ Retail = 'Retail'; Classic = 'Mists' }

function Stop-WithError([string]$message) {
    [Console]::Error.WriteLine("Get-AffectedSuites: $message")
    exit 2
}

# --- Input ---------------------------------------------------------------------------------------------------------
if (-not $Root) { $Root = (Get-Location).Path }
$top = git -C $Root rev-parse --show-toplevel 2>$null
if ($LASTEXITCODE -ne 0 -or -not $top) { Stop-WithError "-Root '$Root' is no git checkout." }
$Root = ($top.Trim() -replace '/', '\')
if (-not (Test-Path -LiteralPath (Join-Path $Root 'Tests\Files.xml'))) { Stop-WithError "-Root '$Root' has no Tests/Files.xml." }
$null = git -C $Root rev-parse --verify --quiet "$Base^{commit}" 2>$null
if ($LASTEXITCODE -ne 0) { Stop-WithError "-Base '$Base' does not resolve to a commit in $Root." }
$mergeBase = git -C $Root merge-base $Base HEAD 2>$null
if ($LASTEXITCODE -ne 0 -or -not $mergeBase) { Stop-WithError "-Base '$Base' has no merge base with HEAD." }
$mergeBase = $mergeBase.Trim()

function ConvertTo-GlobRegex([string]$glob) {
    $sb = [System.Text.StringBuilder]::new('^')
    $i = 0
    while ($i -lt $glob.Length) {
        $c = $glob[$i]
        if ($c -eq '*' -and $i + 1 -lt $glob.Length -and $glob[$i + 1] -eq '*') {
            if ($i + 2 -lt $glob.Length -and $glob[$i + 2] -eq '/') { [void]$sb.Append('(?:.*/)?'); $i += 3 }
            else { [void]$sb.Append('.*'); $i += 2 }
            continue
        }
        if ($c -eq '*') { [void]$sb.Append('[^/]*') }
        elseif ($c -eq '?') { [void]$sb.Append('[^/]') }
        else { [void]$sb.Append([regex]::Escape([string]$c)) }
        $i++
    }
    [void]$sb.Append('$')
    [regex]::new($sb.ToString(), 'IgnoreCase')
}
function Test-Glob([string]$path, $regexes) {
    foreach ($r in $regexes) { if ($r.IsMatch($path)) { return $true } }
    $false
}

if (-not $ReachFile) { $ReachFile = Join-Path $PSScriptRoot 'Get-AffectedSuites.reach' }
if (-not (Test-Path -LiteralPath $ReachFile)) { Stop-WithError "the reach file '$ReachFile' is missing." }
$reach = @()
$lineNo = 0
foreach ($line in [IO.File]::ReadAllLines($ReachFile)) {
    $lineNo++
    $body = ($line -replace '#.*$', '').Trim()
    if (-not $body) { continue }
    $m = [regex]::Match($body, '^([a-z]+)\s+(\S+)(?:\s+(Retail|Mists))?$')
    if (-not $m.Success) { Stop-WithError "$ReachFile line ${lineNo}: '$line' is not '<suite> <glob> [Retail|Mists]  # reason'." }
    $reason = if ($line -match '#\s*(.*)$') { $Matches[1].Trim() } else { '' }
    $only = switch ($m.Groups[3].Value) { 'Retail' { @('Retail') } 'Mists' { @('Classic') } default { $clients } }
    $reach += [pscustomobject]@{ Suite = $m.Groups[1].Value; Glob = $m.Groups[2].Value; Clients = $only; Reason = $reason
        Regex = if ($m.Groups[2].Value -eq '-') { $null } else { ConvertTo-GlobRegex $m.Groups[2].Value } }
}

# --- The suites ----------------------------------------------------------------------------------------------------
$runner = Join-Path $Root '.claude\tools\headless\run-tests.lua'
$headlessSuites = @([regex]::Matches([IO.File]::ReadAllText($runner), '(?m)^suites\.(\w+) = function') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
$suiteOfFile = @{}
$fileOfSuite = @{}
foreach ($m in [regex]::Matches([IO.File]::ReadAllText((Join-Path $Root 'Tests\Files.xml')), 'file="([^"]+)"')) {
    $file = 'Tests/' + $m.Groups[1].Value
    $full = Join-Path $Root ($file -replace '/', '\')
    if (-not (Test-Path -LiteralPath $full)) { continue }
    $s = [regex]::Match([IO.File]::ReadAllText($full), 'addon\.Tests\.Suites\.(\w+)\s*=')
    if ($s.Success) { $suiteOfFile[$file] = $s.Groups[1].Value; $fileOfSuite[$s.Groups[1].Value] = $file }
}
$probes = @()
$testsLua = Join-Path $Root 'Tests\Tests.lua'
if (Test-Path -LiteralPath $testsLua) {
    $p = [regex]::Match([IO.File]::ReadAllText($testsLua), 'tests\.Probes\s*=\s*\{([^}]*)\}')
    if ($p.Success) { $probes = @([regex]::Matches($p.Groups[1].Value, '(\w+)\s*=\s*true') | ForEach-Object { $_.Groups[1].Value }) }
}
$inGameSuites = @($fileOfSuite.Keys | Where-Object { $probes -notcontains $_ } | Sort-Object)
$headlessOnly = @($headlessSuites | Where-Object { -not $fileOfSuite.ContainsKey($_) })

# --- The diff ------------------------------------------------------------------------------------------------------
$excludeRegex = @($Exclude | Where-Object { $_ } | ForEach-Object { ConvertTo-GlobRegex ($_ -replace '\\', '/') })
$changes = [System.Collections.Generic.List[object]]::new()
$raw = (git -C $Root -c core.quotepath=off diff --name-status -M -z $mergeBase) -join "`n"
$fields = @($raw -split "`0" | ForEach-Object { $_.Trim("`n") } | Where-Object { $_ -ne '' })
$i = 0
while ($i -lt $fields.Count) {
    $status = $fields[$i]
    if ($status -match '^[RC]') { $changes.Add([pscustomobject]@{ Status = 'R'; OldPath = $fields[$i + 1]; Path = $fields[$i + 2] }); $i += 3 }
    else { $changes.Add([pscustomobject]@{ Status = $status.Substring(0, 1); OldPath = $null; Path = $fields[$i + 1] }); $i += 2 }
}
foreach ($path in @((git -C $Root -c core.quotepath=off ls-files --others --exclude-standard -z) -join "`n" -split "`0" | ForEach-Object { $_.Trim("`n") } | Where-Object { $_ })) {
    $changes.Add([pscustomobject]@{ Status = 'A'; OldPath = $null; Path = $path; Untracked = $true })
}
$changes = @($changes | Where-Object { -not ((Test-Glob $_.Path $excludeRegex) -or ($_.OldPath -and (Test-Glob $_.OldPath $excludeRegex))) })
$binary = @{}
foreach ($line in @(git -C $Root -c core.quotepath=off diff --numstat -M $mergeBase)) {
    if ($line -match '^-\t-\t(.+)$') { $binary[($Matches[1] -replace '^.*=> ', '' -replace '[{}]', '')] = $true }
}

$result = [ordered]@{
    Base = $Base; MergeBase = $mergeBase; Root = $Root; Changes = $changes.Count
    InGame = [ordered]@{ Retail = [ordered]@{}; Classic = [ordered]@{} }
    Matrix = [ordered]@{ Retail = $null; Classic = $null }
    Headless = [ordered]@{}
    Session = [System.Collections.Generic.List[object]]::new()
    Nothing = [System.Collections.Generic.List[object]]::new()
    Notes = [System.Collections.Generic.List[string]]::new()
    Why = [ordered]@{ Retail = ''; Classic = '' }
    MatrixWhy = [ordered]@{ Retail = ''; Classic = '' }
}
function Add-InGame([string]$client, [string]$suite, [string]$reason) {
    $map = $result.InGame[$client]
    if (-not $map.Contains($suite)) { $map[$suite] = [System.Collections.Generic.List[string]]::new() }
    if (-not $map[$suite].Contains($reason)) { $map[$suite].Add($reason) }
}
function Add-Headless([string]$suite, [string]$client) {
    if (-not $result.Headless.Contains($suite)) { $result.Headless[$suite] = [System.Collections.Generic.List[string]]::new() }
    if ($client -and -not $result.Headless[$suite].Contains($clientName[$client])) { $result.Headless[$suite].Add($clientName[$client]) }
}
function Add-Session([string]$path, [string]$what, [string]$why) { $result.Session.Add([pscustomobject]@{ Path = $path; What = $what; Why = $why }) }
function Add-Nothing([string]$path, [string]$why) { $result.Nothing.Add([pscustomobject]@{ Path = $path; Why = $why }) }

$output = {
    if ($Json) { $result | ConvertTo-Json -Depth 6; return }
    $lines = [System.Collections.Generic.List[string]]::new()
    if ($result.Changes -eq 0) { $lines.Add("no changes against $Base ($($mergeBase.Substring(0, 8)))") }
    foreach ($c in $clients) {
        $lines.Add("In game, $($clientName[$c]):")
        $suites = @($result.InGame[$c].Keys)
        if ($suites.Count -eq 0) { $lines.Add("  nothing to run ($(if ($result.Why[$c]) { $result.Why[$c] } else { 'no suite reaches the change here' }))") }
        else {
            foreach ($s in $suites) { $lines.Add("  ${s}: $($result.InGame[$c][$s] -join '; ')") }
            $lines.Add("  & `".claude\tools\Run-GameTests.ps1`" $($suites -join ', ')$(if ($c -eq 'Classic') { ' -Client Classic' })")
        }
    }
    foreach ($c in $clients) {
        $lines.Add("Matrix, $($clientName[$c]):")
        $mx = $result.Matrix[$c]
        if (-not $mx) { $lines.Add("  no matrix ($(if ($result.MatrixWhy[$c]) { $result.MatrixWhy[$c] } else { 'no feature, registry or slots change' }))") }
        else {
            $lines.Add("  steps: $($mx.Steps -join ', ') ($($mx.Why))")
            $lines.Add("  suites: $($mx.Suites -join ', '), plus what the session decides")
            $lines.Add("  & `".claude\tools\Run-GameTests.ps1`" -Matrix -Steps $($mx.Steps -join ', ') -Suites $($mx.Suites -join ', ')$(if ($c -eq 'Classic') { ' -Client Classic' })")
        }
    }
    $lines.Add('Headless:')
    if ($result.Headless.Count -eq 0) { $lines.Add('  none') } else { foreach ($s in $result.Headless.Keys) { $lines.Add("  ${s}$(if ($result.Headless[$s].Count) { " ($($result.Headless[$s] -join ', '))" })") } }
    $lines.Add('For the session to decide (record "decided: <suites or none>, because <reason>" in plan.md):')
    if ($result.Session.Count -eq 0) { $lines.Add('  none') } else { foreach ($s in $result.Session) { $lines.Add("  $($s.Path)$(if ($s.What) { " $($s.What)" }): $($s.Why)") } }
    $lines.Add('Selects nothing:')
    if ($result.Nothing.Count -eq 0) { $lines.Add('  none') } else { foreach ($n in $result.Nothing) { $lines.Add("  $($n.Path): $($n.Why)") } }
    foreach ($n in $result.Notes) { $lines.Add("note: $n") }
    $lines
}

if ($changes.Count -eq 0) {
    foreach ($c in $clients) { $result.Why[$c] = 'no changes'; $result.MatrixWhy[$c] = 'no changes' }
    & $output
    exit 0
}

# --- Lua helpers ---------------------------------------------------------------------------------------------------
$scratch = Join-Path ([IO.Path]::GetTempPath()) ("KrowiAF-affected-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $scratch | Out-Null
# The old side of a file, byte for byte (PowerShell's native-output decoding would re-encode non-ASCII text), to a file
function Save-OldFile([string]$path, [string]$target) {
    $psi = [Diagnostics.ProcessStartInfo]::new('git')
    foreach ($a in @('-C', $Root, '-c', 'core.quotepath=off', 'show', "${mergeBase}:$path")) { $psi.ArgumentList.Add($a) }
    $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $proc = [Diagnostics.Process]::Start($psi)
    $proc.StandardError.ReadToEndAsync() | Out-Null
    $out = [IO.File]::Create($target)
    try { $proc.StandardOutput.BaseStream.CopyTo($out) } finally { $out.Dispose() }
    $proc.WaitForExit()
    $proc.ExitCode -eq 0
}
function Test-Compiles([string]$file) {
    & $KitLuac -p $file 2>$null | Out-Null
    $LASTEXITCODE -eq 0
}
function Get-Bytecode([string]$file) {
    $out = Join-Path $scratch ([guid]::NewGuid().ToString('N') + '.luac')
    & $KitLuac -s -o $out $file 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { return $null }
    [IO.File]::ReadAllBytes($out)
}
function Get-Functions([string]$file) {
    # luac -l prints "main <file:0,0>" and "function <file:12,40>" per prototype
    $list = [System.Collections.Generic.List[object]]::new()
    foreach ($line in @(& $KitLuac -p -l $file 2>$null)) {
        $m = [regex]::Match($line, '^(main|function) <.*:(\d+),(\d+)>')
        if ($m.Success -and $m.Groups[1].Value -eq 'function') { $list.Add([pscustomobject]@{ First = [int]$m.Groups[2].Value; Last = [int]$m.Groups[3].Value }) }
    }
    $list
}
function Get-Hunks([object]$change) {
    $paths = @(if ($change.Status -eq 'R') { $change.OldPath; $change.Path } else { $change.Path })
    $diff = @(git -C $Root -c core.quotepath=off diff -U0 -M $mergeBase -- $paths)
    $hunks = [System.Collections.Generic.List[object]]::new()
    $h = $null
    foreach ($line in $diff) {
        $m = [regex]::Match($line, '^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@')
        if ($m.Success) {
            $h = [pscustomobject]@{ NewStart = [int]$m.Groups[3].Value; NewCount = if ($m.Groups[4].Success) { [int]$m.Groups[4].Value } else { 1 }
                Added = [System.Collections.Generic.List[string]]::new(); Removed = [System.Collections.Generic.List[string]]::new() }
            $hunks.Add($h)
            continue
        }
        if (-not $h) { continue }
        if ($line.StartsWith('+') -and -not $line.StartsWith('+++')) { $h.Added.Add($line.Substring(1)) }
        elseif ($line.StartsWith('-') -and -not $line.StartsWith('---')) { $h.Removed.Add($line.Substring(1)) }
    }
    $hunks
}
function Test-CommentLine([string]$line) {
    $t = $line.Trim()
    ($t -eq '') -or $t.StartsWith('--')
}
# The changed places of a Lua file: function keys ("rel:first-last", "rel:0-0" for top level) with the line that put them
function Get-ChangedPlaces([object]$change, [string]$fullPath) {
    $functions = Get-Functions $fullPath
    $places = [ordered]@{}
    $addLine = {
        param([int]$line, [bool]$between)
        $containing = @($functions | Where-Object { if ($between) { $_.First -le $line -and $_.Last -gt $line } else { $_.First -le $line -and $_.Last -ge $line } } | Sort-Object { $_.Last - $_.First })
        if ($containing.Count -eq 0) { $places["$($change.Path):0-0"] = "top level, line $line"; return }
        $inner = $containing[0]
        $places["$($change.Path):$($inner.First)-$($inner.Last)"] = "function at line $($inner.First), changed line $line"
        # a closure whose header or end shares the line with code of the function around it (not the top level)
        if (($line -eq $inner.First -or $line -eq $inner.Last) -and $containing.Count -gt 1) {
            $outer = $containing[1]
            $places["$($change.Path):$($outer.First)-$($outer.Last)"] = "function at line $($outer.First), changed line $line"
        }
    }
    if ($change.Status -eq 'A') {
        $count = @([IO.File]::ReadAllLines($fullPath)).Count
        for ($l = 1; $l -le $count; $l++) { & $addLine $l $false }
        return $places
    }
    foreach ($h in (Get-Hunks $change)) {
        $codeAdded = $false
        for ($k = 0; $k -lt $h.Added.Count; $k++) {
            if (-not (Test-CommentLine $h.Added[$k])) { & $addLine ($h.NewStart + $k) $false; $codeAdded = $true }
        }
        $codeRemoved = @($h.Removed | Where-Object { -not (Test-CommentLine $_) }).Count -gt 0
        if ($codeRemoved -and -not $codeAdded) {
            if ($h.NewCount -eq 0) { & $addLine ([Math]::Max($h.NewStart, 1)) $true } else { & $addLine $h.NewStart $false }
        }
    }
    $places
}

# --- Place each change by rules 1 to 5, and collect the Lua places for rule 6 --------------------------------------
$rule1 = @('docs/**', 'raw/**', '_Packaging/**', '**/*.md', '.claude/**') | ForEach-Object { ConvertTo-GlobRegex $_ }
$luaPlaces = [System.Collections.Generic.List[object]]::new() # Path, Key, What
$otherPaths = [System.Collections.Generic.List[object]]::new() # rule 7 and 8 paths: Path, Kind (xml, other)
$matrixPaths = [System.Collections.Generic.List[string]]::new()
$headlessEvery = $false

foreach ($change in $changes) {
    $path = $change.Path
    $full = Join-Path $Root ($path -replace '/', '\')
    $isLua = $path -like '*.lua'
    if (Test-Glob $path $rule1) {
        if ($path -like '.claude/tools/headless/*') { $headlessEvery = $true }
        Add-Nothing $path 'docs, raw, packaging, Markdown or the harness (rule 1)'
        continue
    }
    if ($change.OldPath) { $matrixPaths.Add($change.OldPath) }
    # rule 1, second half: a file changed on both sides whose every changed line is a comment or blank
    if ($change.Status -eq 'M' -and -not $binary.ContainsKey($path)) {
        $hunks = @(Get-Hunks $change)
        if ($hunks.Count -eq 0) { Add-Nothing $path 'no changed line (rule 1)'; continue }
        if ($isLua -and (Test-Path -LiteralPath $full) -and (Test-Compiles $full)) {
            $oldFile = Join-Path $scratch ([guid]::NewGuid().ToString('N') + '.lua')
            if (Save-OldFile $path $oldFile) {
                $a = Get-Bytecode $oldFile; $b = Get-Bytecode $full
                if ($a -and $b -and [Linq.Enumerable]::SequenceEqual([byte[]]$a, [byte[]]$b)) { Add-Nothing $path 'comments or whitespace only, the same bytecode (rule 1)'; continue }
            }
            $code = @($hunks | Where-Object { @($_.Added + $_.Removed | Where-Object { -not (Test-CommentLine $_) }).Count -gt 0 }).Count
            if ($code -eq 0) { Add-Nothing $path 'comment or blank lines only (rule 1)'; continue }
        }
    }
    $matrixPaths.Add($path)
    if ($path -like 'DataAddons/*') {
        Add-Nothing $path 'data: the data pipeline and snapshots prove it (rule 2)'
        Add-Headless 'data pipeline and snapshots (Check-Repo.ps1)' $null
        continue
    }
    if ($path -like 'Localization/*') {
        foreach ($c in $clients) { if ($inGameSuites -contains 'help') { Add-InGame $c 'help' "locale file $path (rule 3)" } }
        if ($inGameSuites -notcontains 'help') { $result.Notes.Add("no help suite in this tree for $path") } else { Add-Headless 'help' $null }
        continue
    }
    $why4 = $null
    if ($change.Status -eq 'R' -and $change.OldPath -like '*.lua') { $why4 = "renamed from $($change.OldPath)" }
    if ($change.Status -eq 'D' -and $isLua) { $why4 = 'deleted Lua file' }
    elseif ($path -like 'Tests/*' -and -not ($suiteOfFile.ContainsKey($path) -and $probes -notcontains $suiteOfFile[$path])) { $why4 = 'test runner or a probe, no suite of its own' }
    elseif ($path -like '*.toc' -and $path -notlike '*/*') { $why4 = 'the .toc' }
    elseif ($path -like '*Files.xml') { $why4 = 'a Files.xml: the load order' }
    elseif ($path -like 'Libs/*' -or $path -eq 'Libs') { $why4 = 'an embedded library' }
    elseif ($isLua -and $change.Status -ne 'D' -and (Test-Path -LiteralPath $full) -and -not (Test-Compiles $full)) { $why4 = 'does not compile' }
    if ($why4) {
        Add-Session $path '' "$why4 (rule 4, the shared load)"
        $headlessEvery = $true
        # a renamed Lua file's new path is still placed as code below (its changed lines)
        if (-not ($change.Status -eq 'R' -and $isLua -and (Test-Path -LiteralPath $full) -and (Test-Compiles $full))) { continue }
    }
    if ($suiteOfFile.ContainsKey($path)) {
        foreach ($c in $clients) { Add-InGame $c $suiteOfFile[$path] "its own file $path (rule 5)" }
        Add-Headless $suiteOfFile[$path] $null
        continue
    }
    if ($change.Status -eq 'D') { $otherPaths.Add([pscustomobject]@{ Path = $path; Kind = if ($path -like '*.xml') { 'xml' } else { 'other' } }); continue }
    if ($isLua) {
        $places = Get-ChangedPlaces $change $full
        foreach ($key in $places.Keys) { $luaPlaces.Add([pscustomobject]@{ Path = $path; Key = $key; What = $places[$key] }) }
        if ($places.Count -eq 0 -and $change.Status -ne 'R') { Add-Nothing $path 'no code line changed (rule 1)' }
        continue
    }
    if ($path -like '*.xml') { $otherPaths.Add([pscustomobject]@{ Path = $path; Kind = 'xml' }); continue }
    $otherPaths.Add([pscustomobject]@{ Path = $path; Kind = 'other' })
}

# --- The measurement -----------------------------------------------------------------------------------------------
$coverage = @{}  # client -> suite -> HashSet of "rel:first-last"
$incomplete = @{ Retail = @(); Classic = @() }
$needMeasure = ($luaPlaces.Count + $otherPaths.Count) -gt 0 -or @($matrixPaths | Where-Object { $_ -like 'Features/*' -or $_ -like 'Plugins/*' }).Count -gt 0
function Read-Measurement([string]$dir) {
    foreach ($c in $clients) {
        $coverage[$c] = @{}
        foreach ($s in $headlessSuites) {
            $file = Join-Path $dir "$s.$c.txt"
            $set = [System.Collections.Generic.HashSet[string]]::new()
            if (-not (Test-Path -LiteralPath $file)) { $incomplete[$c] += $s; $coverage[$c][$s] = $set; continue }
            $lines = [IO.File]::ReadAllLines($file)
            if ($lines.Count -eq 0 -or $lines[0] -like '#status error*') { $incomplete[$c] += $s }
            foreach ($l in $lines) { if ($l -and -not $l.StartsWith('#')) { [void]$set.Add($l) } }
            $coverage[$c][$s] = $set
        }
    }
}
if ($needMeasure) {
    if ($Measurement) { Read-Measurement $Measurement }
    else {
        $wrapper = Join-Path $PSScriptRoot 'headless\coverage.lua'
        $cacheRoot = if ($env:KROWIAF_COVERAGE_CACHE) { $env:KROWIAF_COVERAGE_CACHE } else { Join-Path ([IO.Path]::GetTempPath()) 'KrowiAF-coverage' } # the override is for the tests
        New-Item -ItemType Directory -Force $cacheRoot | Out-Null
        Get-ChildItem -LiteralPath $cacheRoot -Directory | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
        # the key: every top-level entry of HEAD's tree outside rule 1, the headless runner and models, the working tree's
        # changes and untracked files in the same places, the submodule commits and the wrapper itself
        $keep = { param($name) -not ($name -in @('docs', 'raw', '_Packaging', '.claude') -or $name -like '*.md') }
        $parts = [System.Collections.Generic.List[string]]::new()
        foreach ($entry in @(git -C $Root ls-tree HEAD)) { if ($entry -match '\t(.+)$' -and (& $keep $Matches[1])) { $parts.Add($entry) } }
        $parts.Add((git -C $Root rev-parse 'HEAD:.claude/tools/headless' 2>$null))
        $parts.Add(((git -C $Root diff HEAD --binary -- . ':(exclude)docs' ':(exclude)raw' ':(exclude)_Packaging' ':(exclude).claude' ':(exclude)*.md') -join "`n"))
        $parts.Add(((git -C $Root diff HEAD --binary -- .claude/tools/headless) -join "`n"))
        foreach ($u in @(git -C $Root -c core.quotepath=off ls-files --others --exclude-standard)) {
            if ((& $keep ($u -split '/')[0]) -or $u -like '.claude/tools/headless/*') { $parts.Add($u + ' ' + (git -C $Root hash-object -- $u)) }
        }
        $parts.Add(((git -C $Root submodule status) -join "`n"))
        $parts.Add([Convert]::ToBase64String([IO.File]::ReadAllBytes($wrapper)))
        $sha = [Security.Cryptography.SHA256]::Create()
        $key = ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($parts -join "`n"))) -replace '-', '').Substring(0, 16)
        $kept = Join-Path $cacheRoot $key
        if (Test-Path -LiteralPath (Join-Path $kept 'complete')) { Read-Measurement $kept }
        else {
            $work = "$kept.tmp-$PID"
            New-Item -ItemType Directory -Force $work | Out-Null
            [Console]::Error.WriteLine("Get-AffectedSuites: measuring $($headlessSuites.Count) suites on 2 clients (under a minute)...")
            $queue = [System.Collections.Generic.Queue[object]]::new()
            foreach ($c in $clients) { foreach ($s in $headlessSuites) { $queue.Enqueue(@($s, $c)) } }
            $running = [System.Collections.Generic.List[object]]::new()
            $stopped = $false
            $limit = [Math]::Max(2, [Environment]::ProcessorCount - 1)
            while ($queue.Count -gt 0 -or $running.Count -gt 0) {
                while ($queue.Count -gt 0 -and $running.Count -lt $limit) {
                    $job = $queue.Dequeue()
                    $out = Join-Path $work "$($job[0]).$($job[1]).txt"
                    $psi = [Diagnostics.ProcessStartInfo]::new($KitLua)
                    foreach ($a in @($wrapper, $out, $runner, $Root, $job[0], '-client', $job[1])) { $psi.ArgumentList.Add($a) }
                    $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
                    $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
                    $proc = [Diagnostics.Process]::new(); $proc.StartInfo = $psi
                    [void]$proc.Start(); $proc.BeginOutputReadLine(); $proc.BeginErrorReadLine()
                    $running.Add([pscustomobject]@{ Proc = $proc; Started = Get-Date; Out = $out })
                }
                Start-Sleep -Milliseconds 100
                foreach ($r in @($running)) {
                    if ($r.Proc.HasExited) { [void]$running.Remove($r); continue }
                    if (((Get-Date) - $r.Started).TotalMinutes -ge 5) {
                        try { $r.Proc.Kill($true) } catch {}
                        Remove-Item -LiteralPath $r.Out -ErrorAction SilentlyContinue
                        $stopped = $true
                        [void]$running.Remove($r)
                    }
                }
            }
            Read-Measurement $work
            if (-not $stopped -and $incomplete.Retail.Count -eq 0 -and $incomplete.Classic.Count -eq 0) {
                Set-Content -LiteralPath (Join-Path $work 'complete') -Value (Get-Date -Format o)
                if (Test-Path -LiteralPath $kept) { Remove-Item -LiteralPath $work -Recurse -Force }
                else { try { Rename-Item -LiteralPath $work -NewName (Split-Path $kept -Leaf) } catch { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue } }
            }
            else { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
        }
    }
    foreach ($c in $clients) {
        if ($incomplete[$c].Count -gt 0) { $result.Notes.Add("$($clientName[$c]): measured incomplete (a Lua error or stopped): $($incomplete[$c] -join ', ')") }
    }
}

# --- Rules 6 to 8 --------------------------------------------------------------------------------------------------
function Get-ReachLines([string]$path) { @($reach | Where-Object { $_.Regex -and $_.Regex.IsMatch($path) -and $inGameSuites -contains $_.Suite }) }
foreach ($r in $reach) { if ($inGameSuites -notcontains $r.Suite -and $headlessSuites -notcontains $r.Suite) { $result.Notes.Add("the reach line for '$($r.Suite)' names a suite this tree lacks; skipped") } }

foreach ($place in $luaPlaces) {
    $reachedInGame = $false # by a suite measured whole, or a reach line; a suite measured incomplete does not count
    $topLevel = $place.Key.EndsWith(':0-0')
    # Code that every suite loading the file also runs (its top level, what every boot calls), in at least 6 suite runs,
    # is the shared load: it selects none of them and goes to the session (Krowi, 2026-12-13: "Yes, narrow it")
    $shared = $true; $loaders = 0
    foreach ($c in $clients) {
        foreach ($s in $headlessSuites) {
            if (-not $coverage[$c][$s].Contains("$($place.Path):0-0")) { continue }
            $loaders++
            if (-not $coverage[$c][$s].Contains($place.Key)) { $shared = $false }
        }
    }
    if ($shared -and $loaders -ge 6) {
        foreach ($c in $clients) { foreach ($s in $headlessSuites) { if ($coverage[$c][$s].Contains($place.Key)) { Add-Headless $s $c } } }
        Add-Session $place.Path $place.What "every suite that loads the file runs it ($loaders suite runs): the shared load"
        continue
    }
    foreach ($c in $clients) {
        foreach ($s in $headlessSuites) {
            if (-not $coverage[$c][$s].Contains($place.Key)) { continue }
            Add-Headless $s $c
            if ($inGameSuites -contains $s) {
                Add-InGame $c $s "$($place.Path), $($place.What)$(if ($topLevel) { ' (the suite loads the file)' })"
                $reachedInGame = $true
            }
        }
        foreach ($s in $incomplete[$c]) {
            if ($inGameSuites -contains $s) { Add-InGame $c $s "measured incomplete, so every changed function counts ($($place.Path))" }
        }
    }
    foreach ($line in (Get-ReachLines $place.Path)) {
        foreach ($c in $line.Clients) { Add-InGame $c $line.Suite "game-only step: $($line.Reason) ($($place.Path))" }
        $reachedInGame = $true
    }
    if (-not $reachedInGame) { Add-Session $place.Path $place.What 'no in-game suite runs it (rule 6)' }
}
foreach ($other in $otherPaths) {
    $reached = $false
    if ($other.Kind -eq 'xml') {
        $dir = if ($other.Path.Contains('/')) { $other.Path.Substring(0, $other.Path.LastIndexOf('/') + 1) } else { '' }
        foreach ($c in $clients) {
            foreach ($s in $headlessSuites) {
                $hit = $false
                foreach ($k in $coverage[$c][$s]) { if ($k.StartsWith($dir) -and $k.IndexOf('/', $dir.Length) -lt 0) { $hit = $true; break } }
                if (-not $hit) { continue }
                Add-Headless $s $c
                if ($inGameSuites -contains $s) { Add-InGame $c $s "$($other.Path): XML beside Lua the suite runs (rule 7)"; $reached = $true }
            }
        }
    }
    foreach ($line in (Get-ReachLines $other.Path)) {
        foreach ($c in $line.Clients) { Add-InGame $c $line.Suite "game-only step: $($line.Reason) ($($other.Path))" }
        $reached = $true
    }
    if (-not $reached) { Add-Session $other.Path '' $(if ($other.Kind -eq 'xml') { 'XML no suite reaches (rule 7)' } else { 'no rule places it (rule 8)' }) }
}
if ($headlessEvery) { Add-Headless 'every suite (the Stop hook runs them all)' $null }

# --- The matrix ----------------------------------------------------------------------------------------------------
$features = @{} # name -> has a switch
$featuresDir = Join-Path $Root 'Features'
if (Test-Path -LiteralPath $featuresDir) {
    foreach ($d in Get-ChildItem -LiteralPath $featuresDir -Directory) {
        $hasSwitch = $false
        foreach ($f in Get-ChildItem -LiteralPath $d.FullName -Filter '*.lua' -Recurse) {
            $text = [IO.File]::ReadAllText($f.FullName)
            $reg = [regex]::Match($text, 'addon\.Features\.Register\(\{(.{0,600}?)\}\)', 'Singleline')
            if ($reg.Success -and $reg.Groups[1].Value -match '\bSwitch\s*=') { $hasSwitch = $true }
        }
        $features[$d.Name] = $hasSwitch
    }
}
$every = @($matrixPaths | Where-Object { $_ -in @('Features.lua', 'Slots.lua') -or $_ -match '^Features/[^/]+$' })
$changedFeatures = @($matrixPaths | ForEach-Object {
        if ($_ -match '^Features/([^/]+)/') { $Matches[1] }
        elseif ($_ -match '^Plugins/[^/]+/([^/]+)\.lua$' -and $features.ContainsKey($Matches[1])) { $Matches[1] }
    } | Sort-Object -Unique)
foreach ($c in $clients) {
    $steps = [System.Collections.Generic.List[string]]::new()
    $why = ''
    if ($every.Count -gt 0) {
        $steps.Add('all-on'); $steps.Add('all-off')
        foreach ($f in ($features.Keys | Sort-Object)) { if ($features[$f]) { $steps.Add("$f-alone") } }
        $why = "the registry or the slots changed: $($every -join ', ')"
    }
    elseif ($changedFeatures.Count -gt 0) {
        $whyParts = @()
        foreach ($f in $changedFeatures) {
            $ranHere = $false; $ranAnywhere = $false
            foreach ($cc in $clients) {
                foreach ($s in $headlessSuites) {
                    # a function of the feature, not only its files' load (every boot loads every feature)
                    foreach ($k in $coverage[$cc][$s]) { if ($k.StartsWith("Features/$f/") -and -not $k.EndsWith(':0-0')) { $ranAnywhere = $true; if ($cc -eq $c) { $ranHere = $true }; break } }
                }
            }
            if (-not $features.ContainsKey($f) -or -not $ranAnywhere) {
                # a deleted or new feature: all on and all off on both clients
                if (-not $steps.Contains('all-on')) { $steps.Add('all-on'); $steps.Add('all-off') }
                $whyParts += "$f $(if ($features.ContainsKey($f)) { 'is not measured yet' } else { 'is gone' })"
                continue
            }
            if (-not $ranHere) { continue }
            if (-not $steps.Contains('all-on')) { $steps.Add('all-on'); $steps.Add('all-off') }
            if ($features[$f]) { $steps.Add("$f-alone") }
            $whyParts += "$f changed"
        }
        $why = $whyParts -join '; '
        if ($steps.Count -eq 0) { $result.MatrixWhy[$c] = "no suite here runs $($changedFeatures -join ', ')" }
    }
    if ($steps.Count -gt 0) {
        $suites = @(@($result.InGame[$c].Keys) + 'features' | Where-Object { $inGameSuites -contains $_ } | Sort-Object -Unique)
        $result.Matrix[$c] = [pscustomobject]@{ Steps = @($steps); Suites = $suites; Why = $why }
    }
}

Remove-Item -LiteralPath $scratch -Recurse -Force -ErrorAction SilentlyContinue
& $output
exit 0