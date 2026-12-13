<#
.SYNOPSIS
    Tests Get-AffectedSuites.ps1 (docs/work/2026-12-12-affected-suites): one case per rule of its spec (that work item's
    plan.md), each a change to a small fake addon in a temporary git repo, placed over a fixed fake measurement, and the
    tool's JSON compared with what the spec says. Also checks that every suite Tests/README.md marks game only, or
    with game-only steps, has a line in Get-AffectedSuites.reach, and one case measures for real (the kept measurement).

.DESCRIPTION
    Run by hand and in the PR; not part of Check-Repo.ps1 (it builds git repos). Prints PASS or FAIL per case and
    "All checks passed" at the end; exit code 1 on any failure.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$tool = Join-Path $PSScriptRoot 'Get-AffectedSuites.ps1'
$repoRoot = (git -C $PSScriptRoot rev-parse --show-toplevel).Trim()
$failures = 0
$work = Join-Path ([IO.Path]::GetTempPath()) ("KrowiAF-affected-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$tree = Join-Path $work 'tree'
$measure = Join-Path $work 'measure'
$reachFile = Join-Path $work 'test.reach'

function Write-Text([string]$rel, [string]$text) {
    $full = Join-Path $tree ($rel -replace '/', '\')
    New-Item -ItemType Directory -Force (Split-Path $full -Parent) | Out-Null
    [IO.File]::WriteAllText($full, ($text -replace "`r`n", "`n"))
}
function Invoke-TreeGit { git -C $tree -c core.autocrlf=false @args 2>$null }

# --- The fake addon ------------------------------------------------------------------------------------------------
$mod = @'
local _, addon = ...
local mod = {}
addon.Mod = mod

function mod.A()
    return 1
end

function mod.B()
    local f = function() return 2 end
    return f()
end

function mod.Unrun()
    return 3
end

-- a comment
function mod.Boot()
    return 4
end

function mod.Never()
    return 5
end
'@
$feat = @'
local _, addon = ...
addon.Features.Register({
    Name = "Feat",
    Switch = "feat.enabled",
})
local feat = {}
function feat.Start()
    return 1
end
'@
$noSwitch = @'
local _, addon = ...
addon.Features.Register({
    Name = "NoSw",
})
local noSw = {}
function noSw.Start()
    return 1
end
'@
$plain = @'
local _, addon = ...
local x = {}
function x.F()
    return 1
end
'@
$files = [ordered]@{
    'Krowi.toc'                              = "## Interface: 1`n"
    'Core/Mod.lua'                           = $mod
    'Core/Old.lua'                           = $plain
    'Core/Game/G.lua'                        = $plain
    'Core/Mists.lua'                         = $plain
    'Core/Utf.lua'                           = "local _, addon = ...`n-- a note`naddon.Name = `"Ahn'Qiraj $([char]0x2013) R$([char]0xFC)inen`"`n"
    'Features.lua'                           = $plain
    'Features/Feat/Feat.lua'                 = $feat
    'Features/Feat/Files.xml'                = "<Ui>`n</Ui>`n"
    'Features/NoSw/NoSw.lua'                 = $noSwitch
    'Plugins/P/Feat.lua'                     = $plain
    'Gui/X.lua'                              = $plain
    'Gui/X.xml'                              = "<Ui>`n</Ui>`n"
    'DataAddons/D.lua'                       = $plain
    'DataAddons/Files.xml'                   = "<Ui>`n</Ui>`n"
    'Localization/enUS.lua'                  = $plain
    'Libs/L/L.lua'                           = $plain
    'Media/t.tga'                            = "TGA`0`0`0binary"
    'docs/a.md'                              = "# a`n"
    '.claude/tools/headless/model.lua'       = "return 1`n"
    'Tests/Files.xml'                        = "<Ui>`n<Script file=`"SavedWrites.lua`" />`n<Script file=`"Tests.lua`" />`n<Script file=`"Alpha.lua`" />`n<Script file=`"Beta.lua`" />`n<Script file=`"Help.lua`" />`n<Script file=`"Features.lua`" />`n<Script file=`"Gamma.lua`" />`n<Script file=`"Probe.lua`" />`n</Ui>`n"
    'Tests/SavedWrites.lua'                  = "return 1`n"
    'Tests/Tests.lua'                        = "local tests = {}`ntests.Probes = {probe = true}`n"
    'Tests/Alpha.lua'                        = "addon.Tests.Suites.alpha = function() end`n"
    'Tests/Beta.lua'                         = "addon.Tests.Suites.beta = function() end`n"
    'Tests/Help.lua'                         = "addon.Tests.Suites.help = function() end`n"
    'Tests/Features.lua'                     = "addon.Tests.Suites.features = function() end`n"
    'Tests/Gamma.lua'                        = "addon.Tests.Suites.gamma = function() end`n"
    'Tests/Probe.lua'                        = "addon.Tests.Suites.probe = function() end`n"
    '.claude/tools/headless/run-tests.lua'   = "local suites = {}`nsuites.alpha = function(c) end`nsuites.beta = function(c) end`nsuites.help = function(c) end`nsuites.features = function(c) end`nsuites.solo = function(c) end`n"
}
# The fixed measurement: which functions each suite ran, per client (Mod.lua is loaded by 5 suites, so 10 suite runs)
$boot = @('Core/Mod.lua:0-0', 'Core/Mod.lua:19-21')
$measured = @{
    'alpha.Retail'     = $boot + @('Core/Mod.lua:5-7', 'Features/Feat/Feat.lua:0-0', 'Features/Feat/Feat.lua:7-9', 'Features/NoSw/NoSw.lua:6-8', 'Gui/X.lua:3-5', 'Core/Mists.lua:0-0')
    'alpha.Classic'    = $boot + @('Core/Mod.lua:5-7', 'Features/Feat/Feat.lua:0-0', 'Features/NoSw/NoSw.lua:6-8', 'Gui/X.lua:3-5', 'Core/Mists.lua:0-0')
    # 9-11: function B after the pure-deletion case removes a line (a real measurement is of the changed tree)
    'beta.Retail'      = $boot + @('Core/Mod.lua:9-12', 'Core/Mod.lua:10-10', 'Core/Mod.lua:9-11')
    'beta.Classic'     = $boot
    'help.Retail'      = $boot
    'help.Classic'     = $boot
    'features.Retail'  = $boot + @('Features/Feat/Feat.lua:0-0', 'Features/Feat/Feat.lua:7-9')
    'features.Classic' = $boot + @('Features/Feat/Feat.lua:0-0')
    'solo.Retail'      = $boot + @('Core/Mod.lua:14-16')
    'solo.Classic'     = $boot
}
function Write-Measurement([string]$dir, [hashtable]$override = @{}) {
    New-Item -ItemType Directory -Force $dir | Out-Null
    foreach ($k in $measured.Keys) {
        $status = if ($override.ContainsKey($k)) { $override[$k] } else { 'ok' }
        [IO.File]::WriteAllText((Join-Path $dir "$k.txt"), (@("#status $status") + $measured[$k] -join "`n") + "`n")
    }
}

try {
    New-Item -ItemType Directory -Force $tree | Out-Null
    foreach ($rel in $files.Keys) { Write-Text $rel $files[$rel] }
    [IO.File]::WriteAllText($reachFile, "gamma Core/Game/**  # a game-only step`nalpha Core/Mists.lua Mists  # a Mists-only game step`n")
    Write-Measurement $measure
    git init -q -b main $tree
    Invoke-TreeGit config user.email 'test@example.invalid'
    Invoke-TreeGit config user.name 'test'
    Invoke-TreeGit add -A
    Invoke-TreeGit commit -q -m base

    function Invoke-Tool([hashtable]$extra = @{}, [string]$measurementDir = $measure) {
        $params = @{ Root = $tree; Base = 'main'; ReachFile = $reachFile; Json = $true; Measurement = $measurementDir }
        foreach ($k in $extra.Keys) { $params[$k] = $extra[$k] }
        $out = & $tool @params 2>$null
        $code = $LASTEXITCODE
        [pscustomobject]@{ Code = $code; Json = if ($code -eq 0) { ($out -join "`n") | ConvertFrom-Json } else { $null } }
    }
    function Get-Names($obj) { if ($null -eq $obj) { return '' } @($obj.PSObject.Properties.Name | Sort-Object) -join ',' }
    function Test-Case([string]$name, [scriptblock]$change, [hashtable]$expect, [hashtable]$extra = @{}, [string]$measurementDir = $measure) {
        Invoke-TreeGit checkout -q -f main
        Invoke-TreeGit clean -q -fdx
        Invoke-TreeGit checkout -q -B case main
        & $change
        $r = Invoke-Tool $extra $measurementDir
        $problems = @()
        if ($expect.ContainsKey('Code')) {
            if ($r.Code -ne $expect.Code) { $problems += "exit $($r.Code), want $($expect.Code)" }
        }
        elseif ($r.Code -ne 0) { $problems += "exit $($r.Code)" }
        else {
            $j = $r.Json
            if ($expect.ContainsKey('Retail') -and (Get-Names $j.InGame.Retail) -ne $expect.Retail) { $problems += "Retail [$(Get-Names $j.InGame.Retail)], want [$($expect.Retail)]" }
            if ($expect.ContainsKey('Mists') -and (Get-Names $j.InGame.Classic) -ne $expect.Mists) { $problems += "Mists [$(Get-Names $j.InGame.Classic)], want [$($expect.Mists)]" }
            if ($expect.ContainsKey('Session')) {
                $got = @($j.Session | ForEach-Object { $_.Path } | Sort-Object -Unique) -join ','
                if ($got -ne $expect.Session) { $problems += "session [$got], want [$($expect.Session)]" }
            }
            if ($expect.ContainsKey('SessionWhy')) {
                $got = @($j.Session | ForEach-Object { $_.Why }) -join ' | '
                if ($got -notlike "*$($expect.SessionWhy)*") { $problems += "session why '$got' lacks '$($expect.SessionWhy)'" }
            }
            if ($expect.ContainsKey('Nothing')) {
                $got = @($j.Nothing | ForEach-Object { $_.Path } | Sort-Object -Unique) -join ','
                if ($got -ne $expect.Nothing) { $problems += "selects nothing [$got], want [$($expect.Nothing)]" }
            }
            if ($expect.ContainsKey('Headless')) {
                $got = Get-Names $j.Headless
                if ($got -ne $expect.Headless) { $problems += "headless [$got], want [$($expect.Headless)]" }
            }
            foreach ($c in 'Retail', 'Classic') {
                $key = "Matrix$c"
                if (-not $expect.ContainsKey($key)) { continue }
                $got = if ($j.Matrix.$c) { "$($j.Matrix.$c.Steps -join ',')|$($j.Matrix.$c.Suites -join ',')" } else { 'none' }
                if ($got -ne $expect[$key]) { $problems += "matrix $c [$got], want [$($expect[$key])]" }
            }
            if ($expect.ContainsKey('Changes') -and $j.Changes -ne $expect.Changes) { $problems += "changes $($j.Changes), want $($expect.Changes)" }
            if ($expect.ContainsKey('Note') -and -not (@($j.Notes) -join ' | ').Contains($expect.Note)) { $problems += "notes lack '$($expect.Note)'" }
        }
        if ($problems.Count -eq 0) { Write-Output "PASS $name" }
        else { Write-Output "FAIL ${name}: $($problems -join '; ')"; $script:failures++ }
    }
    function Edit-Line([string]$rel, [int]$line, [string]$text) {
        $full = Join-Path $tree ($rel -replace '/', '\')
        $lines = [Collections.Generic.List[string]]([IO.File]::ReadAllText($full) -split "`n")
        if ($null -eq $text) { $lines.RemoveAt($line - 1) } else { $lines[$line - 1] = $text }
        [IO.File]::WriteAllText($full, ($lines -join "`n"))
    }
    function Remove-Line([string]$rel, [int]$line) {
        $full = Join-Path $tree ($rel -replace '/', '\')
        $lines = [Collections.Generic.List[string]]([IO.File]::ReadAllText($full) -split "`n")
        $lines.RemoveAt($line - 1)
        [IO.File]::WriteAllText($full, ($lines -join "`n"))
    }
    function Commit { Invoke-TreeGit add -A; Invoke-TreeGit commit -q -m change }

    # --- Rule 6: Lua code by function -----------------------------------------------------------------------------
    Test-Case 'a change inside one function' { Edit-Line 'Core/Mod.lua' 6 '    return 10'; Commit } @{ Retail = 'alpha'; Mists = 'alpha'; Session = ''; MatrixRetail = 'none'; MatrixClassic = 'none' }
    Test-Case 'an uncommitted change counts' { Edit-Line 'Core/Mod.lua' 6 '    return 10' } @{ Retail = 'alpha'; Mists = 'alpha' }
    Test-Case 'a header line' { Edit-Line 'Core/Mod.lua' 5 'function mod.A(x)'; Commit } @{ Retail = 'alpha'; Mists = 'alpha' }
    Test-Case 'an end line' { Edit-Line 'Core/Mod.lua' 7 'end mod.A2 = mod.A'; Commit } @{ Retail = 'alpha'; Mists = 'alpha' }
    Test-Case 'a one-line closure maps to it and the function around it' { Edit-Line 'Core/Mod.lua' 10 '    local f = function() return 20 end'; Commit } @{ Retail = 'beta'; Mists = ''; Session = '' }
    Test-Case 'a pure deletion, and a client no suite reaches' { Remove-Line 'Core/Mod.lua' 11; Commit } @{ Retail = 'beta'; Mists = ''; Session = '' }
    Test-Case 'a top-level change every loader runs is the shared load' { Edit-Line 'Core/Mod.lua' 2 'local mod = {x = 1}'; Commit } @{ Retail = ''; Mists = ''; Session = 'Core/Mod.lua'; SessionWhy = 'the shared load' }
    Test-Case 'a function every loader runs is the shared load' { Edit-Line 'Core/Mod.lua' 20 '    return 40'; Commit } @{ Retail = ''; Mists = ''; Session = 'Core/Mod.lua'; SessionWhy = 'the shared load' }
    Test-Case 'a top-level change in a file few suites load' { Edit-Line 'Features/Feat/Feat.lua' 6 'local feat = {y = 1}'; Commit } @{ Retail = 'alpha,features'; Mists = 'alpha,features' }
    Test-Case 'a function no suite runs' { Edit-Line 'Core/Mod.lua' 24 '    return 50'; Commit } @{ Retail = ''; Mists = ''; Session = 'Core/Mod.lua'; SessionWhy = 'no in-game suite runs it' }
    Test-Case 'a function only a headless-only suite runs' { Edit-Line 'Core/Mod.lua' 15 '    return 30'; Commit } @{ Retail = ''; Mists = ''; Session = 'Core/Mod.lua'; Headless = 'solo' }
    Test-Case 'an untracked new Lua file' { Write-Text 'Core/New.lua' $plain } @{ Retail = ''; Mists = ''; Session = 'Core/New.lua' }
    Test-Case 'a suite measured incomplete counts for every changed function' { Edit-Line 'Core/Mod.lua' 6 '    return 10'; Commit } @{ Retail = 'alpha'; Mists = 'alpha,beta'; Note = 'measured incomplete' } @{} (& { $d = Join-Path $work 'measure-incomplete'; Write-Measurement $d @{ 'beta.Classic' = 'error boom' }; $d })
    Test-Case 'a suite with no measurement file counts as incomplete' { Edit-Line 'Core/Mod.lua' 6 '    return 10'; Commit } @{ Mists = 'alpha,help'; Note = 'measured incomplete' } @{} (& { $d = Join-Path $work 'measure-missing'; Write-Measurement $d; Remove-Item (Join-Path $d 'help.Classic.txt'); $d })

    # --- Rule 1: comments, whitespace, docs, the harness ----------------------------------------------------------
    Test-Case 'a comment-only change' { Edit-Line 'Core/Mod.lua' 18 '-- another comment'; Commit } @{ Retail = ''; Mists = ''; Session = ''; Nothing = 'Core/Mod.lua' }
    Test-Case 'a comment-only change in a file with non-ASCII text' { Edit-Line 'Core/Utf.lua' 2 '-- another note'; Commit } @{ Retail = ''; Mists = ''; Session = ''; Nothing = 'Core/Utf.lua' }
    Test-Case 'a whitespace-only change' { Edit-Line 'Core/Mod.lua' 6 '        return 1'; Commit } @{ Retail = ''; Mists = ''; Nothing = 'Core/Mod.lua' }
    Test-Case 'a comment edited after code drops' { Edit-Line 'Core/Mod.lua' 6 '    return 1 -- one'; Commit } @{ Retail = ''; Mists = ''; Nothing = 'Core/Mod.lua' }
    Test-Case 'a code change on a line with a comment counts' { Edit-Line 'Core/Mod.lua' 6 '    return 5 -- five'; Commit } @{ Retail = 'alpha'; Mists = 'alpha' }
    Test-Case 'a doc' { Write-Text 'docs/a.md' "# b`n"; Commit } @{ Retail = ''; Mists = ''; Nothing = 'docs/a.md'; Headless = '' }
    Test-Case 'a headless model' { Write-Text '.claude/tools/headless/model.lua' "return 2`n"; Commit } @{ Retail = ''; Mists = ''; Nothing = '.claude/tools/headless/model.lua'; Headless = 'every suite (the Stop hook runs them all)' }
    Test-Case 'an empty diff' { } @{ Changes = 0; Retail = ''; Mists = ''; Session = ''; Nothing = '' }

    # --- Rules 2 and 3: data and locales --------------------------------------------------------------------------
    Test-Case 'a data change' { Edit-Line 'DataAddons/D.lua' 4 '    return 2'; Commit } @{ Retail = ''; Mists = ''; Session = ''; Nothing = 'DataAddons/D.lua' }
    Test-Case 'a deleted data file' { Remove-Item (Join-Path $tree 'DataAddons\D.lua'); Commit } @{ Retail = ''; Mists = ''; Session = ''; Nothing = 'DataAddons/D.lua' }
    Test-Case 'a data Files.xml' { Write-Text 'DataAddons/Files.xml' "<Ui>`n<Script file=`"D.lua`" />`n</Ui>`n"; Commit } @{ Retail = ''; Mists = ''; Session = ''; Nothing = 'DataAddons/Files.xml' }
    Test-Case 'a locale file' { Edit-Line 'Localization/enUS.lua' 4 '    return 2'; Commit } @{ Retail = 'help'; Mists = 'help'; Session = '' }

    # --- Rule 4: the shared load ----------------------------------------------------------------------------------
    Test-Case 'the in-game runner' { Write-Text 'Tests/Tests.lua' "local tests = {}`ntests.Probes = {probe = true}`nlocal y = 1`n"; Commit } @{ Retail = ''; Mists = ''; Session = 'Tests/Tests.lua'; Headless = 'every suite (the Stop hook runs them all)' }
    Test-Case 'a probe''s own file' { Write-Text 'Tests/Probe.lua' "addon.Tests.Suites.probe = function() return 1 end`n"; Commit } @{ Retail = ''; Mists = ''; Session = 'Tests/Probe.lua' }
    Test-Case 'the .toc' { Write-Text 'Krowi.toc' "## Interface: 2`n"; Commit } @{ Retail = ''; Mists = ''; Session = 'Krowi.toc' }
    Test-Case 'a Libs file' { Edit-Line 'Libs/L/L.lua' 4 '    return 2'; Commit } @{ Retail = ''; Mists = ''; Session = 'Libs/L/L.lua' }
    Test-Case 'a deleted Lua file' { Remove-Item (Join-Path $tree 'Core\Old.lua'); Commit } @{ Retail = ''; Mists = ''; Session = 'Core/Old.lua' }
    Test-Case 'a renamed Lua file' { Invoke-TreeGit mv Core/Old.lua Core/Renamed.lua; Commit } @{ Retail = ''; Mists = ''; Session = 'Core/Renamed.lua'; SessionWhy = 'renamed from Core/Old.lua' }
    Test-Case 'a Lua file that does not compile' { Edit-Line 'Core/Mod.lua' 6 '    return ('; Commit } @{ Retail = ''; Mists = ''; Session = 'Core/Mod.lua'; SessionWhy = 'does not compile' }

    # --- Rule 5, 7, 8 and the reach lines -------------------------------------------------------------------------
    Test-Case 'a suite''s own file' { Write-Text 'Tests/Alpha.lua' "addon.Tests.Suites.alpha = function() return 1 end`n"; Commit } @{ Retail = 'alpha'; Mists = 'alpha'; Session = '' }
    Test-Case 'an XML file beside Lua a suite runs' { Write-Text 'Gui/X.xml' "<Ui>`n<Frame name=`"X`" />`n</Ui>`n"; Commit } @{ Retail = 'alpha'; Mists = 'alpha'; Session = '' }
    Test-Case 'a texture goes to the session' { [IO.File]::WriteAllBytes((Join-Path $tree 'Media\t.tga'), [byte[]](0, 1, 2, 0, 3)); Commit } @{ Retail = ''; Mists = ''; Session = 'Media/t.tga'; SessionWhy = 'rule 8' }
    Test-Case 'a game-only line without a client' { Edit-Line 'Core/Game/G.lua' 4 '    return 2'; Commit } @{ Retail = 'gamma'; Mists = 'gamma'; Session = '' }
    Test-Case 'a game-only line with a client' { Edit-Line 'Core/Mists.lua' 4 '    return 2'; Commit } @{ Retail = ''; Mists = 'alpha'; Session = '' }

    # --- The matrix -----------------------------------------------------------------------------------------------
    Test-Case 'a feature change: its steps where it runs' { Edit-Line 'Features/Feat/Feat.lua' 8 '    return 2'; Commit } @{ Retail = 'alpha,features'; Mists = ''; MatrixRetail = 'all-on,all-off,Feat-alone|alpha,features'; MatrixClassic = 'none' }
    Test-Case 'a feature without a switch has no alone step' { Edit-Line 'Features/NoSw/NoSw.lua' 7 '    return 2'; Commit } @{ Retail = 'alpha'; Mists = 'alpha'; MatrixRetail = 'all-on,all-off|alpha,features'; MatrixClassic = 'all-on,all-off|alpha,features' }
    Test-Case 'a plugin part of a feature' { Edit-Line 'Plugins/P/Feat.lua' 4 '    return 2'; Commit } @{ MatrixRetail = 'all-on,all-off,Feat-alone|features'; MatrixClassic = 'none' }
    Test-Case 'a feature''s Files.xml' { Write-Text 'Features/Feat/Files.xml' "<Ui>`n<Script file=`"Feat.lua`" />`n</Ui>`n"; Commit } @{ Session = 'Features/Feat/Files.xml'; MatrixRetail = 'all-on,all-off,Feat-alone|features'; MatrixClassic = 'none' }
    Test-Case 'the registry: every step on both clients' { Edit-Line 'Features.lua' 4 '    return 2'; Commit } @{ MatrixRetail = 'all-on,all-off,Feat-alone|features'; MatrixClassic = 'all-on,all-off,Feat-alone|features' }
    Test-Case 'a .toc change runs no matrix' { Write-Text 'Krowi.toc' "## Interface: 2`n"; Commit } @{ MatrixRetail = 'none'; MatrixClassic = 'none' }

    # --- Input --------------------------------------------------------------------------------------------------------
    Test-Case '-Exclude leaves paths out' { Edit-Line 'Core/Mod.lua' 6 '    return 10'; Write-Text 'Tests/Beta.lua' "addon.Tests.Suites.beta = function() return 1 end`n"; Commit } @{ Retail = 'alpha'; Mists = 'alpha' } @{ Exclude = @('Tests/**') }
    Test-Case 'a -Base that does not resolve stops' { } @{ Code = 2 } @{ Base = 'no-such-branch' }
    Test-Case 'a missing reach file stops' { } @{ Code = 2 } @{ ReachFile = (Join-Path $work 'missing.reach') }
    Test-Case 'a -Root without Tests/Files.xml stops' { Remove-Item (Join-Path $tree 'Tests\Files.xml'); Commit } @{ Code = 2 }

    # --- The real measurement and the kept measurement ------------------------------------------------------------
    $runner = @'
local root, suite = ...
local suites = {}
local function Load(rel)
    local f = assert(io.open(root .. "/" .. rel, "rb"))
    local text = f:read("*a")
    f:close()
    local addon = {Features = {Register = function() end}}
    assert(loadstring(text, "@" .. rel))("x", addon)
    return addon
end
suites.alpha = function(c)
    Load("Core/Mod.lua").Mod.A()
end
suites[suite]()
os.exit(0)
'@
    Invoke-TreeGit checkout -q -f main
    Invoke-TreeGit clean -q -fdx
    Invoke-TreeGit checkout -q -B real main
    Write-Text '.claude/tools/headless/run-tests.lua' $runner
    Commit
    Edit-Line 'Core/Mod.lua' 6 '    return 10'
    Commit
    $cache = Join-Path $work 'cache'
    $env:KROWIAF_COVERAGE_CACHE = $cache
    try {
        $kept = { @(Get-ChildItem -LiteralPath $cache -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName 'complete') }) }
        $j = (& $tool -Root $tree -Base main -ReachFile $reachFile -Json 2>$null) -join "`n" | ConvertFrom-Json
        $afterFirst = & $kept
        $stamp = if ($afterFirst.Count) { (Get-Item (Join-Path $afterFirst[0].FullName 'complete')).LastWriteTimeUtc } else { $null }
        $j2 = (& $tool -Root $tree -Base main -ReachFile $reachFile -Json 2>$null) -join "`n" | ConvertFrom-Json
        $afterSecond = & $kept
        $same = $afterSecond.Count -eq 1 -and (Get-Item (Join-Path $afterSecond[0].FullName 'complete')).LastWriteTimeUtc -eq $stamp
        if ($afterFirst.Count -eq 1 -and $same -and (Get-Names $j.InGame.Retail) -eq 'alpha' -and (Get-Names $j2.InGame.Retail) -eq 'alpha') { Write-Output 'PASS a real measurement is kept and used again' }
        else { Write-Output "FAIL a real measurement is kept and used again: kept after first=$($afterFirst.Count), kept unchanged after second=$same, Retail=[$(Get-Names $j.InGame.Retail)]"; $failures++ }
        Edit-Line 'Core/Mod.lua' 20 '    return 41'
        $null = & $tool -Root $tree -Base main -ReachFile $reachFile -Json 2>$null
        if ((& $kept).Count -eq 2) { Write-Output 'PASS an edit measures again' } else { Write-Output "FAIL an edit measures again: $((& $kept).Count) kept measurements, want 2"; $failures++ }
        $stale = Join-Path $cache 'STALEKEY.tmp-1'
        New-Item -ItemType Directory -Force $stale | Out-Null
        Set-Content -LiteralPath (Join-Path $stale 'alpha.Retail.txt') -Value '#status ok'
        $j3 = (& $tool -Root $tree -Base main -ReachFile $reachFile -Json 2>$null) -join "`n" | ConvertFrom-Json
        if ((Get-Names $j3.InGame.Retail) -eq 'alpha') { Write-Output 'PASS a half-written measurement folder is never read' } else { Write-Output "FAIL a half-written measurement folder is never read: Retail=[$(Get-Names $j3.InGame.Retail)]"; $failures++ }
    }
    finally { Remove-Item Env:KROWIAF_COVERAGE_CACHE -ErrorAction SilentlyContinue }

    # --- The real reach file against Tests/README.md ------------------------------------------------------------------
    $readme = [IO.File]::ReadAllText((Join-Path $repoRoot 'Tests\README.md'))
    $realReach = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Get-AffectedSuites.reach'))
    $probes = @('scheduler', 'sources', 'pictures')
    $missing = @()
    foreach ($m in [regex]::Matches($readme, '(?m)^\| `([a-z]+)` \|.*$')) {
        $suite = $m.Groups[1].Value
        if ($probes -contains $suite) { continue }
        if ($m.Value -notmatch '(?i)game[ -]only') { continue }
        if ($realReach -notmatch "(?m)^$suite\s") { $missing += $suite }
    }
    if ($missing.Count -eq 0) { Write-Output 'PASS every suite with a game-only part has a reach line' } else { Write-Output "FAIL suites with a game-only part and no reach line: $($missing -join ', ')"; $failures++ }
}
finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}

if ($failures -eq 0) { Write-Output 'All checks passed'; exit 0 }
Write-Output "$failures check(s) failed"
exit 1