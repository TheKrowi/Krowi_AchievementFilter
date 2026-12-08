<#
.SYNOPSIS
Merges the slice files of the data inventory into one file per category and checks them.

.DESCRIPTION
Reads analysis/data-inventory/slices/<SLICE>.md (format in BRIEF.md) and writes, next to this script:
- STATIC_DATA.md, SETTINGS.md, PERSISTED_STATE.md, RUNTIME_STATE.md, UI_STATE.md, EXTERNAL_INPUTS.md: the entries, by category, in slice order, unchanged
- work/index.tsv: one row per entry (id, slice, category, name, location, flags)
- work/migrations-raw.md, work/candidates-raw.md, work/notes-raw.md: every slice's sections, for the consolidation pass
- work/checks.md: entries without a valid category, file coverage, citations that do not resolve, and event/hook/slash/frame lines no entry cites
Read-only on the addon's code. Run from the worktree root.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$dir = Join-Path $root 'analysis\data-inventory'
$sliceDir = Join-Path $dir 'slices'
$work = Join-Path $dir 'work'
New-Item -ItemType Directory -Force $work | Out-Null

$categories = [ordered]@{
    STATIC    = @{ File = 'STATIC_DATA.md'; Title = 'Static data' }
    SETTING   = @{ File = 'SETTINGS.md'; Title = 'Settings' }
    PERSISTED = @{ File = 'PERSISTED_STATE.md'; Title = 'Persisted state' }
    RUNTIME   = @{ File = 'RUNTIME_STATE.md'; Title = 'Runtime state' }
    UI        = @{ File = 'UI_STATE.md'; Title = 'UI state' }
    EXTERNAL  = @{ File = 'EXTERNAL_INPUTS.md'; Title = 'External inputs' }
}
$sliceOrder = 'ROOT', 'SET', 'SV', 'DATA', 'WIN', 'GUI', 'ER', 'FEAT', 'TEST', 'LIBO', 'LIBS', 'BULK'

function Split-Sections([string]$text) {
    # returns ordered hashtable: level-2 heading -> body
    $result = [ordered]@{}
    $current = '_pre'
    $buf = New-Object System.Text.StringBuilder
    foreach ($line in ($text -split "`r?`n")) {
        if ($line -match '^## (.+)$') {
            $result[$current] = $buf.ToString()
            $current = $Matches[1].Trim()
            $buf = New-Object System.Text.StringBuilder
        }
        else { [void]$buf.AppendLine($line) }
    }
    $result[$current] = $buf.ToString()
    $result
}

function Split-Items([string]$body) {
    # level-3 items, outside fenced code blocks
    $items = @()
    $buf = $null
    $inFence = $false
    foreach ($line in ($body -split "`r?`n")) {
        if ($line -match '^\s*```') { $inFence = -not $inFence }
        if (-not $inFence -and $line -match '^### ') {
            if ($null -ne $buf) { $items += $buf.ToString().TrimEnd() }
            $buf = New-Object System.Text.StringBuilder
        }
        if ($null -ne $buf) { [void]$buf.AppendLine($line) }
    }
    if ($null -ne $buf) { $items += $buf.ToString().TrimEnd() }
    $items
}

function Get-Field([string]$item, [string]$name) {
    if ($item -match "(?m)^- \*\*$([regex]::Escape($name)):\*\*\s*(.*)$") { return $Matches[1].Trim() }
    return ''
}

$byCat = @{}
foreach ($k in $categories.Keys) { $byCat[$k] = New-Object System.Collections.Generic.List[string] }
$index = New-Object System.Collections.Generic.List[string]
$index.Add("id`tslice`tcategory`tname`tlocation`tflags")
$bad = New-Object System.Collections.Generic.List[string]
$removed = New-Object System.Collections.Generic.List[string]
$migr = New-Object System.Text.StringBuilder
$cand = New-Object System.Text.StringBuilder
$notes = New-Object System.Text.StringBuilder
$filesRead = @{}
$allText = New-Object System.Text.StringBuilder
$present = @()

