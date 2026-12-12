<#
.SYNOPSIS
    The work-items rule of Check-Repo.ps1, as a function its fixtures can run (Test-WorkItems.ps1).

    Get-WorkItemFindings <workRoot> <relPrefix> returns one object per finding (Folder, Path, Line, Message) for the
    work folders under <workRoot>; Path is <relPrefix>/<folder>/<file>. An _-prefixed folder is not a work item.

    Two shapes (docs/sdlc-playbook.md):
    - brief: brief.md and, from the build on, plan.md, from the global ai-native-sdlc skill's templates/;
    - old: intent.md, spec.md and plan.md, in the folders from before 2026-11-30, whose kit templates are gone.
#>

$script:WorkItemShapes = @{
    brief = [ordered]@{
        'brief.md' = @{ Title = '# Brief: '; Status = 'Status: (draft|signed|done)\b'; StatusText = "'Status: draft', 'Status: signed (<who>, <date>)' or 'Status: done'"
            Headings = @('What you want and why', 'Done when', 'Decisions', 'Rollout', 'Undo', 'Areas of concern', 'Needs you', 'Out of scope') }
        'plan.md'  = @{ Title = '# Plan: '; Status = 'Status: (draft|accepted|done)\b'; StatusText = "'Status: draft', 'Status: accepted' or 'Status: done'"
            Headings = @('Files that change', 'Order of work', 'Risks', 'Proof', 'Follow-ups') }
    }
    old   = [ordered]@{
        'intent.md' = @{ Title = '# Intent: '; Status = 'Status: (draft|accepted|done)\b'; StatusText = "'Status: draft', 'Status: accepted' or 'Status: done'"
            Headings = @('Problem', 'Proposed outcome', 'Affected users and systems', 'Constraints', 'Open questions') }
        'spec.md'   = @{ Title = '# Spec: '; Status = 'Status: (draft|accepted|done)\b'; StatusText = "'Status: draft', 'Status: accepted' or 'Status: done'"
            Headings = @('Requirements', 'Design', 'Areas of concern', 'Verification', 'Decision') }
        'plan.md'   = @{ Title = '# Plan: '; Status = 'Status: (draft|accepted|done)\b'; StatusText = "'Status: draft', 'Status: accepted' or 'Status: done'"
            Headings = @('Files that change', 'Order of work', 'Risks', 'Proof') }
    }
}

# The brief check and the review findings table (the global ai-native-sdlc skill, stages 2 and 5) are checked in the
# folders dated from the day the skill took them in (claude-global #2, merged 2026-12-12,
# docs/work/2026-12-12-cold-start-gaps); older folders keep their shape
$script:LessonRulesFrom = '2026-12-12'

# The lines of one '## <name>' section, up to the next '## ' heading
function Get-WorkItemSection([string[]]$Lines, [string]$Name) {
    $start = [Array]::IndexOf($Lines, "## $Name")
    if ($start -lt 0) { return , @() }
    $section = for ($i = $start + 1; $i -lt $Lines.Count -and -not $Lines[$i].StartsWith('## '); $i++) { $Lines[$i] }
    , @($section)
}

# Why a review finding's lesson cell names no lesson, or $null when it does: the file it went to (repo-relative, or a
# Markdown link relative to the plan), '<Repo>: <path>' for another repo, or 'none: <why>'
function Test-WorkItemLesson([string]$Cell, [string]$RepoRoot, [string]$PlanDir) {
    $lesson = $Cell.Replace('`', '').Trim()
    if ($lesson -cmatch '^none:\s*\S') { return $null }
    if (-not $lesson -or $lesson -cmatch '^none:') { return 'names no lesson: the file it went to, `<Repo>: <path>` for another repo, or `none: <why>` (the ai-native-sdlc skill, stage 5)' }
    $link = [regex]::Match($lesson, '\[[^\]]*\]\(([^)#\s]+)')
    if ($link.Success) {
        $target = $link.Groups[1].Value
        if ($target -match '^https?://') { return $null }
        $path = [IO.Path]::Combine($PlanDir, $target)
    }
    elseif ($lesson -cmatch '^[A-Za-z][\w.-]*:\s+\S*[/.]\S') { return $null }   # <Repo>: <path>, another repo's file, not checked here
    else {
        $target = ($lesson -split '[\s,]', 2)[0] -replace ':\d+$', ''
        $path = [IO.Path]::Combine($RepoRoot, $target)
    }
    if (Test-Path -LiteralPath $path) { return $null }
    "names $target, which does not exist"
}

