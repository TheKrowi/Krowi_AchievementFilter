<#
.SYNOPSIS
    Runs the locale-unused rule (LocaleUnused.ps1) on its fixtures:
    - fixtures\locale-unused\pass gives no finding: keys read in code, in Shared.lua, through a variable whose value
      is quoted, through a listed run-time prefix (ElvUI), with an escaped quote, and in a namespace file;
    - fixtures\locale-unused\fail gives exactly the findings listed below: keys quoted only in a line comment, a block
      comment, a test, a language file or Libs/. A key above the AUTOGENTOKEN line is not checked.

.OUTPUTS
    One line per mismatch, then PASS or FAIL. Exit code 1 on any mismatch.

.EXAMPLE
    & ".claude\tools\Test-LocaleUnused.ps1"
#>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'LocaleUnused.ps1')
$fixtures = Join-Path $PSScriptRoot 'fixtures\locale-unused'

$expected = @(
    "enUS.lua: 'Comment Key'"
    "enUS.lua: 'Block Comment Key'"
    "enUS.lua: 'Test Key'"
    "enUS.lua: 'Lang Key'"
    "enUS.lua: 'Lib Key'"
)
$bad = 0

$pass = @(Get-LocaleUnusedFindings (Join-Path $fixtures 'pass') 'pass')
foreach ($f in $pass) { "unexpected in pass: $($f.Path): $($f.Message)"; $bad++ }

$fail = @(Get-LocaleUnusedFindings (Join-Path $fixtures 'fail') 'fail')
$got = @($fail | ForEach-Object { "$($_.Path.Split('/')[-1]): '$([regex]::Match($_.Message, "'(.*)' is read").Groups[1].Value)'" })
foreach ($e in $expected) { if ($got -cnotcontains $e) { "missing in fail: $e"; $bad++ } }
foreach ($g in $got) { if ($expected -cnotcontains $g) { "unexpected in fail: $g"; $bad++ } }

if ($bad) { 'FAIL'; exit 1 } else { 'PASS' }