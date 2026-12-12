<#
.SYNOPSIS
    Runs the work-items rule (WorkItems.ps1) on its fixtures: the listed folders under fixtures\work-items\pass exist
    and give no finding, and every folder under fixtures\work-items\fail gives exactly the findings listed below.

.OUTPUTS
    One line per mismatch, then PASS or FAIL. Exit code 1 on any mismatch.

.EXAMPLE
    & ".claude\tools\Test-WorkItems.ps1"
#>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'WorkItems.ps1')
$fixtures = Join-Path $PSScriptRoot 'fixtures\work-items'
$repoRoot = Split-Path (Split-Path $PSScriptRoot)   # a lesson path is repo-relative

# Folder -> the findings it must give, each as '<file>: <part of the message>'
$expected = [ordered]@{
    '2026-12-01-new-broken' = @(
        "brief.md: no 'Status: draft'"
        "brief.md: missing heading '## Undo'"
        "plan.md: missing heading '## Follow-ups'"
    )
    '13-old-broken'         = @(
        "intent.md: first line must start with '# Intent:'"
        "intent.md: missing heading '## Constraints'"
        'plan.md: plan.md without a spec.md'
    )
    '2026-12-01-both'           = @("spec.md: spec.md does not belong in a brief.md folder")
    '2026-12-01-Bad-Name'       = @("brief.md: work folder '2026-12-01-Bad-Name' is not named")
    '2026-12-01-old-shape-late' = @('intent.md: a work folder from 2026-11-30 on starts with brief.md')
    '2026-12-01-neither'        = @('2026-12-01-neither: work folder has no brief.md')
    # The brief check and the review findings table, for folders from the cutoff on (2099 is after any cutoff)
    '2099-01-01-no-brief-check'  = @("brief.md: no 'Brief check:' line under '## Decisions'")
    '15-late-issue'              = @("brief.md: no 'Brief check:' line under '## Decisions'")
    '2099-01-01-no-review-table' = @("plan.md: a done plan has a '## Review findings' table")
    '2099-01-01-bad-lessons'     = @(
        'plan.md: review finding ''No lesson'' names no lesson'
        'plan.md: review finding ''A lesson that is gone'' names .claude/rules/no-such-rule.md, which does not exist'
        'plan.md: review finding ''An empty why'' names no lesson'
        'plan.md: review finding ''A word, not a repo'' names Later:, which does not exist'
    )
}
$passFolders = @('2026-12-01-new-shape', '12-old-shape', '2099-01-01-lessons', '2099-01-01-draft', '2099-01-01-building', '14-early-issue')

$failures = [System.Collections.Generic.List[string]]::new()
foreach ($name in $passFolders) {
    if (-not (Test-Path -LiteralPath (Join-Path $fixtures "pass\$name"))) { $failures.Add("pass fixture $name is missing") }
}

foreach ($f in @(Get-WorkItemFindings (Join-Path $fixtures 'pass') 'pass' $repoRoot)) {
    $failures.Add("pass fixture gave a finding: $($f.Path): $($f.Message)")
}

$fail = @(Get-WorkItemFindings (Join-Path $fixtures 'fail') 'fail' $repoRoot)
foreach ($folder in $expected.Keys) {
    $got = @($fail | Where-Object { $_.Folder -eq $folder })
    foreach ($want in $expected[$folder]) {
        $file, $part = $want -split ': ', 2
        $path = if ($file -ceq $folder) { "fail/$folder" } else { "fail/$folder/$file" }   # a folder without its files anchors on itself
        if (-not @($got | Where-Object { $_.Path -ceq $path -and $_.Message.Contains($part) }).Count) {
            $failures.Add("fail/$folder/$file did not report: $part")
        }
    }
    if ($got.Count -ne $expected[$folder].Count) {
        $failures.Add("fail/$folder gave $($got.Count) findings, expected $($expected[$folder].Count): $(($got | ForEach-Object { "$($_.Path): $($_.Message)" }) -join ' | ')")
    }
}
foreach ($dir in Get-ChildItem -LiteralPath (Join-Path $fixtures 'fail') -Directory) {
    if (-not $expected.Contains($dir.Name)) { $failures.Add("fail/$($dir.Name) has no expected findings in this test") }
}

$failures | ForEach-Object { Write-Output $_ }
if ($failures.Count) { Write-Output "FAIL: $($failures.Count) mismatches"; exit 1 }
Write-Output 'PASS: work-items fixtures'
exit 0