function Get-WorkItemFindings([string]$WorkRoot, [string]$RelPrefix, [string]$RepoRoot) {
    if (-not (Test-Path -LiteralPath $WorkRoot)) { return }
    if (-not $RepoRoot) { $RepoRoot = Split-Path (Split-Path ([IO.Path]::GetFullPath($WorkRoot))) }
    foreach ($dir in Get-ChildItem -LiteralPath $WorkRoot -Directory | Where-Object { -not $_.Name.StartsWith('_') }) {
        $dirRel = "$RelPrefix/$($dir.Name)"
        $has = { param($name) Test-Path -LiteralPath (Join-Path $dir.FullName $name) }
        $kind = if (& $has 'brief.md') { 'brief' } elseif (& $has 'intent.md') { 'old' } else { 'brief' }
        $where = if ($kind -eq 'brief') { "template: the ai-native-sdlc skill's templates/" } else { 'the shape of the folders from before 2026-11-30' }
        $shape = $script:WorkItemShapes[$kind]
        $present = @($shape.Keys | Where-Object { & $has $_ })
        $anchor = if ($present.Count) { "$dirRel/$($present[0])" } else { $dirRel }
        $finding = { param($path, $line, $message) [pscustomobject]@{ Folder = $dir.Name; Path = $path; Line = $line; Message = $message } }

        if ($dir.Name -cnotmatch '^(\d+|\d{4}-\d{2}-\d{2})-[a-z0-9]+(-[a-z0-9]+)*$') {
            & $finding $anchor 1 "work folder '$($dir.Name)' is not named <issue>-<slug> or <yyyy-mm-dd>-<slug> with a lower-case slug"
        }
        if ($kind -eq 'brief' -and -not (& $has 'brief.md')) {
            & $finding $anchor 1 "work folder has no brief.md; every work item starts with one (template: the ai-native-sdlc skill's templates/brief.md; folders from before 2026-11-30 start with intent.md)"
        }
        foreach ($stale in @('intent.md', 'spec.md')) {
            if ($kind -eq 'brief' -and (& $has $stale)) {
                & $finding "$dirRel/$stale" 1 "$stale does not belong in a brief.md folder; the brief replaces intent.md and spec.md (docs/sdlc-playbook.md)"
            }
        }
        if ($kind -eq 'old' -and $dir.Name -match '^(\d{4}-\d{2}-\d{2})-' -and [string]::CompareOrdinal($Matches[1], '2026-11-30') -ge 0) {
            & $finding "$dirRel/intent.md" 1 "a work folder from 2026-11-30 on starts with brief.md, not intent.md (template: the ai-native-sdlc skill's templates/brief.md)"
        }
        if ($kind -eq 'old' -and (& $has 'plan.md') -and -not (& $has 'spec.md')) {
            & $finding "$dirRel/plan.md" 1 'plan.md without a spec.md; the design stage comes before the plan'
        }
        foreach ($name in $present) {
            $rel = "$dirRel/$name"
            $lines = @(Get-Content -LiteralPath (Join-Path $dir.FullName $name) -Encoding UTF8)
            $file = $shape[$name]
            $hint = if ($kind -eq 'brief') { "$where$name" } else { $where }
            if (-not $lines.Count -or -not $lines[0].StartsWith($file.Title)) {
                & $finding $rel 1 "first line must start with '$($file.Title.Trim())' ($hint)"
            }
            if (-not @($lines | Where-Object { $_ -cmatch $file.Status }).Count) {
                & $finding $rel 2 "no $($file.StatusText) line"
            }
            foreach ($heading in $file.Headings) {
                if ($lines -cnotcontains "## $heading") {
                    & $finding $rel 1 "missing heading '## $heading' ($hint)"
                }
            }
        }

        # From the cutoff on: a signed brief records its brief check, a done plan its review findings with their lessons.
        # The date is the folder's; an issue-numbered folder takes the first date on its brief's first lines
        if ($kind -ne 'brief' -or -not (& $has 'brief.md')) { continue }
        $briefLines = [string[]]@(Get-Content -LiteralPath (Join-Path $dir.FullName 'brief.md') -Encoding UTF8)
        $date = if ($dir.Name -match '^(\d{4}-\d{2}-\d{2})-') { $Matches[1] } else {
            $dated = @($briefLines | Select-Object -First 3 | Where-Object { $_ -match '\b\d{4}-\d{2}-\d{2}\b' } | Select-Object -First 1)
            if ($dated) { [regex]::Match($dated[0], '\b\d{4}-\d{2}-\d{2}\b').Value }
        }
        if (-not $date -or [string]::CompareOrdinal($date, $script:LessonRulesFrom) -lt 0) { continue }
        if (@($briefLines | Where-Object { $_ -cmatch '^Status: (signed|done)\b' }).Count -and
            -not @(Get-WorkItemSection $briefLines 'Decisions' | Where-Object { $_ -cmatch '^Brief check:' }).Count) {
            & $finding "$dirRel/brief.md" 1 "no 'Brief check:' line under '## Decisions': a signed brief records its brief check (the ai-native-sdlc skill, stage 2, reference/brief-tester.md)"
        }
        if (-not (& $has 'plan.md')) { continue }
        $planLines = [string[]]@(Get-Content -LiteralPath (Join-Path $dir.FullName 'plan.md') -Encoding UTF8)
        # the plan's own status line, the first one (a later mention of 'Status: done' is text, not the status)
        $status = @($planLines | Where-Object { $_ -cmatch 'Status: (draft|accepted|done)\b' } | Select-Object -First 1)
        if (-not $status -or $status[0] -cnotmatch 'Status: done\b') { continue }
        $start = [Array]::IndexOf($planLines, '## Review findings')
        if ($start -lt 0) {
            & $finding "$dirRel/plan.md" 1 "a done plan has a '## Review findings' table: each finding, where it was fixed, its lesson (the ai-native-sdlc skill, stage 5)"
            continue
        }
        $header = $true
        for ($i = $start + 1; $i -lt $planLines.Count -and -not $planLines[$i].StartsWith('## '); $i++) {
            $row = $planLines[$i].Trim()
            if (-not $row.StartsWith('|')) { continue }
            if ($header -or $row -match '^\|[\s:|-]+\|$') { $header = $false; continue }
            # cells split on unescaped pipes outside backticks; the lesson is the last cell
            $cells = @([regex]::Replace($row, '`[^`]*`', { param($m) $m.Value.Replace('|', '/') }).Trim('|') -split '(?<!\\)\|' | ForEach-Object { $_.Trim() })
            $why = Test-WorkItemLesson $(if ($cells.Count -ge 3) { $cells[-1] } else { '' }) $RepoRoot $dir.FullName
            if ($why) { & $finding "$dirRel/plan.md" ($i + 1) "review finding '$($cells[0])' $why" }
        }
    }
}