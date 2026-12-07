<#
.SYNOPSIS
    Runs the Blizzard-API rules (headless\blizzard-api.lua: set-cvar, c-namespace-write, blizzard-frames, c-api) on
    their fixtures, compiled with the kit's luac like Check-Repo.ps1 does:
    - fixtures\blizzard-api\pass\Cases.lua gives no finding: Blizzard's registration tables, the addon's own and
      another addon's globals, a list entry, a branch the tracker cannot follow, allowlisted cases;
    - fixtures\blizzard-api\fail\Cases.lua gives exactly the findings listed below, one per case;
    - the allowlist line that matches nothing is reported as stale.

.OUTPUTS
    One line per mismatch, then PASS or FAIL. Exit code 1 on any mismatch.

.EXAMPLE
    & ".claude\tools\Test-BlizzardApi.ps1"
#>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'KitPath.ps1')
$fixtures = 'fixtures/blizzard-api'

$expected = @(
    'fail/Cases.lua:4 set-cvar Error cvar miniWorldMap'
    'fail/Cases.lua:5 set-cvar Error cvar petJournalTab'
    'fail/Cases.lua:6 c-namespace-write Error cwrite C_KafProbe.Thing'
    'fail/Cases.lua:7 blizzard-frames Error field AchievementFrame.KafField'
    'fail/Cases.lua:8 blizzard-frames Error field AchievementFrame.Header.KafField'
    'fail/Cases.lua:9 blizzard-frames Error hookscript GameTooltip:OnShow'
    'fail/Cases.lua:10 blizzard-frames Error setscript AchievementMicroButton:OnClick'
    'fail/Cases.lua:11 blizzard-frames Error hook AlertFrame:UpdateAnchors'
    'fail/Cases.lua:12 blizzard-frames Error hook SetItemRef'
    'fail/Cases.lua:13 c-api Error capi C_Map.GetMissingThing'
    'fail/Cases.lua:14 c-api Warning capi C_PtrOnly.Going'
    'fail/Cases.lua:15 c-api Error capi C_KafUnknown.Anything'
    'fail/Cases.lua:18 blizzard-frames Error hook WorldMapFrame:OnMapChanged'
    'fail/Cases.lua:24 blizzard-frames Error field CalendarFrame.KafField'
    'fail/Cases.lua:28 blizzard-frames Error hook AchievementFrame_KafProbe'
    'fail/Cases.lua:29 blizzard-frames Error field AchievementFrame.KafChoice'
    'fail/Cases.lua:32 blizzard-frames Error field GameTooltip.KafAfterBranch'
    'allow.txt:5 blizzard-frames Error field AchievementFrame.Unused'
)

$listingFile = Join-Path ([IO.Path]::GetTempPath()) "kaf-blizzard-api-test-$PID.txt"
Push-Location $PSScriptRoot
try {
    $listing = & $KitLuac -l -p "$fixtures/pass/Cases.lua" "$fixtures/fail/Cases.lua" 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { throw "luac failed on the fixtures: $listing" }
    [IO.File]::WriteAllText($listingFile, $listing)
    $out = @(& $KitLua 'headless/blizzard-api.lua' $listingFile "$fixtures/c-api.txt" "$fixtures/allow.txt" 2>&1 | ForEach-Object { "$_" })
    if ($LASTEXITCODE -ne 0) { throw "blizzard-api.lua failed: $($out -join "`n")" }
}
finally {
    Pop-Location
    Remove-Item -LiteralPath $listingFile -ErrorAction SilentlyContinue
}

# blizzard-api.lua prints "<rule>`t<severity>`t<path>`t<line>`t<kind>`t<name>`t<message>"
$got = @($out | Where-Object { $_ } | ForEach-Object {
    $f = $_.Split("`t")
    if ($f.Count -lt 7) { "unparsed: $_" }
    else { '{0}:{1} {2} {3} {4} {5}' -f ($f[2] -replace '^.*?blizzard-api/', ''), $f[3], $f[0], $f[1], $f[4], $f[5] }
})
$bad = 0
foreach ($e in $expected) { if ($got -cnotcontains $e) { "missing: $e"; $bad++ } }
foreach ($g in $got) { if ($expected -cnotcontains $g) { "unexpected: $g"; $bad++ } }

if ($bad) { 'FAIL'; exit 1 } else { 'PASS' }