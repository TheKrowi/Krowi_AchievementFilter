<#
.SYNOPSIS
    The locale-missing rule of Check-Repo.ps1, as a function its fixtures can run (Test-LocaleMissing.ps1).

    Get-LocaleMissingFindings <root> returns one object per finding (Path, Line, Message): a literal key KAF's own code
    reads (L["..."] or addon.L["..."], either quote) that no Localization/enUS*.lua line and no L["..."] = in
    Localization/Shared.lua defines. The player then sees the key itself, in every language. The code is the files
    locale-unused reads (the addon's own Lua outside the language files, Libs/ and Tests/), comments left out the same
    way. A key read through a variable or built from parts is not seen; locale-unused and feature-texts cover those.
    The message names the key in quotes, so a Check-Repo.ignore line can except one key in one file: a file whose L is
    another table (addon.Util.L, Krowi_Util's).
    Origin: docs/work/2026-12-09-locale-one-file (Krowi, 2026-12-09: "with typo check added").
#>

function Get-LocaleMissingFindings([string]$Root) {
    $locDir = Join-Path $Root 'Localization'
    $defined = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($en in @(Get-ChildItem -Path $locDir -Filter '*.lua' | Where-Object { $_.Name -cmatch '^enUS(?:\.\w+)?\.lua$' })) {
        foreach ($m in [regex]::Matches([IO.File]::ReadAllText($en.FullName, [Text.Encoding]::UTF8), '(?m)^\s*L\["((?:[^"\\]|\\.)*)"\]\s*=')) {
            [void]$defined.Add($m.Groups[1].Value.Replace('\"', '"').Replace('\\', '\'))
        }
    }
    $shared = Join-Path $locDir 'Shared.lua'
    if (Test-Path -LiteralPath $shared) {
        foreach ($m in [regex]::Matches([IO.File]::ReadAllText($shared, [Text.Encoding]::UTF8), '(?m)^\s*L\["((?:[^"\\]|\\.)*)"\]\s*=')) {
            [void]$defined.Add($m.Groups[1].Value.Replace('\"', '"').Replace('\\', '\'))
        }
    }

    $skipTop = @('Libs', 'Tests', 'docs', '.claude', '.git', '.vscode', 'raw', '_Packaging')
    $files = @(Get-ChildItem -Path $Root -File -Filter '*.lua') +
        @(Get-ChildItem -Path $Root -Directory | Where-Object { $skipTop -notcontains $_.Name } | Get-ChildItem -Recurse -File -Filter '*.lua')
    foreach ($file in $files) {
        $rel = $file.FullName.Substring($Root.Length).TrimStart('\', '/').Replace('\', '/')
        if ($rel -cmatch '^Localization/[a-z]{2}[A-Z]{2}[.\w]*\.lua$') { continue }
        $text = [IO.File]::ReadAllText($file.FullName, [Text.Encoding]::UTF8)
        # comments become blanks of the same lines, so a finding keeps its line number
        $text = [regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', { param($m) $m.Value -replace '[^\r\n]', ' ' }, 'Singleline')
        $text = [regex]::Replace($text, '--[^\r\n]*', ' ')
        foreach ($m in [regex]::Matches($text, '(?<![\w.])(?:addon\.)?L\[\s*(?:"((?:[^"\\\r\n]|\\.)*)"|''((?:[^''\\\r\n]|\\.)*)'')\s*\]')) {
            $key = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $m.Groups[2].Value }
            $key = $key.Replace('\"', '"').Replace("\'", "'").Replace('\\', '\')
            if ($defined.Contains($key)) { continue }
            $line = ([regex]::Matches($text.Substring(0, $m.Index), "`n")).Count + 1
            [pscustomobject]@{ Path = $rel; Line = $line; Message = "the code reads the text '$key', which no enUS line and no Shared.lua line defines, so players see the key itself: add it to every language, or correct the key" }
        }
    }
}