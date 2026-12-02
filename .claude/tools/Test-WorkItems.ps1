<#
.SYNOPSIS
    Runs the work-items rule (WorkItems.ps1) on its fixtures: every folder under fixtures\work-items\pass gives no
    finding, and every folder under fixtures\work-items\fail gives exactly the findings listed below.

.OUTPUTS
    One line per mismatch, then PASS or FAIL. Exit code 1 on any mismatch.

.EXAMPLE
    & ".claude\tools\Test-WorkItems.ps1"
#>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'WorkItems.ps1')
$fixtures = Join-Path $PSScriptRoot 'fixtures\work-items'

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
}

$failures = [System.Collections.Generic.List[string]]::new()

foreach ($f in @(Get-WorkItemFindings (Join-Path $fixtures 'pass') 'pass')) {
    $failures.Add("pass fixture gave a finding: $($f.Path): $($f.Message)")
}

$fail = @(Get-WorkItemFindings (Join-Path $fixtures 'fail') 'fail')
foreach ($folder in $expected.Keys) {
    $got = @($fail | Where-Object { $_.Folder -eq $folder })
    foreach ($want in $expected[$folder]) {
        $file, $part = $want -split ': ', 2
        if (-not @($got | Where-Object { $_.Path -eq "fail/$folder/$file" -and $_.Message.Contains($part) }).Count) {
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