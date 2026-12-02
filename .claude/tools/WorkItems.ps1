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

function Get-WorkItemFindings([string]$WorkRoot, [string]$RelPrefix) {
    if (-not (Test-Path -LiteralPath $WorkRoot)) { return }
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
    }
}