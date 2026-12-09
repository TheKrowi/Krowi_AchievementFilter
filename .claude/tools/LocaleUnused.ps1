<#
.SYNOPSIS
    The locale-unused rule of Check-Repo.ps1, as a function its fixtures can run (Test-LocaleUnused.ps1).

    Get-LocaleUnusedFindings <root> <relPrefix> returns one object per finding (Path, Line, Message): an enUS key
    (Localization/enUS.lua and each namespace, below the AUTOGENTOKEN line) that no code reads. A key is read when the
    addon's own Lua quotes it ("..." or '...') outside the language files, Libs/ and Tests/, comments left out, or when
    it starts with a prefix the code builds keys from at run time ($localeRuntimePrefixes below). Shared.lua counts as
    code. A key read only by a test, or only in a comment, is unread: no player sees it.
    A new L[prefix .. x] needs its prefix listed below, or the rule calls its keys unread.
    Limits, both accepted: every key with a listed prefix counts as read, so an unused plugin text ("ElvUI Skin Foo")
    is not caught; and a line comment is cut from its "--" even inside a string, so a key quoted after a "--" string on
    the same line is called unread (a false finding, never a false pass), as in Check-Repo's other rules.
    Origin: docs/work/2026-12-09-locale-unused-texts (Krowi, 2026-12-09: the 139 texts nothing read).
#>

# Prefixes of keys the code builds at run time, each with the file that builds it
$localeRuntimePrefixes = @(
    'EJ_GetInstanceInfo'   # Localization/Shared.lua, addon.GetInstanceInfoName: the dungeon names the game lacks
    'GetCategoryInfo'      # Localization/Shared.lua, addon.GetCategoryInfoTitle
    'ElvUI '               # Plugins/ElvUI.lua: "ElvUI " .. localizationName, and its " Desc"
    'GW2_UI '              # Plugins/GW2_UI/GW2_UI.lua
    'EllesmereUI '         # Plugins/EllesmereUI.lua
)

function Get-LocaleUnusedFindings([string]$Root, [string]$RelPrefix) {
    $locDir = Join-Path $Root 'Localization'
    $quoted = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $skipTop = @('Libs', 'Tests', 'docs', '.claude', '.git', '.vscode', 'raw', '_Packaging')
    $files = @(Get-ChildItem -Path $Root -File -Filter '*.lua') +
        @(Get-ChildItem -Path $Root -Directory | Where-Object { $skipTop -notcontains $_.Name } | Get-ChildItem -Recurse -File -Filter '*.lua')
    $files = @($files | Where-Object { $_.FullName.Substring($Root.Length).TrimStart('\', '/') -cnotmatch '^Localization[\\/][a-z]{2}[A-Z]{2}[.\w]*\.lua$' })
    $blank = ' '
    foreach ($file in $files) {
        $text = [IO.File]::ReadAllText($file.FullName, [Text.Encoding]::UTF8)
        $text = [regex]::Replace([regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', $blank, 'Singleline'), '--[^\r\n]*', $blank)
        foreach ($m in [regex]::Matches($text, '"((?:[^"\\\r\n]|\\.)*)"|''((?:[^''\\\r\n]|\\.)*)''')) {
            $value = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $m.Groups[2].Value }
            [void]$quoted.Add($value.Replace('\"', '"').Replace("\'", "'").Replace('\\', '\'))
        }
    }
    foreach ($en in @(Get-ChildItem -Path $locDir -Filter '*.lua' | Where-Object { $_.Name -cmatch '^enUS(?:\.\w+)?\.lua$' } | Sort-Object Name)) {
        $lines = [IO.File]::ReadAllLines($en.FullName, [Text.Encoding]::UTF8)
        $below = $false
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if (-not $below) { if ($lines[$i] -like '*AUTOGENTOKEN*') { $below = $true }; continue }
            $m = [regex]::Match($lines[$i], '^\s*L\["((?:[^"\\]|\\.)*)"\]\s*=')
            if (-not $m.Success) { continue }
            $key = $m.Groups[1].Value.Replace('\"', '"').Replace('\\', '\')
            if ($quoted.Contains($key)) { continue }
            $built = $false
            foreach ($p in $localeRuntimePrefixes) { if ($key.StartsWith($p, [StringComparison]::Ordinal)) { $built = $true; break } }
            if ($built) { continue }
            [pscustomobject]@{ Path = "$RelPrefix/$($en.Name)"; Line = $i + 1; Message = "the text '$key' is read by no code (quoted outside comments, Libs/ and Tests/, or built from a prefix LocaleUnused.ps1 lists): remove it from every language, or list the prefix the code builds it from" }
        }
    }
}