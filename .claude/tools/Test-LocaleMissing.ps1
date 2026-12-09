<#
.SYNOPSIS
    Runs the locale-missing rule (LocaleMissing.ps1) on its fixtures:
    - fixtures\locale-missing\pass gives no finding: keys defined in enUS.lua, in a namespace file and in Shared.lua,
      read with either quote and with an escaped quote; reads in comments, in a test, in Libs/ and on another table
      (other.L) are not checked;
    - fixtures\locale-missing\fail gives exactly the findings listed below: a typo read with each quote, and one read in
      Shared.lua.

.OUTPUTS
    One line per mismatch, then PASS or FAIL. Exit code 1 on any mismatch.

.EXAMPLE
    & ".claude\tools\Test-LocaleMissing.ps1"
#>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'LocaleMissing.ps1')
$fixtures = Join-Path $PSScriptRoot 'fixtures\locale-missing'

$expected = @(
    "Code.lua:4 'Typo Key'"
    "Code.lua:5 'Single Typo'"
    "Localization/Shared.lua:3 'Shared Typo'"
)
$bad = 0

$pass = @(Get-LocaleMissingFindings (Join-Path $fixtures 'pass'))
foreach ($f in $pass) { "unexpected in pass: $($f.Path):$($f.Line): $($f.Message)"; $bad++ }

$fail = @(Get-LocaleMissingFindings (Join-Path $fixtures 'fail'))
$got = @($fail | ForEach-Object { "$($_.Path):$($_.Line) '$([regex]::Match($_.Message, "text '(.*)', which").Groups[1].Value)'" })
foreach ($e in $expected) { if ($got -cnotcontains $e) { "missing in fail: $e"; $bad++ } }
foreach ($g in $got) { if ($expected -cnotcontains $g) { "unexpected in fail: $g"; $bad++ } }

if ($bad) { 'FAIL'; exit 1 } else { 'PASS' }