$sliceFiles = Get-ChildItem $sliceDir -Filter '*.md' | Sort-Object { $i = [array]::IndexOf($sliceOrder, $_.BaseName); if ($i -lt 0) { 99 } else { $i } }
foreach ($sf in $sliceFiles) {
    $slice = $sf.BaseName
    $present += $slice
    $text = [IO.File]::ReadAllText($sf.FullName)
    [void]$allText.AppendLine($text)
    $sec = Split-Sections $text
    foreach ($item in (Split-Items $sec['Entries'])) {
        $head = ($item -split "`r?`n")[0] -replace '^###\s+', ''
        $id = ($head -split '\s+', 2)[0]
        $name = if (($head -split '\s+', 2).Count -gt 1) { ($head -split '\s+', 2)[1] } else { '' }
        $removedAs = Get-Field $item 'Removed'
        if ($removedAs) {
            # an object the legacy code no longer has: its id stays, listed apart (UPDATE: entries keep their ids)
            $index.Add(($id, $slice, 'REMOVED', $name, '', '') -join "`t")
            $removed.Add("- ``$id`` $name ($slice): $removedAs")
            continue
        }
        $cat = (Get-Field $item 'Category').ToUpperInvariant() -replace '[^A-Z].*$', ''
        $loc = Get-Field $item 'Location'
        $flags = Get-Field $item 'Flags'
        $index.Add(($id, $slice, $cat, $name, $loc, $flags -replace "`t", ' ') -join "`t")
        if ($byCat.ContainsKey($cat)) { $byCat[$cat].Add($item) } else { $bad.Add("- ``$id`` ($slice): category '$((Get-Field $item 'Category'))'") }
    }
    foreach ($pair in @(@('Migrations', $migr), @('Suggestion candidates', $cand), @('Notes', $notes))) {
        $body = $sec[$pair[0]]
        if ($body -and $body.Trim()) { [void]$pair[1].AppendLine("## $slice").AppendLine($body.Trim()).AppendLine() }
    }
    $fr = $sec['Files read']
    if ($fr) {
        foreach ($m in [regex]::Matches($fr, '(?m)^-\s*`([^`]+)`\s*(.*)$')) {
            $p = $m.Groups[1].Value -replace '\\', '/'
            if (-not $filesRead.ContainsKey($p)) { $filesRead[$p] = @() }
            $filesRead[$p] += "$slice ($($m.Groups[2].Value.Trim()))"
        }
    }
}

# category files
foreach ($k in $categories.Keys) {
    $c = $categories[$k]
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("# $($c.Title)").AppendLine()
    [void]$sb.AppendLine("Inventory of Krowi_AchievementFilter at commit ``19ea0037`` (first written at ``71729da4``), category ``$k``. Generated by ``Merge-Inventory.ps1`` from ``slices/*.md``; edit the slices, not this file. Entry ids are ``<slice>-<number>``; the slices are listed in ``SUMMARY.md``.").AppendLine()
    [void]$sb.AppendLine("$($byCat[$k].Count) entries.").AppendLine()
    foreach ($e in $byCat[$k]) { [void]$sb.AppendLine($e).AppendLine() }
    [IO.File]::WriteAllText((Join-Path $dir $c.File), $sb.ToString().TrimEnd())
}
[IO.File]::WriteAllText((Join-Path $work 'index.tsv'), ($index -join "`r`n"))
[IO.File]::WriteAllText((Join-Path $work 'migrations-raw.md'), $migr.ToString())
[IO.File]::WriteAllText((Join-Path $work 'candidates-raw.md'), $cand.ToString())
[IO.File]::WriteAllText((Join-Path $work 'notes-raw.md'), $notes.ToString())

# checks
$chk = New-Object System.Text.StringBuilder
[void]$chk.AppendLine('# Merge checks').AppendLine()
[void]$chk.AppendLine("Slices present: $($present -join ', ')").AppendLine()
[void]$chk.AppendLine('## Counts per category').AppendLine()
foreach ($k in $categories.Keys) { [void]$chk.AppendLine("- $k : $($byCat[$k].Count)") }
[void]$chk.AppendLine().AppendLine('## Entries without a valid category').AppendLine()
if ($bad.Count) { $bad | ForEach-Object { [void]$chk.AppendLine($_) } } else { [void]$chk.AppendLine('none') }
[void]$chk.AppendLine().AppendLine('## Entries removed since 71729da4 (ids kept, in no category file)').AppendLine()
if ($removed.Count) { $removed | ForEach-Object { [void]$chk.AppendLine($_) } } else { [void]$chk.AppendLine('none') }

