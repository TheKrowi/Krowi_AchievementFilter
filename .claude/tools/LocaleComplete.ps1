<#
.SYNOPSIS
    The locale-complete rule of Check-Repo.ps1, as a function its fixtures can run (Test-LocaleComplete.ps1).

    Get-LocaleCompleteFindings <localizationDir> <skipFile> <relPrefix> returns one object per finding (Path, Line,
    Message): an enUS key of a namespace (enUS.lua, enUS.<Namespace>.lua) that a language's file of the same namespace
    has no line for. Every key counts, below the AUTOGENTOKEN line, except those the skip file lists.
    "= true" in a translated file counts: an English word on purpose.

    The skip file (Check-Repo.locale-skip) has one "<namespace> <key>" per line: base for <lang>.lua, else the
    namespace (Plugins, WrathClassic); the key is the rest of the line, spaces included; # starts a comment line.
    Keys compare ordinally: some differ only by case.
    Origin: docs/work/2026-12-06-translation-sweep (Krowi, 2026-12-06: every phrase in every language).
#>

function Get-LocaleKeys([string]$Path) {
    $set = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    $marker = $text.IndexOf('AUTOGENTOKEN')
    if ($marker -ge 0) { $text = $text.Substring($marker) }
    foreach ($m in [regex]::Matches($text, '(?m)^\s*L\["((?:[^"\\]|\\.)*)"\]\s*=')) { [void]$set.Add($m.Groups[1].Value.Replace('\"', '"').Replace('\\', '\')) }
    return ,$set
}

function Get-LocaleCompleteFindings([string]$LocalizationDir, [string]$SkipFile, [string]$RelPrefix) {
    $skip = @{}
    if ($SkipFile -and (Test-Path $SkipFile)) {
        foreach ($line in [IO.File]::ReadAllLines($SkipFile, [Text.Encoding]::UTF8)) {
            if (-not $line.Trim() -or $line.TrimStart().StartsWith('#')) { continue }
            $p = $line.Split(' ', 2)
            if ($p.Count -lt 2) { continue }
            if (-not $skip.ContainsKey($p[0])) { $skip[$p[0]] = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal) }
            [void]$skip[$p[0]].Add($p[1])
        }
    }
    $files = Get-ChildItem -Path $LocalizationDir -Filter '*.lua' | Where-Object { $_.Name -cmatch '^([a-z]{2}[A-Z]{2})(?:\.(\w+))?\.lua$' }
    foreach ($en in @($files | Where-Object { $_.Name -cmatch '^enUS(?:\.(\w+))?\.lua$' })) {
        $nsMatch = [regex]::Match($en.Name, '^enUS(?:\.(\w+))?\.lua$')
        $ns = if ($nsMatch.Groups[1].Success) { $nsMatch.Groups[1].Value } else { 'base' }
        $suffix = if ($ns -eq 'base') { '' } else { ".$ns" }
        $enKeys = Get-LocaleKeys $en.FullName
        foreach ($tr in @($files | Where-Object { $_.Name -cmatch "^([a-z]{2}[A-Z]{2})$([regex]::Escape($suffix))\.lua$" -and $_.Name -cnotmatch '^enUS' })) {
            $trKeys = Get-LocaleKeys $tr.FullName
            $missing = @($enKeys | Where-Object { -not $trKeys.Contains($_) -and -not ($skip.ContainsKey($ns) -and $skip[$ns].Contains($_)) } | Sort-Object)
            foreach ($key in $missing) {
                [pscustomobject]@{ Path = "$RelPrefix/$($tr.Name)"; Line = 1; Message = "has no line for the enUS text '$key'; every text is in every language (.claude/rules/localization.md): translate it below the ""Exported at"" line, or list a key nothing reads in .claude/tools/Check-Repo.locale-skip" }
            }
        }
    }
}