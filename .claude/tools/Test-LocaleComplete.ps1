<#
.SYNOPSIS
    Runs the locale-complete rule (LocaleComplete.ps1) on its fixtures:
    - fixtures\locale-complete\pass gives no finding: every enUS key has a line, the key its skip list names aside;
    - fixtures\locale-complete\fail gives exactly the findings listed below: a key whose case differs counts as
      missing, and a line in a comment does not count.

.OUTPUTS
    One line per mismatch, then PASS or FAIL. Exit code 1 on any mismatch.

.EXAMPLE
    & ".claude\tools\Test-LocaleComplete.ps1"
#>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'LocaleComplete.ps1')
$fixtures = Join-Path $PSScriptRoot 'fixtures\locale-complete'

$expected = @(
    "deDE.lua: 'Reward preview'"
    "deDE.lua: 'Reward Preview'"
)
$bad = 0

$pass = @(Get-LocaleCompleteFindings (Join-Path $fixtures 'pass') (Join-Path $fixtures 'pass\skip.txt') 'pass')
foreach ($f in $pass) { "unexpected in pass: $($f.Path): $($f.Message)"; $bad++ }

$fail = @(Get-LocaleCompleteFindings (Join-Path $fixtures 'fail') (Join-Path $fixtures 'fail\skip.txt') 'fail')
$got = @($fail | ForEach-Object { "$($_.Path.Split('/')[-1]): '$([regex]::Match($_.Message, "'(.*)'").Groups[1].Value)'" })
foreach ($e in $expected) { if ($got -cnotcontains $e) { "missing in fail: $e"; $bad++ } }
foreach ($g in $got) { if ($expected -cnotcontains $g) { "unexpected in fail: $g"; $bad++ } }

if ($bad) { 'FAIL'; exit 1 } else { 'PASS' }