# coverage
[void]$chk.AppendLine().AppendLine('## Coverage: listed files not in any Files read').AppendLine()
$missing = 0
foreach ($lf in Get-ChildItem $sliceDir -Filter '*.files.txt') {
    $s = $lf.Name -replace '\.files\.txt$', ''
    if ($present -notcontains $s) { [void]$chk.AppendLine("- slice $s has no output yet"); continue }
    foreach ($p in (Get-Content $lf.FullName | Where-Object { $_ })) {
        if (-not $filesRead.ContainsKey($p)) { [void]$chk.AppendLine("- ``$p`` ($s)"); $missing++ }
    }
}
if (-not $missing) { [void]$chk.AppendLine('none') }
[void]$chk.AppendLine().AppendLine('## Coverage: files read by more than one slice').AppendLine()
$multi = $filesRead.GetEnumerator() | Where-Object { $_.Value.Count -gt 1 } | Sort-Object Name
if ($multi) { $multi | ForEach-Object { [void]$chk.AppendLine("- ``$($_.Name)``: $($_.Value -join '; ')") } } else { [void]$chk.AppendLine('none') }

# citations
$lineCount = @{}
function Get-LineCount([string]$rel) {
    if (-not $lineCount.ContainsKey($rel)) {
        $full = Join-Path $root ($rel -replace '/', '\')
        $lineCount[$rel] = if (Test-Path -LiteralPath $full -PathType Leaf) { ([IO.File]::ReadAllLines($full)).Count } else { -1 }
    }
    $lineCount[$rel]
}
$allShipped = foreach ($lf in Get-ChildItem $sliceDir -Filter '*.files.txt') { Get-Content $lf.FullName | Where-Object { $_ } }
$byBase = @{}
foreach ($p in $allShipped) { $b = ($p -split '/')[-1]; if (-not $byBase.ContainsKey($b)) { $byBase[$b] = @() }; $byBase[$b] += $p }
$ambiguous = New-Object System.Collections.Generic.List[string]
$text = $allText.ToString()
$cites = [regex]::Matches($text, '([A-Za-z0-9_\-./\\]+\.(?:lua|xml|toc)):(\d+)(?:-(\d+))?')
$badCites = New-Object System.Collections.Generic.List[string]
$covered = @{}
foreach ($m in $cites) {
    $rel = $m.Groups[1].Value -replace '\\', '/' -replace '^\./', ''
    if ($rel -notmatch '/' -and (Get-LineCount $rel) -lt 0) {
        # a bare file name, cited after its full path: resolve it when exactly one shipped file has that name
        if ($byBase.ContainsKey($rel) -and $byBase[$rel].Count -eq 1) { $rel = $byBase[$rel][0] }
        elseif ($byBase.ContainsKey($rel)) { $ambiguous.Add("- ``$($m.Value)``: $($byBase[$rel].Count) shipped files have this name"); continue }
    }
    elseif ((Get-LineCount $rel) -lt 0) {
        # a partial path (Frame/FrameMixin.lua): resolve it when exactly one shipped file ends with it
        $hits = @($allShipped | Where-Object { $_.EndsWith('/' + $rel) })
        if ($hits.Count -eq 1) { $rel = $hits[0] }
    }
    $a = [int]$m.Groups[2].Value
    $b = if ($m.Groups[3].Success) { [int]$m.Groups[3].Value } else { $a }
    $n = Get-LineCount $rel
    if ($n -lt 0) { $badCites.Add("- ``$($m.Value)``: no such file") }
    elseif ($b -gt $n -or $a -lt 1 -or $b -lt $a) { $badCites.Add("- ``$($m.Value)``: file has $n lines") }
    else {
        if (-not $covered.ContainsKey($rel)) { $covered[$rel] = New-Object System.Collections.Generic.List[int[]] }
        $covered[$rel].Add(@($a, $b))
    }
}
[void]$chk.AppendLine().AppendLine("## Citations that do not resolve ($($badCites.Count) of $($cites.Count))").AppendLine()
if ($badCites.Count) { $badCites | Sort-Object -Unique | ForEach-Object { [void]$chk.AppendLine($_) } } else { [void]$chk.AppendLine('none') }
[void]$chk.AppendLine().AppendLine("## Citations by a bare file name several shipped files share ($($ambiguous.Count), not checked)").AppendLine()
if ($ambiguous.Count) { $ambiguous | Sort-Object -Unique | ForEach-Object { [void]$chk.AppendLine($_) } } else { [void]$chk.AppendLine('none') }

# floors: every registration line in shipped code should fall inside some citation
$shipped = foreach ($lf in Get-ChildItem $sliceDir -Filter '*.files.txt') { Get-Content $lf.FullName | Where-Object { $_ } }
$patterns = [ordered]@{
    RegisterEvent    = 'RegisterEvent\s*\(|RegisterUnitEvent\s*\('
    hooksecurefunc   = 'hooksecurefunc\s*\('
    HookScript       = ':HookScript\s*\('
    SetScript        = ':SetScript\s*\(\s*["'']On(Event|Update)'
    CreateFrame      = 'CreateFrame\s*\('
    SlashCommand     = 'SLASH_[A-Z0-9_]+\s*='
    Timer            = 'C_Timer\.(NewTicker|NewTimer|After)\s*\('
    SavedVariable    = 'KrowiAF_(DebugTable|Settings|Options|SavedData|Filters|SearchOptions|Achievements|MapVerifier)\b'
}
[void]$chk.AppendLine().AppendLine('## Floors: occurrences in shipped code and how many lines an entry cites').AppendLine()
[void]$chk.AppendLine('Third-party libraries (LibDeflate, LibSerialize, LibDBIcon, CallbackHandler, LibDataBroker, MetaLua, AceLocale, LibStub) are counted but not listed.').AppendLine()
$uncitedAll = New-Object System.Text.StringBuilder
foreach ($p in $patterns.Keys) {
    $total = 0; $hit = 0
    $uncited = New-Object System.Collections.Generic.List[string]
    foreach ($rel in $shipped) {
        $full = Join-Path $root ($rel -replace '/', '\')
        if (-not (Test-Path -LiteralPath $full)) { continue }
        $lines = [IO.File]::ReadAllLines($full)
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match $patterns[$p] -and $lines[$i] -notmatch '^\s*--') {
                $total++
                $ln = $i + 1
                $ok = $false
                if ($covered.ContainsKey($rel)) { foreach ($r in $covered[$rel]) { if ($ln -ge $r[0] - 2 -and $ln -le $r[1] + 2) { $ok = $true; break } } }
                if ($ok) { $hit++ }
                elseif ($rel -notmatch '^Libs/(LibDeflate|LibSerialize|LibDBIcon|CallbackHandler|LibDataBroker|MetaLua|Krowi_Util/Libs)/') { $uncited.Add("- ``${rel}:$ln`` $($lines[$i].Trim())") }
            }
        }
    }
    [void]$chk.AppendLine("- $p : $total occurrences, $hit within 2 lines of a citation")
    if ($uncited.Count) { [void]$uncitedAll.AppendLine("### $p ($($uncited.Count))").AppendLine(); $uncited | ForEach-Object { [void]$uncitedAll.AppendLine($_) }; [void]$uncitedAll.AppendLine() }
}
[void]$chk.AppendLine().AppendLine('## Floors: uncited lines in addon and Krowi library code').AppendLine()
[void]$chk.AppendLine($uncitedAll.ToString())
[IO.File]::WriteAllText((Join-Path $work 'checks.md'), $chk.ToString().TrimEnd())

foreach ($k in $categories.Keys) { '{0,-10} {1,5}' -f $k, $byCat[$k].Count }
"invalid category: $($bad.Count); coverage gaps: $missing; bad citations: $($badCites.Count) of $($cites.Count)"
"written: $dir\*.md and $work"