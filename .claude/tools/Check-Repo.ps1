<#
.SYNOPSIS
    Repo lint for Krowi_AchievementFilter: the mechanical rules from CLAUDE.md and .claude/rules/ that the game
    cannot check for you. Runs offline in about a second and installs nothing.

.DESCRIPTION
    Rules (severity in brackets; "changed" means modified vs HEAD or untracked):
      files-xml        [Error]   every .lua under the addon tree is registered in the .toc or a
                                 Files.xml chain; every registered file exists on disk
      section-order    [Error]   a menu sub-section that attaches to GetLastSection() loads directly after its
                                 parent section (one with a Sections table) or its sibling sub-sections
      dup-id           [Error]   an achievement ID is registered once per client
                                 (Shared counts for both Retail and Classic)
      saved-variables  [Error]   every `KrowiAF_X = KrowiAF_X or` saved variable is declared in the .toc
      lua-syntax       [Error]   every .lua parses under Lua 5.1 (the vendored interpreter)
      globals          [Error]   no assignment to an undeclared global (luac -l SETGLOBAL) other than
                                 KrowiAF*/BINDING_*/SLASH_* names and the deliberate Blizzard
                                 FrameXML overrides and API polyfills listed in Check-Repo.globals
      removed-api      [Error]   no addon file reads a Blizzard global the Retail client no longer has (luac -l
                                 GETGLOBAL against Check-Repo.removed-api); always tree-wide, because a
                                 removal breaks files nobody touched
      deprecated-api   [Error]   no addon file reads a Blizzard global that a client the .toc lists has only as a
                                 Blizzard_Deprecated* alias, or not at all (luac -l GETGLOBAL against
                                 Check-Repo.deprecated-api, which Update-DeprecatedApi.ps1 rebuilds from the
                                 wow-ui-source clones); always tree-wide; a name in removed-api is reported there only
      set-cvar         [Error]   no addon file (Tests/ included) sets a CVar: SetCVar, SetCVarBitfield, C_CVar.Set*/Reset*
      c-namespace-write [Error]  no addon file assigns into a C_* table
      blizzard-frames  [Error]   no field written on a Blizzard frame or table, no SetScript or HookScript on one, no
                                 hooksecurefunc on a Blizzard method or function, unless .claude/blizzard-api.allow lists
                                 the case with its reason; an allowlist line matching nothing is an error
      c-api            [Error]   no addon file reads a C_X.Y the Retail client lacks (the kit's list from the
                                 wow-ui-source live clone); a warning when only a newer PTR lacks it; always tree-wide.
                                 These four are the kit's (tools/blizzard-api.lua, tools/BlizzardApi.ps1), run here on
                                 the globals rule's luac listing; the kit's edit hook runs them on each edited file too
      library-names    [Error]   every library name addon code (and Libs/Libs.lua) passes to LibStub( or
                                 KROWI_LIBMAN:GetLibrary( is one a NewLibrary( call in Libs/ registers; always
                                 tree-wide, because a library rename breaks call sites nobody touched
      settings-panel-close [Error] addon code (not Tests/) never closes or hides Blizzard's Settings window
                                 (SettingsPanel:Close, :ExitWithCommit, :ExitWithoutCommit, :Hide,
                                 HideUIPanel(SettingsPanel)): each runs Blizzard's commit and key binding save, or
                                 the panel's OnHide, under the addon's taint; comments are left out
      dropped-layers   [Error]   no name in Check-Repo.dropped-layers (layers removed because they only renamed or
                                 reshaped the game's values) in addon code or tests; comments are left out
      window-refresh   [Error]   only the window's own code (Gui/, Api/API.lua) and Tests/ redraw its three frames
                                 (KrowiAF_CategoriesFrame, KrowiAF_AchievementsFrame, KrowiAF_SummaryFrame, also as addon.Windows.Today's parts:
                                 Update, ForceUpdate, OnChanged, OnShow); others fire addon.Changes; comments left out
      window-selection [Error]   SelectedCategory, SelectedAchievement and Extend are read from a window's own tab state, and
                                 no category has NotHidden or NotCollapsed any more
                                 (Gui/Windows.lua), never from a tab button; not Gui/Collections/ and Tests/Selection.lua
      window-parts     [Error]   in Gui/ and Api/API.lua no part of the achievement window is reached by its global name
                                 (the lists, the Summary, the objectives, the search box and what it makes, the filter
                                 button): a frame asks its window, addon.Windows.Of(frame); not Gui/Collections/
      progress-writer  [Error]   no earned, account-wide or tracked field on an achievement; IsWatched and IsExcluded each
                                 written in one file
      feature-boundary [Error]   the core (every own file outside Features/ and Tests/) names nothing a feature
                                 under Features/<Name>/ defines, and a feature names nothing another defines
                                 (addon.* and KrowiAF.* it assigns, KrowiAF_* globals, CreateFrame and XML names);
                                 Plugins/<Plugin>/<Name>.lua belongs to feature <Name>; always tree-wide
      feature-texts    [Error]   every text a feature's files (Features/, its Plugins/<Plugin>/<Name>.lua, Features.lua)
                                 read, as L["..."] or as a quoted enUS key in a file with an L[variable] lookup,
                                 has a line in every language
                                 (Localization/<lang>[.<Namespace>].lua or Shared.lua); "= true" counts; always tree-wide
      locale-complete  [Error]   every enUS text of a namespace has a line in each language's file of that namespace,
                                 except the keys Check-Repo.locale-skip lists (LocaleComplete.ps1, its fixtures
                                 Test-LocaleComplete.ps1); "= true" counts; always tree-wide
      locale-unused    [Error]   every enUS text is read by code: quoted outside comments, Libs/, Tests/ and the
                                 language files, or built from a prefix LocaleUnused.ps1 lists (its fixtures
                                 Test-LocaleUnused.ps1); always tree-wide
      locale-missing   [Error]   every literal key the code reads (L["..."], addon.L["..."]) has an enUS line or a
                                 Shared.lua line, so no player sees a raw key (LocaleMissing.ps1, its fixtures
                                 Test-LocaleMissing.ps1); always on
      event-clock      [Error]   the event reminder and obtainability files (Features/EventReminders/, Data/Event*.lua,
                                 Data/TemporaryObtainable.lua) never call time(): they
                                 judge times by the realm's clock, GetServerTime(), which the sources use
      background-jobs  [Error]   every job addon code starts that can run with every window closed (an OnUpdate script,
                                 a C_Timer.NewTicker, a tooltip post-call or OnTooltipSet* hook, an event registration)
                                 is listed in Check-Repo.jobs with the Tests/Memory.lua scenario that measures what it
                                 allocates, or '-' and why it does not run on its own; no stale lines; always tree-wide.
                                 Not seen: other hooksecurefunc/HookScript hooks, self-rescheduling C_Timer.After
      luarc          [Error]   .luarc.json diagnostics.globals holds exactly what the language server
                                 cannot see on its own: every entry is read by an addon file (luac -l
                                 GETGLOBAL), none is assigned by one, no duplicates, sorted ordinally
      util-flags       [Error]   every addon.Util.Is* flag or check the addon reads is defined in Libs/Krowi_Util;
                                 always tree-wide, because a removal there breaks files nobody touched
      settings-direct  [Error]   only Settings/ touches the settings' saved variables: no db.profile and no
                                 KrowiAF_Settings, KrowiAF_Options, KrowiAF_Filters or KrowiAF_SearchOptions elsewhere
                                 (whole words; comments left out); always tree-wide
      settings-keys    [Error]   every setting key a call to addon.Settings or KAF_AddDefaultValueText names is
                                 declared, and every declared key is used (literally, or through a prefix the rule
                                 lists); always tree-wide
      saved-data       [Error]   KrowiAF_SavedData, KrowiAF_Achievements, KrowiAF_DebugTable and KrowiAF_MapVerifier
                                 only through their owners (SavedVariables/; the raw tables in Settings/Migrations.lua),
                                 every key an owner call names is declared (Keys, DeclareKey), every declared key is
                                 named in its module; today's direct uses are in Check-Repo.ignore by file and key;
                                 Tests/ and comments left out; always tree-wide
      saved-data-writes [Error]  no assignment, tinsert, tremove or wipe into a record an owner handed out (Get, or
                                 what an owner function returned) outside the key's module; always tree-wide
      settings-choices [Error]   a dropdown's numbers go by name: no setting compared with a bare number, no bare
                                 number default that is no slider's (Min) unless its key is in $settingsIndexes;
                                 always tree-wide
      luals           [Warning] the Lua language server reports nothing on a tree-wide check, using the
                                 VS Code extensions sumneko.lua and ketho.wow-api when installed
                                 (about 30 s; full runs only, or -Luals; skipped when they are absent)
      data-load        [Error]   the data pipeline runs headlessly for Retail and Classic
                                 (headless/load-data.lua: builder args, patch keys, duplicate and
                                 AutoFactionSplit registrations, category/zone/tooltip references
                                 to achievements no data file registers)
      unit-tests       [Error]   the headless suites (headless/run-tests.lua, scenarios shared with the
                                 in-game /kaftest runner) behave as the scenarios' Recorded fields
                                 say; a deliberate behaviour change updates those fields in Tests/
      client-copy      [Error]   no file path under both DataAddons/Retail/ and DataAddons/Classic/ (Files.xml aside)
                                 unless Check-Repo.clientcopies lists it with a reason, never a byte-identical pair,
                                 and no achievement both clients register from their own files with the same record
                                 in both data snapshots (it belongs in Shared); always tree-wide
      category-snapshot [Error]  the category tree each client builds still matches the recorded
                                 baseline in headless/snapshots/ (headless/snapshot-categories.lua:
                                 node paths, sibling order, flags, achievement placement, orphans);
                                 an intended change is regenerated with -write and committed with
                                 the code that caused it, never absorbed silently
      data-snapshot    [Error]   the data each client builds still matches the recorded baselines in
                                 headless/snapshots/ (headless/snapshot-data.lua: per achievement the
                                 patch, faction, rewards, flags, obtainable anchors, previews, events,
                                 tooltip/transmog/pet battle entries; every zone placement; build
                                 versions, content timeline, seasons, events); an intended change is
                                 regenerated with -write and committed with the data that caused it
      lookup-placeholders [Warning] the _*.ps1 skill scripts are committed with their placeholders empty
                                 ($Ids/$Terms/$Names = @(), $Table/$Name = ""), param() defaults included
      pinned-build     [Warning] no skill or raw/ script types a game build ($build = "12..."); builds come
                                 from Krowi_ClaudeKit's tools/Get-WowBuilds.ps1
      work-items       [Warning] docs/work/<issue>-<slug>/ folders follow docs/sdlc-playbook.md (WorkItems.ps1,
                                 its fixtures Test-WorkItems.ps1): folder name; a brief.md and plan.md with
                                 the global ai-native-sdlc templates' titles, status lines and headings, or
                                 in a folder from before 2026-11-30 its intent.md, spec.md and plan.md
      instructions     [Warning] CLAUDE.md stays within 16 KB and 200 lines, each .claude/rules/*.md within 8 KB
                                 and opens with '---' frontmatter holding a paths: key; always on
      bom              [Warning] no UTF-8 byte order mark (.editorconfig: utf-8), in the addon files and in the
                                 .md and .ps1 files outside Libs/
      line-endings     [Warning] CRLF only (.editorconfig: crlf), in the same files
      semicolon        [Error]   no trailing semicolons on added .lua lines (changed files only)
      enus-autogen     [Error]   no L[...] string added above the AUTOGENTOKEN marker in any locale file;
                                 new strings go directly below its "Exported at" line
      changelog        [Warning] addon code changed without a Changelog.md entry
      kit              [Warning] Krowi_ClaudeKit was not found, so the rules that need its Lua did not run

    Warnings on changed files are promoted to Error so pre-existing debt does not block work
    while new debt does.

    The vendored Lua 5.1.5 comes from Krowi_ClaudeKit (KitPath.ps1). Without the kit (a contributor's clone) the
    rules that need no Lua still run, and the kit rule names the ones that did not.

.PARAMETER ChangedOnly
    Report only findings that involve changed files (plus the always-on structural errors).
    This is what the Stop hook uses.

.PARAMETER Luals
    Run the luals rule with -ChangedOnly too (it is always part of a full run).

.OUTPUTS
    One line per finding: <path>:<line>: [<rule>] <severity>: <message>, then a summary.
    Exit code 1 when any Error was found, else 0.

.EXAMPLE
    & ".claude\tools\Check-Repo.ps1"
    & ".claude\tools\Check-Repo.ps1" -ChangedOnly
#>
[CmdletBinding()]
param(
    [switch]$ChangedOnly,
    [switch]$Luals
)

$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent   # .claude\tools -> repo root
Set-Location $root

# The Lua rules need the kit's interpreter. Without the kit (a contributor's clone) the other rules still run, and the
# kit rule reports which did not, so a missing kit is visible without blocking every turn through the Stop hook
$kitMissing = $null
try { . (Join-Path $PSScriptRoot 'KitPath.ps1') }
catch { $kitMissing = $_.Exception.Message; $KitLua = ''; $KitLuac = ''; $KitTools = '' }

$nonAddonDirs = @('.claude', '.git', '.github', '.vscode', '_Packaging', 'raw', 'wiki', 'docs')
$findings = [System.Collections.Generic.List[object]]::new()

function Add-Finding([string]$Rule, [string]$Severity, [string]$Path, [int]$Line, [string]$Message) {
    $findings.Add([pscustomobject]@{ Rule = $Rule; Severity = $Severity; Path = $Path; Line = $Line; Message = $Message })
}
$stopwatch = [Diagnostics.Stopwatch]::StartNew()
function Write-Timing([string]$Section) {
    Write-Verbose ('{0,-16} {1,5} ms' -f $Section, $stopwatch.ElapsedMilliseconds)
    $stopwatch.Restart()
}
function ConvertTo-RelativePath([string]$full) { $full.Substring($root.Length).TrimStart('\', '/').Replace('\', '/') }
function Test-AddonPath([string]$rel) {
    $top = $rel.Split('/')[0]
    if ($top -eq $rel -and $top.StartsWith('.')) { return $false }   # root dotfiles (.editorconfig, .luarc.json) are tooling
    return -not ($nonAddonDirs -contains $top)
}

# --- Changed set -------------------------------------------------------------------------------
$changed = @{}
foreach ($p in (git diff --name-only HEAD 2>$null)) { if ($p) { $changed[$p.Replace('\', '/')] = 'modified' } }
foreach ($p in (git ls-files --others --exclude-standard 2>$null)) { if ($p) { $changed[$p.Replace('\', '/')] = 'untracked' } }

# --- Enumerate addon text files ----------------------------------------------------------------
# Skip non-addon directories up front: .claude holds agent worktrees (full repo copies) and .git is large
$allFiles = @(Get-ChildItem -Path "$root\*" -File -Include *.lua, *.xml, *.toc | ForEach-Object { ConvertTo-RelativePath $_.FullName }) +
    @(Get-ChildItem -Path $root -Directory | Where-Object { $nonAddonDirs -notcontains $_.Name } |
        Get-ChildItem -Recurse -File -Include *.lua, *.xml, *.toc | ForEach-Object { ConvertTo-RelativePath $_.FullName })
$luaFiles = @($allFiles | Where-Object { $_ -like '*.lua' })
$ownLuaFiles = @($luaFiles | Where-Object { $_ -notlike 'Libs/*' })

# --- files-xml ---------------------------------------------------------------------------------
$registered = @{}   # lower-case rel path -> "declaring file:line"
$disabled = @{}     # lower-case rel path referenced only inside an XML comment
$visitedXml = @{}
$queue = New-Object System.Collections.Generic.Queue[object]   # @{Rel; Disabled}
$tocRel = 'Krowi_AchievementFilter.toc'
$lineNo = 0
foreach ($line in Get-Content (Join-Path $root $tocRel)) {
    $lineNo++
    $t = ($line -replace '#.*$', '') -replace '\[.*?\]', ''
    $t = $t.Trim()
    if (-not $t) { continue }
    $rel = $t.Replace('\', '/')
    $registered[$rel.ToLower()] = "${tocRel}:$lineNo"
    if ($rel -like '*.xml') { $queue.Enqueue(@{ Rel = $rel; Disabled = $false }) }
}
$fileRefPattern = '<(Script|Include)\s+file\s*=\s*["' + "'" + ']([^"' + "'" + ']+)["' + "'" + ']'
while ($queue.Count -gt 0) {
    $item = $queue.Dequeue()
    $xmlRel = $item.Rel
    if ($visitedXml.ContainsKey($xmlRel.ToLower())) { continue }
    $visitedXml[$xmlRel.ToLower()] = $true
    $xmlFull = Join-Path $root $xmlRel
    if (-not (Test-Path -LiteralPath $xmlFull)) { continue }   # reported below as missing
    $xmlDir = [IO.Path]::GetDirectoryName($xmlRel).Replace('\', '/')
    $content = Get-Content -Raw -LiteralPath $xmlFull
    # A reference inside an XML comment, or anywhere below a commented-out Include, is a
    # deliberately disabled file, not a forgotten one
    foreach ($c in [regex]::Matches($content, '<!--.*?-->', 'Singleline')) {
        foreach ($m in [regex]::Matches($c.Value, $fileRefPattern)) {
            $fileRel = $m.Groups[2].Value.Replace('\', '/')
            $rel = if ($xmlDir) { "$xmlDir/$fileRel" } else { $fileRel }
            $disabled[$rel.ToLower()] = $true
            if ($rel -like '*.xml') { $queue.Enqueue(@{ Rel = $rel; Disabled = $true }) }
        }
    }
    $content = [regex]::Replace($content, '<!--.*?-->', { param($m) ' ' * $m.Length }, 'Singleline')
    foreach ($m in [regex]::Matches($content, $fileRefPattern)) {
        $fileRel = $m.Groups[2].Value.Replace('\', '/')
        $rel = if ($xmlDir) { "$xmlDir/$fileRel" } else { $fileRel }
        if ($item.Disabled) {
            $disabled[$rel.ToLower()] = $true
        }
        else {
            $declLine = ($content.Substring(0, $m.Index) -split "`n").Count
            if (-not $registered.ContainsKey($rel.ToLower())) { $registered[$rel.ToLower()] = "${xmlRel}:$declLine" }
        }
        if ($rel -like '*.xml') { $queue.Enqueue(@{ Rel = $rel; Disabled = $item.Disabled }) }
    }
}
foreach ($kv in $registered.GetEnumerator()) {
    $full = Join-Path $root $kv.Key
    if (-not (Test-Path -LiteralPath $full)) {
        $decl = $kv.Value -split ':'
        Add-Finding 'files-xml' 'Error' $decl[0] ([int]$decl[1]) "registered file does not exist: $($kv.Key)"
    }
}
foreach ($rel in $ownLuaFiles) {
    if (-not $registered.ContainsKey($rel.ToLower()) -and -not $disabled.ContainsKey($rel.ToLower())) {
        $sev = if ($changed.ContainsKey($rel)) { 'Error' } else { 'Warning' }
        Add-Finding 'files-xml' $sev $rel 1 'not registered in the .toc or any Files.xml chain, so it never loads'
    }
}

Write-Timing 'files-xml'

# --- Read every file once ----------------------------------------------------------------------
$fileBytes = @{}
foreach ($rel in $allFiles) { $fileBytes[$rel] = [IO.File]::ReadAllBytes((Join-Path $root $rel)) }
Write-Timing 'read'

# --- bom / line-endings ------------------------------------------------------------------------
# Also the Markdown and PowerShell files, which no other rule reads; listed through git, so the gitignored worktrees
# under .claude\ (full repo copies) stay out
$docFiles = @(git ls-files --cached --others --exclude-standard -- '*.md' '*.ps1' 2>$null |
    Where-Object { $_ -and $_ -notlike 'Libs/*' -and (Test-Path -LiteralPath (Join-Path $root $_)) })
foreach ($rel in @($allFiles) + $docFiles) {
    if ($rel -like 'Libs/*') { continue }
    $b = $fileBytes[$rel]
    if ($null -eq $b) { $b = [IO.File]::ReadAllBytes((Join-Path $root $rel)) }
    $sev = if ($changed.ContainsKey($rel)) { 'Error' } else { 'Warning' }
    if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) {
        Add-Finding 'bom' $sev $rel 1 'file starts with a UTF-8 byte order mark; .editorconfig says plain utf-8'
    }
    $text = [Text.Encoding]::UTF8.GetString($b)
    $lf = [regex]::Matches($text, '(?<!\r)\n').Count
    $crlf = [regex]::Matches($text, "`r`n").Count
    if ($lf -gt 0) {
        $what = if ($crlf -gt 0) { "mixed line endings ($lf LF, $crlf CRLF)" } else { 'LF line endings' }
        Add-Finding 'line-endings' $sev $rel 1 "$what; .editorconfig says crlf"
    }
}

Write-Timing 'bom/line-endings'

# --- section-order: a sub-section attaches to whatever section loaded just before it ---------------
# A menu sub-section registers with tinsert(<menu>:GetLastSection().Sections, section), so the section loaded right before
# it in its Files.xml, or before a run of such sub-sections, must be the parent that owns a Sections table. Anything
# loaded in between becomes the "last section" and the sub-section fails to load (docs/work/2026-10-11-achievement-guides).
$scriptPattern = '<Script\s+file\s*=\s*["' + "'" + ']([^"' + "'" + ']+\.lua)["' + "'" + ']'
$relByLower = @{}
foreach ($rel in $fileBytes.Keys) { $relByLower[$rel.ToLower()] = $rel }
foreach ($xmlRel in ($allFiles | Where-Object { $_ -like '*.xml' -and $_ -notlike 'Libs/*' })) {
    $content = [regex]::Replace([Text.Encoding]::UTF8.GetString($fileBytes[$xmlRel]), '<!--.*?-->', { param($m) ' ' * $m.Length }, 'Singleline')
    $xmlDir = [IO.Path]::GetDirectoryName($xmlRel).Replace('\', '/')
    $parent = $null   # the last script loaded that is not itself a sub-section
    foreach ($m in [regex]::Matches($content, $scriptPattern)) {
        $luaRel = if ($xmlDir) { "$xmlDir/$($m.Groups[1].Value.Replace('\', '/'))" } else { $m.Groups[1].Value }
        $luaKey = $relByLower[$luaRel.ToLower()]
        if (-not $luaKey) { continue }   # files-xml reports a missing file
        $luaText = [Text.Encoding]::UTF8.GetString($fileBytes[$luaKey])
        if ($luaText -notmatch ':GetLastSection\(\)\.Sections') {   # the call, not the menu's own definition
            $parent = @{ Rel = $luaKey; HasSections = $luaText -match '\bSections\s*=\s*\{' }
            continue
        }
        if (-not $parent -or -not $parent.HasSections) {
            $line = ($content.Substring(0, $m.Index) -split "`n").Count
            $what = if ($parent) { "$($parent.Rel), which has no Sections table" } else { 'nothing' }
            Add-Finding 'section-order' 'Error' $xmlRel $line "$luaKey attaches to GetLastSection(), but the script loaded before it is $what; keep a sub-section directly after its parent section (or after its sibling sub-sections), or it fails to load"
        }
    }
}

Write-Timing 'section-order'

# --- dup-id ------------------------------------------------------------------------------------
$idOccurrences = @{}   # id -> list of @{Client; Path; Line}
foreach ($rel in ($ownLuaFiles | Where-Object { $_ -like 'DataAddons/*' -and [IO.Path]::GetFileName($_) -like 'AchievementData*.lua' })) {
    $client = if ($rel -like 'DataAddons/Shared/*') { 'Shared' } elseif ($rel -like 'DataAddons/Retail/*') { 'Retail' } else { 'Classic' }
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    $code = [regex]::Replace($text, '--[^\r\n]*', '')   # drop line comments, keep line structure
    foreach ($m in [regex]::Matches($code, '\bAch\((\d+)\)')) {
        $id = [int]$m.Groups[1].Value
        if (-not $idOccurrences.ContainsKey($id)) { $idOccurrences[$id] = [System.Collections.Generic.List[object]]::new() }
        $idOccurrences[$id].Add(@{ Client = $client; Path = $rel; Code = $code; Index = $m.Index })
    }
}
function Get-LineNumber($occurrence) { ([regex]::Matches($occurrence.Code.Substring(0, $occurrence.Index), "`n")).Count + 1 }
foreach ($kv in $idOccurrences.GetEnumerator()) {
    $occ = $kv.Value
    if ($occ.Count -lt 2) { continue }
    foreach ($side in 'Retail', 'Classic') {
        $onSide = @($occ | Where-Object { $_.Client -eq 'Shared' -or $_.Client -eq $side })
        if ($onSide.Count -gt 1) {
            $others = ($onSide | Select-Object -Skip 1 | ForEach-Object { "$($_.Path):$(Get-LineNumber $_)" }) -join ', '
            Add-Finding 'dup-id' 'Error' $onSide[0].Path (Get-LineNumber $onSide[0]) "achievement $($kv.Key) is registered more than once for $side (also at $others); the runtime asserts on this"
        }
    }
}

Write-Timing 'dup-id'

# --- client-copy: data a client tree copies from the other client lives once in Shared ----------------------------
# Classic carried byte-identical copies of Retail's tooltip data and drifted copies of its tab trees until a fix in one
# copy no longer reached the other (docs/work/2026-12-06-classic-data-shared). A file path present under both
# DataAddons/Retail/ and DataAddons/Classic/ (Files.xml aside) is listed in Check-Repo.clientcopies with the reason both
# clients need their own; a byte-identical pair is never allowed. An achievement both clients register from their own
# files with the same record in both data snapshots belongs in Shared too (migrate-to-shared).
$copiesRel = '.claude/tools/Check-Repo.clientcopies'
$copyEntries = @{}
$copiesFile = Join-Path $root $copiesRel
if (Test-Path -LiteralPath $copiesFile) {
    $lineNo = 0
    foreach ($line in Get-Content -LiteralPath $copiesFile) {
        $lineNo++
        $code = ($line -replace '#.*$', '').Trim()
        if (-not $code) { continue }
        if ($line -notmatch '#\s*\S') { Add-Finding 'client-copy' 'Error' $copiesRel $lineNo "'$code' needs a # comment saying why both clients keep their own copy" }
        $copyEntries[$code] = [pscustomobject]@{ Line = $lineNo; Used = $false }
    }
}
foreach ($rel in ($allFiles | Where-Object { $_ -like 'DataAddons/Retail/*' -and [IO.Path]::GetFileName($_) -ne 'Files.xml' })) {
    $sub = $rel.Substring('DataAddons/Retail/'.Length)
    $other = "DataAddons/Classic/$sub"
    if (-not $fileBytes.ContainsKey($other)) { continue }
    if ([Linq.Enumerable]::SequenceEqual([byte[]]$fileBytes[$rel], [byte[]]$fileBytes[$other])) {
        Add-Finding 'client-copy' 'Error' $other 1 "byte-identical to $rel; keep it once under DataAddons/Shared/ and register it in the Shared Files.xml"
    }
    elseif ($copyEntries.ContainsKey($sub)) { $copyEntries[$sub].Used = $true }
    else {
        Add-Finding 'client-copy' 'Error' $other 1 "$rel has the same path; share what both clients have in DataAddons/Shared/, or list '$sub' in $copiesRel with the reason each client keeps its own"
    }
}
foreach ($kv in $copyEntries.GetEnumerator()) {
    if (-not $kv.Value.Used) { Add-Finding 'client-copy' 'Error' $copiesRel $kv.Value.Line "'$($kv.Key)' is no longer a pair of different files under DataAddons/Retail/ and DataAddons/Classic/; remove the line" }
}
$snapshotRecords = @{}
foreach ($side in 'Retail', 'Classic') {
    $snapPath = Join-Path $root ".claude\tools\headless\snapshots\Achievements.$side.txt"
    $snapshotRecords[$side] = @{}
    if (Test-Path -LiteralPath $snapPath) {
        foreach ($line in [IO.File]::ReadAllLines($snapPath)) { if ($line -match '^ACH (\d+) ') { $snapshotRecords[$side][[int]$Matches[1]] = $line } }
    }
}
foreach ($kv in $idOccurrences.GetEnumerator()) {
    $retailOcc = @($kv.Value | Where-Object { $_.Client -eq 'Retail' })
    $classicOcc = @($kv.Value | Where-Object { $_.Client -eq 'Classic' })
    if (-not $retailOcc.Count -or -not $classicOcc.Count) { continue }
    $retailRecord = $snapshotRecords['Retail'][$kv.Key]
    # the same built record and the same source entry (comments are already gone from Code), so a builder field the
    # snapshot does not print cannot make two different entries look the same
    $entryOf = { param($o) $rest = $o.Code.Substring($o.Index); ($rest -split "`n", 2)[0].Trim() }
    if ($retailRecord -and $retailRecord -ceq $snapshotRecords['Classic'][$kv.Key] -and (& $entryOf $retailOcc[0]) -ceq (& $entryOf $classicOcc[0])) {
        Add-Finding 'client-copy' 'Error' $classicOcc[0].Path (Get-LineNumber $classicOcc[0]) "achievement $($kv.Key) is registered by both clients' own files with the same record in both data snapshots; move it to the Shared file with migrate-to-shared (also at $($retailOcc[0].Path):$(Get-LineNumber $retailOcc[0]))"
    }
}

Write-Timing 'client-copy'

# --- category-node-shape -----------------------------------------------------------------------
# A V1 category node is { [id,] <name>, [canMerge,] <children...> }. A boolean in the first slot
# matches no branch of ParseChildData (Api/CategoryDataApi.lua) and there is no else, so the node
# and every achievement under it is dropped in silence, with the data load still reporting success.
foreach ($rel in ($ownLuaFiles | Where-Object { $_ -like 'DataAddons/*' -and [IO.Path]::GetFileName($_) -like 'CategoryData*.lua' })) {
    $lines = [Text.Encoding]::UTF8.GetString($fileBytes[$rel]) -split "`r?`n"
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -notmatch '^\s*(true|false),\s*$') { continue }
        if ($lines[$i - 1] -match '\{\s*(--.*)?$') {
            Add-Finding 'category-node-shape' 'Error' $rel ($i + 1) 'category node starts with a boolean; canMerge comes after the name ({ name, true, ... }). As written ParseChildData matches no branch and drops the node and every achievement under it'
        }
    }
}

Write-Timing 'category-node-shape'

# --- saved-variables ---------------------------------------------------------------------------
$tocText = [Text.Encoding]::UTF8.GetString($fileBytes[$tocRel])
$declared = @{}
foreach ($m in [regex]::Matches($tocText, '(?m)^## SavedVariables(?:PerCharacter)?:\s*(.+)$')) {
    foreach ($name in ($m.Groups[1].Value -split ',')) { $declared[$name.Trim()] = $true }
}
foreach ($rel in $ownLuaFiles) {
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    foreach ($m in [regex]::Matches($text, '(?m)^[ \t]*(KrowiAF_\w+)[ \t]*=[ \t]*\1[ \t]+or\b')) {
        if (-not $declared.ContainsKey($m.Groups[1].Value)) {
            $n = ([regex]::Matches($text.Substring(0, $m.Index), "`n")).Count + 1
            Add-Finding 'saved-variables' 'Error' $rel $n "$($m.Groups[1].Value) is initialised like a saved variable but is not in the .toc ## SavedVariables line, so it is lost on logout"
        }
    }
}

Write-Timing 'saved-variables'

# --- lua-syntax --------------------------------------------------------------------------------
$lua = $KitLua
$checker = if ($KitTools) { Join-Path $KitTools 'lua51\check-syntax.lua' } else { '' }
if ($lua -and $checker -and (Test-Path $lua) -and (Test-Path $checker)) {
    $targets = @(if ($ChangedOnly) { $luaFiles | Where-Object { $changed.ContainsKey($_) } } else { $luaFiles })
    if ($targets.Count -gt 0) {
        $ErrorActionPreference = 'Continue'
        $out = ($targets -join "`n") | & $lua $checker - 2>&1 | ForEach-Object { "$_" }
        $ErrorActionPreference = 'Stop'
        foreach ($line in $out) {
            $m = [regex]::Match($line, '^(.*?):(\d+): (.*)$')
            if ($m.Success) { Add-Finding 'lua-syntax' 'Error' $m.Groups[1].Value ([int]$m.Groups[2].Value) $m.Groups[3].Value }
        }
    }
}
elseif (-not $kitMissing) {
    Add-Finding 'lua-syntax' 'Error' '.claude/tools/KitPath.ps1' 1 "the kit's lua51\check-syntax.lua is missing under $KitTools, syntax not checked"
}

Write-Timing 'lua-syntax'

# --- globals: no accidental writes to the global environment -----------------------------------
# luac -l lists one SETGLOBAL per assignment to an undeclared name. Anything that is not a KrowiAF*/
# BINDING_*/SLASH_* name and not listed in Check-Repo.globals ("<path glob> <name glob>") is a leak,
# or a Blizzard override nobody has owned up to. Vendored Libs are not ours to lint.
$luac = $KitLuac
if ($luac -and (Test-Path $luac)) {
    $allowGlobals = @()
    $allowFile = Join-Path $PSScriptRoot 'Check-Repo.globals'
    if (Test-Path $allowFile) {
        foreach ($line in Get-Content $allowFile) {
            $t = ($line -replace '#.*$', '').Trim()
            if ($t -match '^(\S+)\s+(\S+)$') { $allowGlobals += @{ Path = $Matches[1]; Name = $Matches[2] } }
        }
    }
    # Every addon file is listed even with -ChangedOnly (about a second): the luarc rule below needs the
    # tree-wide read/write sets. Findings are still only raised for the target files.
    $targetSet = @{}
    foreach ($rel in @(if ($ChangedOnly) { $ownLuaFiles | Where-Object { $changed.ContainsKey($_) } } else { $ownLuaFiles })) { $targetSet[$rel] = $true }
    # Lua names are case-sensitive (AchievementFrameFilterDropdown and ...DropDown are two globals), PowerShell hashtables are not
    # removed-api: Blizzard globals the Retail client no longer has ("<name> <version>" in Check-Repo.removed-api).
    # Checked in every addon file even with -ChangedOnly: a removal breaks files nobody touched.
    $removedApi = [hashtable]::new([StringComparer]::Ordinal)
    $removedFile = Join-Path $PSScriptRoot 'Check-Repo.removed-api'
    if (Test-Path $removedFile) {
        foreach ($line in Get-Content $removedFile) {
            $t = ($line -replace '#.*$', '').Trim()
            if ($t -match '^(\S+)\s+(\S+)$') { $removedApi[$Matches[1]] = $Matches[2] }
        }
    }
    # deprecated-api: Blizzard globals a client the .toc lists has only as a deprecated alias, or not at all
    # ("<name> <replacement or -> <client>=<state>,..." in Check-Repo.deprecated-api, generated by
    # Update-DeprecatedApi.ps1). Checked in every addon file even with -ChangedOnly, like removed-api.
    $deprecatedApi = [hashtable]::new([StringComparer]::Ordinal)
    $deprecatedFile = Join-Path $PSScriptRoot 'Check-Repo.deprecated-api'
    if (Test-Path $deprecatedFile) {
        foreach ($line in Get-Content $deprecatedFile) {
            $t = ($line -replace '#.*$', '').Trim()
            if ($t -match '^(\S+)\s+(\S+)\s+(\S+)$') { $deprecatedApi[$Matches[1]] = @{ Replacement = $Matches[2]; States = $Matches[3] } }
        }
    }
    $allListings = [Text.StringBuilder]::new()   # the whole tree's listing, for the Blizzard-API rules below
    $readGlobals = [hashtable]::new([StringComparer]::Ordinal)   # name -> $true when an addon file reads it (GETGLOBAL)
    $setGlobals = [hashtable]::new([StringComparer]::Ordinal)    # name -> $true when an addon file assigns it (SETGLOBAL)
    $bomMap = @{}     # temp copy path -> repo path, for files whose BOM stock luac would reject
    $tmpDir = $null
    # The listing is one line per bytecode instruction (about 100k lines for the tree), so it is
    # captured whole and scanned with one regex: a function header sets the current file, a
    # SETGLOBAL/GETGLOBAL line yields (opcode, source line, name). 150 paths per call keeps the
    # command line short.
    $listingRx = [regex]'(?m)^(?:main|function) <(?<path>.+?):\d+,\d+>|^\s*\d+\s+\[(?<line>\d+)\]\s+(?<op>[SG]ETGLOBAL)\s[^;]*;\s*(?<name>\S+)'
    for ($i = 0; $i -lt $ownLuaFiles.Count; $i += 150) {
        $chunk = @($ownLuaFiles[$i..([Math]::Min($i + 149, $ownLuaFiles.Count - 1))])
        $psi = [Diagnostics.ProcessStartInfo]::new($luac)
        $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
        $psi.WorkingDirectory = $root
        $psi.ArgumentList.Add('-l'); $psi.ArgumentList.Add('-p')
        foreach ($rel in $chunk) {
            $b = $fileBytes[$rel]
            if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) {
                if (-not $tmpDir) { $tmpDir = Join-Path ([IO.Path]::GetTempPath()) "kaf-globals-$PID"; New-Item -ItemType Directory -Force $tmpDir | Out-Null }
                $tmp = Join-Path $tmpDir ($rel -replace '[\\/]', '__')
                [IO.File]::WriteAllBytes($tmp, $b[3..($b.Length - 1)])
                $bomMap[$tmp.Replace('\', '/')] = $rel
                $psi.ArgumentList.Add($tmp)
            }
            else { $psi.ArgumentList.Add($rel) }
        }
        $proc = [Diagnostics.Process]::Start($psi)
        $errTask = $proc.StandardError.ReadToEndAsync()   # drain both pipes so neither blocks
        $listing = $proc.StandardOutput.ReadToEnd()
        $proc.WaitForExit(); $null = $errTask.Result           # syntax errors are the lua-syntax rule's job
        # the Blizzard-API rules match the allowlist by path, so a BOM file's temp copy gets its own name back
        $apiListing = $listing
        foreach ($tmpPath in $bomMap.Keys) { $apiListing = $apiListing.Replace(($tmpPath -replace '/', '\'), $bomMap[$tmpPath]).Replace($tmpPath, $bomMap[$tmpPath]) }
        [void]$allListings.Append($apiListing)
        $current = $null
        foreach ($m in $listingRx.Matches($listing)) {
            if ($m.Groups['path'].Success) {
                $p = $m.Groups['path'].Value.Replace('\', '/')
                $current = if ($bomMap.ContainsKey($p)) { $bomMap[$p] } else { $p }
                continue
            }
            if (-not $current) { continue }
            $name = $m.Groups['name'].Value
            if ($m.Groups['op'].Value -eq 'GETGLOBAL') {
                $readGlobals[$name] = $true
                if ($removedApi.ContainsKey($name)) {
                    Add-Finding 'removed-api' 'Error' $current ([int]$m.Groups['line'].Value) "reads global '$name', which the Retail client no longer has since $($removedApi[$name]); call the C_ namespace function instead (.claude/tools/Check-Repo.removed-api)"
                }
                elseif ($deprecatedApi.ContainsKey($name)) {
                    $entry = $deprecatedApi[$name]
                    $use = if ($entry.Replacement -ne '-') { "call $($entry.Replacement) instead" } else { 'use the API that replaced it' }
                    Add-Finding 'deprecated-api' 'Error' $current ([int]$m.Groups['line'].Value) "reads global '$name' ($($entry.States -replace ',', ', ')): a deprecated alias is nil with the loadDeprecationFallbacks CVar off and gone once Blizzard deletes it, a removed one is nil already; $use (.claude/tools/Check-Repo.deprecated-api)"
                }
                continue
            }
            $setGlobals[$name] = $true
            if (-not $targetSet.ContainsKey($current)) { continue }
            if ($name -like 'KrowiAF*' -or $name -like 'BINDING_*' -or $name -like 'SLASH_*') { continue }
            if ($allowGlobals | Where-Object { $current -like $_.Path -and $name -like $_.Name }) { continue }
            Add-Finding 'globals' 'Error' $current ([int]$m.Groups['line'].Value) "assigns global '$name'; declare it local (or hang it on addon.*), or if it is a deliberate Blizzard FrameXML override or API polyfill list it in .claude/tools/Check-Repo.globals with the reason"
        }
    }
    if ($tmpDir) { Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue }
    Write-Timing 'globals'

    # --- set-cvar, c-namespace-write, blizzard-frames, c-api: the addon's reach into Blizzard's code -----------------
    # The kit's tools/blizzard-api.lua follows each function's registers through the listing above (no second compile)
    # and reports a CVar set, an assignment into a C_ table, a field, SetScript, HookScript or hooksecurefunc on a
    # Blizzard frame, table or function, and a C_X.Y read Retail no longer has (the kit's list from the wow-ui-source
    # live clone, tools/BlizzardApi.ps1). The existing cases are listed with their reasons in .claude/blizzard-api.allow,
    # so only a new one fails. Tests/ code counts too: it runs in the player's game. A frame reached through a
    # parameter, upvalue or table is not seen (docs/work/2026-12-07-blizzard-api-lint; the kit's copy:
    # Krowi_ClaudeKit docs/work/2026-12-07-blizzard-api-rules). c-api and stale allowlist lines are tree-wide, the rest
    # per file. A missing tracker or clone is an error, never a silent skip.
    $apiScript = Join-Path $KitTools 'blizzard-api.lua'
    $apiAllowRel = '.claude/blizzard-api.allow'
    $cApiFile = $null
    $cApiError = $null
    try {
        . (Join-Path $KitTools 'BlizzardApi.ps1')
        $cApiFile = Get-CApiList
    }
    catch { $cApiError = "$_" }
    if (-not (Test-Path $apiScript)) {
        Add-Finding 'blizzard-frames' 'Error' '.claude/tools/Check-Repo.ps1' 1 "the kit's Blizzard-API tracker $apiScript is missing, so set-cvar, c-namespace-write, blizzard-frames and c-api did not run"
    }
    elseif ($KitLua -and (Test-Path $KitLua)) {
        if (-not $cApiFile) {
            # the other three rules still run; the tracker leaves c-api out without a list
            Add-Finding 'c-api' 'Error' '.claude/tools/Check-Repo.ps1' 1 "the kit's C_X.Y list could not be had, so c-api did not run: $cApiError"
            $cApiFile = ''
        }
        # The listing goes in through standard input: written to a 13 MB temp file it cost half a second more
        $psi = [Diagnostics.ProcessStartInfo]::new($KitLua)
        $psi.UseShellExecute = $false; $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
        $psi.WorkingDirectory = $root
        $psi.StandardInputEncoding = [Text.UTF8Encoding]::new($false); $psi.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)
        foreach ($arg in $apiScript, '-', $cApiFile, $apiAllowRel, '.claude/rules/taint.md', 'all') { $psi.ArgumentList.Add($arg) }
        $proc = [Diagnostics.Process]::Start($psi)
        $outTask = $proc.StandardOutput.ReadToEndAsync()   # drain both pipes so neither blocks
        $errTask = $proc.StandardError.ReadToEndAsync()
        $proc.StandardInput.Write($allListings.ToString())
        $proc.StandardInput.Close()
        $proc.WaitForExit()
        $apiOut = @($outTask.Result -split "`r?`n" | Where-Object { $_ })
        if ($proc.ExitCode -ne 0) {
            Add-Finding 'blizzard-frames' 'Error' '.claude/tools/Check-Repo.ps1' 1 "the kit's Blizzard-API rules did not run: $($errTask.Result.Trim())"
        }
        # luac skips a whole chunk of files when one of them does not parse, so the allowlist lines of those files would
        # all read as stale: while the lua-syntax rule has an error, stale lines are not reported
        $syntaxBroken = @($findings | Where-Object { $_.Rule -eq 'lua-syntax' }).Count -gt 0
        foreach ($line in $apiOut) {
            $f = $line.Split("`t")
            if ($f.Count -lt 7) { continue }
            $path = $f[2]
            if ($path -eq $apiAllowRel -and $syntaxBroken) { continue }
            if ($f[0] -ne 'c-api' -and $path -ne $apiAllowRel -and -not $targetSet.ContainsKey($path)) { continue }
            Add-Finding $f[0] $f[1] $path ([int]$f[3]) $f[6]
        }
    }
}
Write-Timing 'blizzard-api'

# --- library-names: addon code asks LibStub only for libraries Libs/ registers -------------------
# A library rename in Libs/ (Krowi_PopupDialog-1.0 became Krowi_PopupDialog_2 in Release 92.0) leaves call
# sites behind that fail only when clicked, so every addon file is checked, also with -ChangedOnly. The
# registered names come from each NewLibrary( call in Libs/: a literal, or a local set to a literal in the
# same file (local MAJOR, MINOR = "AceDB-3.0", 27). Function definitions and arguments that resolve to no
# literal (LibMan's generic wrapper) are skipped.
# - Checked: addon code and Libs/Libs.lua, the addon's own bootstrap next to the submodules.
# - Left alone: a silent lookup (LibStub("X", true) returns nil instead of raising) and a call in a comment.
# - A submodule without Lua files (a worktree made without its submodules) would turn every call site into
#   an error, so the rule then warns once and skips.
$luaFolders = [Collections.Generic.HashSet[string]]::new()
foreach ($rel in $luaFiles) { $parts = $rel.Split('/'); if ($parts.Count -gt 2) { [void]$luaFolders.Add($parts[0] + '/' + $parts[1]) } }
$gitmodules = Join-Path $root '.gitmodules'
$emptySubmodules = @(if (Test-Path $gitmodules) {
    [regex]::Matches([IO.File]::ReadAllText($gitmodules), '(?m)^\s*path\s*=\s*(\S+)') |
        ForEach-Object { $_.Groups[1].Value } | Where-Object { -not $luaFolders.Contains($_) }
})
if ($emptySubmodules) {
    Add-Finding 'library-names' 'Warning' '.gitmodules' 1 "skipped: no Lua files in $($emptySubmodules -join ', '), so the registered library names are unknown; make the checkout with the kit's New-Worktree.ps1"
} else {
    $libraryNames = [hashtable]::new([StringComparer]::Ordinal)
    foreach ($rel in $luaFiles) {
        if (-not $rel.StartsWith('Libs/')) { continue }
        $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
        if (-not $text.Contains('NewLibrary(')) { continue }
        foreach ($m in [regex]::Matches($text, '(?m)^(?!\s*(?:local\s+)?function\b).*?NewLibrary\(\s*(?:nil\s*,\s*)?([^,\)\s]+)')) {
            $arg = $m.Groups[1].Value
            if ($arg -match '^["''](.+)["'']$') { $libraryNames[$Matches[1]] = $true; continue }
            if ($arg -notmatch '^[A-Za-z_]\w*$') { continue }
            $definition = [regex]::Match($text, '(?m)^\s*(?:local\s+)?' + [regex]::Escape($arg) + '\s*(?:,\s*[A-Za-z_]\w*\s*)*=\s*["'']([^"'']+)["'']')
            if ($definition.Success) { $libraryNames[$definition.Groups[1].Value] = $true }
        }
    }
    $libraryCallRx = [regex]'(?:\bLibStub\s*(?::\s*GetLibrary\s*)?\(|\bKROWI_LIBMAN\s*:\s*GetLibrary\s*\()\s*["'']([^"'']+)["'']\s*(,\s*true\b)?'
    foreach ($rel in @($ownLuaFiles) + @('Libs/Libs.lua')) {
        if (-not $fileBytes.ContainsKey($rel)) { continue }
        $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
        if (-not ($text.Contains('LibStub') -or $text.Contains('GetLibrary'))) { continue }   # most files ask for no library
        $lineNo = 0
        foreach ($line in ($text -split "`r?`n")) {
            $lineNo++
            foreach ($m in $libraryCallRx.Matches(($line -replace '--.*$', ''))) {
                $name = $m.Groups[1].Value
                if ($m.Groups[2].Success -or $libraryNames.ContainsKey($name)) { continue }
                Add-Finding 'library-names' 'Error' $rel $lineNo "asks for library '$name', which no NewLibrary call in Libs/ registers, so the call raises 'Cannot find a library instance'; use the name a NewLibrary call in Libs/ registers"
            }
        }
    }
}
Write-Timing 'library-names'

# --- settings-panel-close: addon code leaves Blizzard's Settings window to the player ------------------------------
# Every way to close it runs Blizzard's code in the addon's call. Close and ExitWithCommit commit the visit's settings
# and save the key bindings (SaveBindings, which fires UPDATE_BINDINGS), then hide the panel; its OnHide saves again and
# updates the micro buttons; Close() without true also reopens the game menu through ToggleGameMenu, whose
# SpellStopCasting is forbidden from addon code (docs/work/2026-10-11-latent-bugs). All of it runs under the addon's
# taint (docs/work/2026-11-07-settings-panel-taint, Blizzard_SettingsPanel.lua). A plain Hide or HideUIPanel still runs
# that OnHide; SetShown and a click on Settings' own close buttons from code do the same. A `_G.` prefix is no way out.
# Tests/ is left out: test code never closes it either, but may name it in a check. Comments, also those over several
# lines, are left out; an alias or a string-indexed call is not caught.
$settingsPanelClose = '(?<![\w.:])(?:_G\s*\.\s*)?SettingsPanel\s*[:.]\s*(?<call>Close|ExitWithCommit|ExitWithoutCommit|Hide|SetShown)\s*\(|(?<![\w.:])(?:_G\s*\.\s*)?SettingsPanel\s*\.\s*(?<button>CloseButton|ClosePanelButton)\s*[:.]\s*Click\s*\(|(?<![\w.:])(?:_G\s*\.\s*)?HideUIPanel\s*\(\s*(?:_G\s*\.\s*)?SettingsPanel(?!\w)'
foreach ($rel in $ownLuaFiles) {
    if ($rel -like 'Tests/*') { continue }
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    if (-not $text.Contains('SettingsPanel')) { continue }
    # Blank the comments out, keeping their line breaks so the line numbers stay
    $blank = { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }
    $text = [regex]::Replace([regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', $blank, 'Singleline'), '--[^\r\n]*', $blank)
    $lineNo = 0
    foreach ($code in ($text -split "`r?`n")) {
        $lineNo++
        if ($code -cmatch $settingsPanelClose) {
            $call = if ($Matches['call']) { "SettingsPanel:$($Matches['call'])()" } elseif ($Matches['button']) { "SettingsPanel.$($Matches['button']):Click()" } else { 'HideUIPanel(SettingsPanel)' }
            Add-Finding 'settings-panel-close' 'Error' $rel $lineNo "${call}: addon code leaves Blizzard's Settings window to the player; closing or hiding it runs Blizzard's commit and key binding save under the addon's taint (docs/work/2026-11-07-settings-panel-taint)"
        }
    }
}
Write-Timing 'settings-panel-close'

# --- collections-journal: addon code leaves Blizzard's Collections journal to the player ---------------------------
# Opening it from addon code shows it (ShowUIPanel) and switches its tab, which sets the petJournalTab CVar, so every
# CVAR_UPDATE handler runs tainted, and the wardrobe's tab, set and class filter are written tainted
# (docs/work/2026-12-06-transmog-sets-taint; Blizzard_Collections_Bootstrap.lua, Shared/Blizzard_Collections.lua,
# Mainline/Blizzard_Wardrobe.lua). The player's own click on a transmogset chat link opens it untainted. Caught: any
# use of WardrobeCollectionFrame's OpenTransmogLink (a call, or an assignment that replaces it on Blizzard's frame),
# ToggleCollectionsJournal, SetCollectionsJournalShown, CollectionsJournal_SetTab, TransmogUtil.OpenCollection* and
# LoadAddOn of Blizzard_Collections. The one deliberate call site, behind the player's "Open Collections Journal"
# setting, is in Check-Repo.ignore by name. Tests/ and comments are left out; an alias is not caught.
$collectionsJournal = [ordered]@{
    'OpenTransmogLink'           = '(?<![\w.:])(?:_G\s*\.\s*)?WardrobeCollectionFrame\s*[:.]\s*OpenTransmogLink(?!\w)'
    'ToggleCollectionsJournal'   = '(?<![\w.:])(?:_G\s*\.\s*)?ToggleCollectionsJournal\s*\('
    'SetCollectionsJournalShown' = '(?<![\w.:])(?:_G\s*\.\s*)?SetCollectionsJournalShown\s*\('
    'CollectionsJournal_SetTab'  = '(?<![\w.:])(?:_G\s*\.\s*)?CollectionsJournal_SetTab\s*\('
    'TransmogUtil.OpenCollection' = '(?<![\w.:])(?:_G\s*\.\s*)?TransmogUtil\s*[.:]\s*OpenCollection\w*\s*\('
    'LoadAddOn'                  = 'LoadAddOn\s*\(\s*["'']Blizzard_Collections["'']\s*\)'
}
foreach ($rel in $ownLuaFiles) {
    if ($rel -like 'Tests/*') { continue }
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    if (-not ($text.Contains('Collections') -or $text.Contains('OpenTransmogLink'))) { continue }
    $blank = { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }
    $text = [regex]::Replace([regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', $blank, 'Singleline'), '--[^\r\n]*', $blank)
    $lineNo = 0
    foreach ($code in ($text -split "`r?`n")) {
        $lineNo++
        foreach ($name in $collectionsJournal.Keys) {
            if ($code -cmatch $collectionsJournal[$name]) {
                Add-Finding 'collections-journal' 'Error' $rel $lineNo "'$name': addon code leaves Blizzard's Collections journal to the player; opening it sets a CVar and shows Blizzard's panels under the addon's taint; print a transmogset link for the player's click instead (docs/work/2026-12-06-transmog-sets-taint)"
            }
        }
    }
}
Write-Timing 'collections-journal'

# --- dropped-layers: layers removed because they only renamed or reshaped the game's values ------------------------
# CLAUDE.md, Code style, "Call the game directly" (docs/work/2026-12-06-foreground-cost): a layer between addon code and
# the game stays only when it carries a rule. Those removed for it are listed in Check-Repo.dropped-layers with what to
# use instead; any of their names in addon code or tests is an error, so none comes back. Comments are left out. It
# catches only the names listed, not a new reshaping layer: the review and the CLAUDE.md bullet carry that.
$droppedFile = Join-Path $PSScriptRoot 'Check-Repo.dropped-layers'
if (Test-Path $droppedFile) {
    $dropped = [ordered]@{}
    foreach ($line in [IO.File]::ReadAllLines($droppedFile)) {
        if ($line -match '^\s*(#|$)') { continue }
        $m = [regex]::Match($line, '^(?<name>\S+)\s+(?<instead>.+)$')
        if ($m.Success) { $dropped[$m.Groups['name'].Value] = $m.Groups['instead'].Value.Trim() }
    }
    foreach ($rel in $ownLuaFiles) {
        $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
        $present = @($dropped.Keys | Where-Object { $text.Contains($_) })
        if ($present.Count -eq 0) { continue }
        $blank = { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }
        $text = [regex]::Replace([regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', $blank, 'Singleline'), '--[^\r\n]*', $blank)
        $lineNo = 0
        foreach ($code in ($text -split "`r?`n")) {
            $lineNo++
            foreach ($name in $present) {
                if ($code -cmatch ('(?<![\w])' + [regex]::Escape($name) + '(?!\w)')) {
                    Add-Finding 'dropped-layers' 'Error' $rel $lineNo "'$name' was removed: it only renamed or reshaped the game's values (CLAUDE.md, Code style); use $($dropped[$name]) (.claude/tools/Check-Repo.dropped-layers)"
                }
            }
        }
    }
}
Write-Timing 'dropped-layers'

# --- window-refresh: the window is told, not redrawn, from outside --------------------------------------------------
# docs/work/2026-12-26-change-signal-looks: whoever changes something the achievement window shows fires its kind
# (Data/Changes.lua) and knows no frame, so a closed window counts nothing and none is forgotten.
foreach ($rel in $ownLuaFiles) {
    if ($rel -like 'Gui/*' -or $rel -like 'Tests/*' -or $rel -like '.claude/*' -or $rel -eq 'Api/API.lua') { continue }
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    if ($text -cnotmatch '(?:KrowiAF_|Windows\.Today\.)(?:Categories|Achievements|Summary)Frame') { continue }
    $blank = { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }
    $text = [regex]::Replace([regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', $blank, 'Singleline'), '--[^\r\n]*', $blank)
    $lineNo = 0
    foreach ($code in ($text -split "`r?`n")) {
        $lineNo++
        $m = [regex]::Match($code, '\b(?:KrowiAF_|Windows\.Today\.)(?:Categories|Achievements|Summary)Frame(?:\.AchievementsFrame)?[:.](?:Update|ForceUpdate|OnChanged|OnShow)\s*\(')
        if ($m.Success) {
            Add-Finding 'window-refresh' 'Error' $rel $lineNo "'$($m.Value))' redraws the achievement window from outside it: fire the kind of change instead, addon.Changes.Fire(kind) (Data/Changes.lua)"
        }
    }
}
Write-Timing 'window-refresh'

# --- window-selection: what a tab has selected is its window's, not the tab button's ---------------------------------
# docs/work/2026-12-27-window-same-rules, steps 2 and 3: Gui/Windows.lua keeps it per window, what is folded open included
# (tab:IsExpanded, tab:IsShown; NotHidden and NotCollapsed on a category are gone), and code reads it from a local tab
# or state that a window gave it (Windows.Of(frame).Tab, window:GetTab(name)), a test through Tests/Selection.lua. That file
# also reads builds from before it and is left out, as is Gui/Collections/, which never loads. Not seen: a button in a local
# named tab that is not taken from SelectedTab, and tab["SelectedCategory"]; the review looks for those.
$ownXmlFiles = @($allFiles | Where-Object { $_ -like '*.xml' -and $_ -notlike 'Libs/*' })
$headlessFiles = @(Get-ChildItem -Path "$root\.claude\tools\headless\*" -File -Include *.lua | ForEach-Object { ConvertTo-RelativePath $_.FullName }) # not among the addon files above
foreach ($rel in @($ownLuaFiles) + $ownXmlFiles + $headlessFiles) {
    if ($rel -like 'Gui/Collections/*' -or $rel -eq 'Tests/Selection.lua') { continue }
    $bytes = if ($fileBytes.ContainsKey($rel)) { $fileBytes[$rel] } else { [IO.File]::ReadAllBytes((Join-Path $root $rel)) }
    $text = [Text.Encoding]::UTF8.GetString($bytes)
    if ($text -cnotmatch '\.(?:SelectedCategory|SelectedAchievement|Extend|CategoryScrollPercentage|NotHidden|NotCollapsed)\b|SelectedTab\b') { continue }
    $blank = { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }
    $text = if ($rel -like '*.xml') { [regex]::Replace($text, '<!--.*?-->', $blank, 'Singleline') }
        else { [regex]::Replace([regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', $blank, 'Singleline'), '--[^\r\n]*', $blank) }
    $lineNo = 0
    foreach ($code in ($text -split "`r?`n")) {
        $lineNo++
        foreach ($m in [regex]::Matches($code, '(?<!(?:\btab|\bstate|\.Tab|\bTab\([^()]*\)))\.(SelectedCategory|SelectedAchievement|Extend)\b|\.(CategoryScrollPercentage|NotHidden|NotCollapsed)\b')) {
            Add-Finding 'window-selection' 'Error' $rel $lineNo "'$($m.Value)' is kept per window: read it from addon.Windows.Of(frame).Tab (Gui/Windows.lua), in a test from addon.Tests.Selection"
        }
        if ($code -cmatch '\b(?:tab|state)\s*=[^=].*\bSelectedTab\b') {
            Add-Finding 'window-selection' 'Error' $rel $lineNo "SelectedTab is the tab button of today's window and selects nothing: take addon.Windows.Of(frame).Tab (Gui/Windows.lua)"
        }
    }
}
Write-Timing 'window-selection'

# --- window-parts: a part of the window finds another through their window -------------------------------------------
# docs/work/2026-12-27-window-same-rules, step 4: a global name always means today's window, so a second window's list would
# act on the first. Giving a frame its name when it is made is no use of it (skins and other addons still find it by that
# name); the bare name and _G["name"] are, also in a script of an XML file. Mixins and templates are other names.
$windowPart = '(?:CategoriesFrame|AchievementsFrame|SummaryFrame|AchievementsObjectives|SearchBoxFrame|SearchOptionsMenuButton|SearchPreview|SearchResultsFrame|AchievementFrameFilterButton)'
foreach ($rel in @($ownLuaFiles) + $ownXmlFiles) {
    if ($rel -notlike 'Gui/*' -and $rel -ne 'Api/API.lua' -or $rel -like 'Gui/Collections/*') { continue }
    $bytes = if ($fileBytes.ContainsKey($rel)) { $fileBytes[$rel] } else { [IO.File]::ReadAllBytes((Join-Path $root $rel)) }
    $text = [Text.Encoding]::UTF8.GetString($bytes)
    if ($text -cnotmatch "KrowiAF_$windowPart") { continue }
    $blank = { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }
    $text = if ($rel -like '*.xml') { [regex]::Replace($text, '<!--.*?-->', $blank, 'Singleline') }
        else { [regex]::Replace([regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', $blank, 'Singleline'), '--[^\r\n]*', $blank) }
    $lineNo = 0
    foreach ($code in ($text -split "`r?`n")) {
        $lineNo++
        foreach ($m in [regex]::Matches($code, "(?:(?<![""'\w$])|(?<=\b_G\[\s*[""']))KrowiAF_$windowPart(?!\w*(?:Mixin|_Template)\b)\w*")) {
            Add-Finding 'window-parts' 'Error' $rel $lineNo "'$($m.Value)' is a part of today's window only: ask the frame's own, addon.Windows.Of(frame) (Gui/Windows.lua)"
        }
    }
}
Write-Timing 'window-parts'

# --- progress-writer: drawing writes nothing on an achievement ------------------------------------------------------
# docs/work/2026-12-27-progress-one-writer: a row once kept earned, account-wide and tracked on the achievement it drew, and
# tooltips said what the last row had shown. They ask the game now (achievement:GetEarnedState, IsTrackedAchievement).
# Watched and excluded stay on the achievement, each written in one file; the tests set them on their stand-ins. The saved
# records' and the migrations' own IsAccountWide is another thing: in the files listed it follows "record." or "context.".
# a["IsCompleted"] and a table being made are not seen: the review looks for those.
$accountWideRecords = @('SavedVariables/Achievements.lua', 'Settings/Migrations.lua', '.claude/tools/headless/convert-files.lua', '.claude/tools/headless/run-tests.lua')
$progressWriters = @{ IsWatched = 'SavedVariables/Achievements.lua'; IsExcluded = 'Objects/Achievement.lua' }
foreach ($rel in $ownLuaFiles) {
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    if ($text -cnotmatch '\.Is(?:Completed|Tracked|AccountWide|Watched|Excluded)\b') { continue }
    $blank = { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }
    $text = [regex]::Replace([regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', $blank, 'Singleline'), '--[^\r\n]*', $blank)
    $isTest = $rel -like 'Tests/*' -or $rel -like '.claude/*'
    $lineNo = 0
    foreach ($code in ($text -split "`r?`n")) {
        $lineNo++
        foreach ($m in [regex]::Matches($code, '(?:\b(record|context))?\.(IsCompleted|IsTracked|IsAccountWide)\b')) {
            if ($m.Groups[1].Success -and $m.Groups[2].Value -eq 'IsAccountWide' -and $rel -in $accountWideRecords) { continue }
            Add-Finding 'progress-writer' 'Error' $rel $lineNo "'.$($m.Groups[2].Value)': an achievement keeps no such field; ask achievement:GetEarnedState() or IsTrackedAchievement(id)"
        }
        if ($isTest) { continue }
        foreach ($m in [regex]::Matches($code, '\.(IsWatched|IsExcluded)(?:\s*=(?!=)|(?<!\{[^}]*)(?=\s*,[^={}()~<>]*=(?!=)))')) {
            $writer = $progressWriters[$m.Groups[1].Value]
            if ($rel -ne $writer) {
                Add-Finding 'progress-writer' 'Error' $rel $lineNo "$($m.Groups[1].Value) is written only in $writer; call its function"
            }
        }
    }
}
Write-Timing 'progress-writer'

# --- feature-boundary: the core names no feature, a feature names no other feature ---------------------------------
# A feature is a folder Features/<Name>/ (docs/work/2026-11-08-feature-split-poc); a skin file Plugins/<Plugin>/<Name>.lua
# belongs to feature <Name>. Every other own Lua and XML file outside Tests/ is the core. A feature reaches the core
# through the slots (Slots.lua) and the registry (Features.lua), so the core never needs a feature's name, and a feature
# that names another could not run without it. A feature's names are what its files define: addon.* and KrowiAF.*
# assignments and function definitions, KrowiAF_* globals, frame names passed to CreateFrame, and every name= in its
# XML. A name counts as a whole word or dotted path; comments are left out. Reached through a local alias of a core table
# (local gui = addon.Gui; gui.RewardPreview) a name is not caught. Always tree-wide: a move can break a file nobody
# touched.
# A definition is "function <name>(" or "<name> =" at the start of a line; a call there ("addon.Features.Register(",
# "KrowiAF_SelectAchievementFromID(id)") defines nothing, or two features calling the same core function would each
# "define" it (docs/work/2026-11-09-boundary-lint-calls)
$definesPath = '(?m)^\s*(?:function\s+((?:addon|KrowiAF)(?:\.[A-Za-z_]\w*)+)\s*\(|((?:addon|KrowiAF)(?:\.[A-Za-z_]\w*)+)\s*=(?!=))'
$definesGlobal = '(?m)^\s*(?:function\s+(KrowiAF_\w+)\s*\(|(KrowiAF_\w+)\s*=(?!=))'
$featureNames = @{}   # feature -> list of names it defines
$featureFolders = @($allFiles | Where-Object { $_ -match '^Features/([^/]+)/' } | ForEach-Object { $Matches[1] } | Sort-Object -Unique)
$blankLua = { param($t) $b = { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }; [regex]::Replace([regex]::Replace($t, '--\[(=*)\[.*?\]\1\]', $b, 'Singleline'), '--[^\r\n]*', $b) }
$blankXml = { param($t) [regex]::Replace($t, '<!--.*?-->', { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }, 'Singleline') }
function Get-FeatureOwner([string]$Rel) {
    if ($Rel -match '^Features/([^/]+)/') { return $Matches[1] }
    if ($Rel -match '^Plugins/[^/]+/([^/]+)\.lua$' -and $featureFolders -contains $Matches[1]) { return $Matches[1] }
    return $null
}
foreach ($rel in $allFiles) {
    $owner = Get-FeatureOwner $rel
    if (-not $owner -or $rel -like 'Plugins/*') { continue }
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    $names = New-Object System.Collections.Generic.List[string]
    if ($rel -like '*.lua') {
        $text = & $blankLua $text
        foreach ($m in [regex]::Matches($text, $definesPath)) { $names.Add($m.Groups[1].Value + $m.Groups[2].Value) }
        foreach ($m in [regex]::Matches($text, $definesGlobal)) { $names.Add($m.Groups[1].Value + $m.Groups[2].Value) }
        foreach ($m in [regex]::Matches($text, 'CreateFrame\s*\(\s*[^,()]+,\s*["''](\w+)["'']')) { $names.Add($m.Groups[1].Value) }
    } elseif ($rel -like '*.xml') {
        $text = & $blankXml $text
        foreach ($m in [regex]::Matches($text, '\sname\s*=\s*["'']([A-Za-z_]\w*)["'']')) { $names.Add($m.Groups[1].Value) }
    }
    if (-not $featureNames.ContainsKey($owner)) { $featureNames[$owner] = New-Object System.Collections.Generic.List[string] }
    foreach ($n in $names) {
        if (-not $featureNames[$owner].Contains($n)) { $featureNames[$owner].Add($n) }
    }
}
if ($featureNames.Count -gt 0) {
    # A name a core file defines too is the core's, not the feature's
    $coreDefined = @{}
    foreach ($rel in $ownLuaFiles) {
        if ($rel -like 'Tests/*' -or (Get-FeatureOwner $rel)) { continue }
        $text = & $blankLua ([Text.Encoding]::UTF8.GetString($fileBytes[$rel]))
        foreach ($m in [regex]::Matches($text, $definesPath)) { $coreDefined[$m.Groups[1].Value + $m.Groups[2].Value] = $true }
    }
    $patterns = @{}
    foreach ($owner in @($featureNames.Keys)) {
        $own = @($featureNames[$owner] | Where-Object { -not $coreDefined.ContainsKey($_) } | Sort-Object { $_.Length } -Descending)
        if ($own.Count -gt 0) {
            $patterns[$owner] = New-Object regex ('(?<![\w.])(' + (($own | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')(?!\w)')
        }
    }
    foreach ($rel in $allFiles) {
        if ($rel -like 'Libs/*' -or $rel -like 'Tests/*' -or $rel -like '*.toc') { continue }
        $owner = Get-FeatureOwner $rel
        $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
        $text = if ($rel -like '*.lua') { & $blankLua $text } else { & $blankXml $text }
        $lines = $text -split "`r?`n"
        foreach ($other in @($patterns.Keys)) {
            if ($other -eq $owner) { continue }
            for ($i = 0; $i -lt $lines.Count; $i++) {
                $m = $patterns[$other].Match($lines[$i])
                if ($m.Success) {
                    $who = if ($owner) { "feature $owner" } else { 'the core' }
                    Add-Finding 'feature-boundary' 'Error' $rel ($i + 1) "$who names '$($m.Groups[1].Value)', which feature $other defines; reach it through a slot (Slots.lua) or the registry (Features.lua) instead (docs/work/2026-11-08-feature-split-poc)"
                }
            }
        }
    }
}
Write-Timing 'feature-boundary'

# --- feature-texts: every text a feature shows is in every language ----------------------------------------------
# Krowi, 2026-11-11 (docs/work/2026-11-11-feature-texts-every-language): a feature ships with all its texts in all 11
# languages, never English in some. A feature's file is one under Features/, its skin files (Plugins/<Plugin>/<Name>.lua,
# as feature-boundary counts them) and the registry (Features.lua). Each key it reads as a literal L["..."], and each
# other quoted string that is an enUS key in a file that looks a key up at run time (local key = cond and "A" or "B";
# L[key]; elsewhere a quoted "Open" is a method name for hooksecurefunc),
# needs a line in every language: in Localization/<lang>.lua or one of its namespaces (<lang>.Plugins.lua,
# <lang>.WrathClassic.lua), or in Localization/Shared.lua (Blizzard's own strings, every language). "= true" in a
# translated file counts: an English word on purpose (German "Pop Out", "Wowhead"). Comments are left out, in the locale
# files too. A key built from parts is not seen. Each file reports its own uses, so an ignore line for one file hides no
# other. Keys differ by case ("Reward preview", "Reward Preview"), so the sets are ordinal; a hashtable would merge them.
# Always tree-wide: a removed locale line breaks a feature nobody touched.
$localeKey = '(?m)^\s*L\["((?:[^"\\]|\\.)*)"\]\s*='
$localeKeys = @{}   # language -> keys of its base file and namespaces
foreach ($rel in @($allFiles | Where-Object { $_ -match '^Localization/([a-z]{2}[A-Z]{2})(\.\w+)?\.lua$' })) {
    $lang = [regex]::Match($rel, '^Localization/([a-z]{2}[A-Z]{2})').Groups[1].Value
    if (-not $localeKeys.ContainsKey($lang)) { $localeKeys[$lang] = New-Object 'System.Collections.Generic.HashSet[string]' }
    foreach ($m in [regex]::Matches((& $blankLua ([Text.Encoding]::UTF8.GetString($fileBytes[$rel]))), $localeKey)) { [void]$localeKeys[$lang].Add($m.Groups[1].Value) }
}
$languages = @($localeKeys.Keys | Sort-Object)
$sharedKeys = New-Object 'System.Collections.Generic.HashSet[string]'
if ($fileBytes.ContainsKey('Localization/Shared.lua')) {
    foreach ($m in [regex]::Matches((& $blankLua ([Text.Encoding]::UTF8.GetString($fileBytes['Localization/Shared.lua']))), $localeKey)) { [void]$sharedKeys.Add($m.Groups[1].Value) }
}
if ($localeKeys.ContainsKey('enUS')) {
    foreach ($rel in @($ownLuaFiles | Where-Object { $_ -eq 'Features.lua' -or (Get-FeatureOwner $_) })) {
        $code = & $blankLua ([Text.Encoding]::UTF8.GetString($fileBytes[$rel]))
        $lines = $code -split "`r?`n"
        $picksKeys = $code -match '(?<![\w.])(?:addon\.)?L\[\s*[A-Za-z_]'   # only a file that looks a key up at run time; elsewhere a quoted "Open" is a method name
        $seen = New-Object 'System.Collections.Generic.HashSet[string]'
        for ($i = 0; $i -lt $lines.Count; $i++) {
            foreach ($m in [regex]::Matches($lines[$i], '(?<![\w.])(?:addon\.)?(L\[)?"((?:[^"\\]|\\.)*)"')) {
                $key = $m.Groups[2].Value
                $literal = $m.Groups[1].Success -and $lines[$i].Substring($m.Index + $m.Length).StartsWith(']')
                if (-not $literal -and -not ($picksKeys -and $localeKeys['enUS'].Contains($key))) { continue }   # a quoted string that is no text
                if ($sharedKeys.Contains($key) -or -not $seen.Add($key)) { continue }
                $missing = @($languages | Where-Object { -not $localeKeys[$_].Contains($key) })
                if ($missing.Count -gt 0) {
                    Add-Finding 'feature-texts' 'Error' $rel ($i + 1) "text '$key' has no line in $($missing -join ', '); a feature's texts are in every language (.claude/rules/localization.md): translate it into each of those files below the ""Exported at"" line"
                }
            }
        }
    }
}
Write-Timing 'feature-texts'

# --- locale-complete: every enUS text has a line in every language ------------------------------------------------
# Krowi, 2026-12-06 (docs/work/2026-12-06-translation-sweep): after the sweep every language has every phrase, so a new
# or renamed text that skips a language fails here, not only a feature's. The rule is in LocaleComplete.ps1, so its
# fixtures can run it (Test-LocaleComplete.ps1); the dungeon names the game gives outside Titan are in
# Check-Repo.locale-skip. Always tree-wide: a removed line breaks a text nobody touched.
. (Join-Path $PSScriptRoot 'LocaleComplete.ps1')
foreach ($f in @(Get-LocaleCompleteFindings (Join-Path $root 'Localization') (Join-Path $PSScriptRoot 'Check-Repo.locale-skip') 'Localization')) {
    Add-Finding 'locale-complete' 'Error' $f.Path $f.Line $f.Message
}
Write-Timing 'locale-complete'

# --- locale-unused: every enUS text is read by some code ------------------------------------------------------------
# Krowi, 2026-12-09 (docs/work/2026-12-09-locale-unused-texts): texts nobody read were kept and translated for
# years. A text whose last reader goes is removed in the same change, in every language. The rule is in
# LocaleUnused.ps1, so its fixtures can run it (Test-LocaleUnused.ps1); it lists the prefixes the code builds keys from.
# Always tree-wide: removing a reader anywhere leaves its text unread.
. (Join-Path $PSScriptRoot 'LocaleUnused.ps1')
foreach ($f in @(Get-LocaleUnusedFindings $root 'Localization')) {
    Add-Finding 'locale-unused' 'Error' $f.Path $f.Line $f.Message
}
Write-Timing 'locale-unused'

# --- locale-missing: every literal key the code reads has a text ----------------------------------------------------
# Krowi, 2026-12-09 (docs/work/2026-12-09-locale-one-file, "with typo check added"): a misspelled or never-added key
# shows as the key itself, in every language, and nothing said so. The rule is in LocaleMissing.ps1, so its fixtures
# can run it (Test-LocaleMissing.ps1). Always on: removing an enUS line leaves the reading file unchanged.
. (Join-Path $PSScriptRoot 'LocaleMissing.ps1')
foreach ($f in @(Get-LocaleMissingFindings $root)) {
    Add-Finding 'locale-missing' 'Error' $f.Path $f.Line $f.Message
}
Write-Timing 'locale-missing'

# --- options-templates: the options window draws Blizzard's Settings look without Blizzard's Settings code --------
# Blizzard's category list keeps its selection in one file-level variable that every SettingsCategoryListTemplate
# overwrites on load: one copy made by addon code and every category click in Esc > Options runs tainted, then sets
# CVars and key bindings tainted. The setting controls write SettingsTooltip and SettingsCallbackRegistry, the
# keybinding buttons drive the global KeybindListener, and on Retail UIPanelButtonTemplate hides GameTooltip on every
# mouse-leave (docs/work/2026-10-30-options-settings-look, the taint review in its spec). SettingsFrameTemplate is only
# the frame's art and stays allowed. The same code mixed in by name (Mixin(f, SettingsCheckboxMixin), mixin="...") or the
# panel's shared objects named directly count too. Comments, also those over several lines, are left out. The window is
# the Krowi_Options library, embedded under Libs/ since its 2.0 (docs/work/2026-11-04-krowi-options-library); it has no
# lint of its own, so this rule checks it here.
$forbiddenTemplate = '^(Settings(?!FrameTemplate$)\w*Template|KeyBindingFrameBinding\w*|UIPanelButtonTemplate)$'
$forbiddenCode = '(?<![\w.])(Settings\w*Mixin|KeyBindingFrameBinding\w*Mixin|KeybindListener|SettingsPanel|SettingsTooltip|SettingsInbound|SettingsCallbackRegistry)(?!\w)'
$optionsLibrary = @($allFiles | Where-Object { $_ -like 'Libs/Krowi_Options/*' })
if ($optionsLibrary.Count -eq 0) {
    Add-Finding 'options-templates' 'Warning' '.gitmodules' 1 "skipped: no files in Libs/Krowi_Options, the options window's library; make the checkout with the kit's New-Worktree.ps1"
}
foreach ($rel in $optionsLibrary) {
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    # Blank the comments out, keeping their line breaks so the line numbers stay
    $blank = { param($m) [regex]::Replace($m.Value, '[^\r\n]', ' ') }
    $text = if ($rel -like '*.lua') {
        [regex]::Replace([regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', $blank, 'Singleline'), '--[^\r\n]*', $blank)
    } else {
        [regex]::Replace($text, '<!--.*?-->', $blank, 'Singleline')
    }
    $lineNo = 0
    foreach ($code in ($text -split "`r?`n")) {
        $lineNo++
        $names = @(foreach ($m in [regex]::Matches($code, '["'']([\w, ]+)["'']')) { $m.Groups[1].Value -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -cmatch $forbiddenTemplate } })
        $names += @(foreach ($m in [regex]::Matches($code, $forbiddenCode)) { $m.Groups[1].Value })
        foreach ($name in ($names | Select-Object -Unique)) {
            Add-Finding 'options-templates' 'Error' $rel $lineNo "$name runs or reaches Blizzard's Settings or tooltip code from the options window, which taints Blizzard's own Options window; draw it from SettingsFrameTemplate, MinimalTabTemplate, UIPanelButtonNoTooltipTemplate and the Options_* atlases instead"
        }
    }
}
Write-Timing 'options-templates'

# --- event-clock: the event reminders, their sources and obtainability read one clock, the realm's ----------------
# The sources call an event active by GetServerTime(); a reminder that judged its end by the PC's clock, time(), printed
# the "Active events:" header with no line under it on every refresh while the two disagreed (a raid on Retail,
# 2026-10-28, docs/work/2026-10-28-active-events-chat-repeat). The calendar's and obtainability's dates are true UTC
# seconds through KrowiAF_GetUtcOffsetSeconds, which reads the realm's clock too. time{...} converts a date and stays
# allowed.
foreach ($rel in $ownLuaFiles) {
    if ($rel -notlike 'Features/EventReminders/*' -and $rel -notlike 'Data/Event*.lua' -and $rel -ne 'Data/TemporaryObtainable.lua') { continue }
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    $lineNo = 0
    foreach ($line in ($text -split "`r?`n")) {
        $lineNo++
        if (($line -replace '--.*$', '') -cmatch '(?<![\w.:])time\s*\(\s*\)') {
            Add-Finding 'event-clock' 'Error' $rel $lineNo "reads the PC's clock, time(); the event reminders, their sources and obtainability judge times by the realm's clock, GetServerTime()"
        }
    }
}
Write-Timing 'event-clock'

# --- background-jobs: every job that runs on its own is measured, or says why it does not run on its own ---------
# Code that runs with every addon window closed (an OnUpdate script, a ticker, an event handler) makes the addon's memory
# climb in every memory display when it allocates on each run, and the game can go an hour without collecting
# (docs/work/2026-10-18-memory-growth). Each one is listed in Check-Repo.jobs, "<path glob> <kind> <memory/<scenario> | ->
# # reason", with the Tests/Memory.lua scenario that measures it, or "-" and why it is not a background job, so a new one
# is a review item. Tests/ is test code and Libs/ is not ours; comments are not code.
$jobsRel = '.claude/tools/Check-Repo.jobs'
$jobEntries = [System.Collections.Generic.List[object]]::new()
$jobsFile = Join-Path $root $jobsRel
if (Test-Path -LiteralPath $jobsFile) {
    $lineNo = 0
    foreach ($line in Get-Content -LiteralPath $jobsFile) {
        $lineNo++
        $code = ($line -replace '#.*$', '').Trim()
        if (-not $code) { continue }
        $reason = if ($line -match '#\s*(\S.*)$') { $Matches[1] } else { '' }
        if ($code -notmatch '^(\S+)\s+(OnUpdate|NewTicker|TooltipPostCall|RegisterEvent:(?:[A-Z0-9_]+|\*))\s+(\S+)$') {
            Add-Finding 'background-jobs' 'Error' $jobsRel $lineNo "expected '<path glob> <OnUpdate | NewTicker | TooltipPostCall | RegisterEvent:<EVENT or *>> <memory/<scenario> | ->  # reason'"
            continue
        }
        $jobEntries.Add([pscustomobject]@{ Path = $Matches[1]; Kind = $Matches[2]; Measure = $Matches[3]; Reason = $reason; Line = $lineNo; Used = $false })
    }
}
$memoryScenarios = @{}
if ($fileBytes.ContainsKey('Tests/Memory.lua')) {
    foreach ($m in [regex]::Matches([Text.Encoding]::UTF8.GetString($fileBytes['Tests/Memory.lua']), 'Name\s*=\s*"([\w-]+)"')) { $memoryScenarios[$m.Groups[1].Value] = $true }
}
foreach ($entry in $jobEntries) {
    if ($entry.Measure -like 'memory/*') {
        if (-not $memoryScenarios.ContainsKey($entry.Measure.Substring(7))) {
            Add-Finding 'background-jobs' 'Error' $jobsRel $entry.Line "names $($entry.Measure), but Tests/Memory.lua has no scenario of that name"
        }
    }
    elseif ($entry.Measure -ne '-') {
        Add-Finding 'background-jobs' 'Error' $jobsRel $entry.Line "the third field is memory/<scenario> or '-', not '$($entry.Measure)'"
    }
    elseif (-not $entry.Reason) {
        Add-Finding 'background-jobs' 'Error' $jobsRel $entry.Line "a '-' line needs a # comment saying why the job does not run on its own (once, rarely, only while shown)"
    }
}
function Test-Job([string]$rel, [string]$kind, [int]$lineNo) {
    $matched = $false
    foreach ($entry in $jobEntries) {
        if ($entry.Kind -ceq $kind -and $rel -like $entry.Path) { $entry.Used = $true; $matched = $true }
    }
    if (-not $matched) {
        Add-Finding 'background-jobs' 'Error' $rel $lineNo "starts a background job ($kind), code that can run with every addon window closed; list it in $jobsRel with the Tests/Memory.lua scenario that measures what it allocates, or '-' and why it does not run on its own"
    }
}
# What it does not see, so a review still has to: hooksecurefunc and HookScript on Blizzard functions other than the
# tooltip hooks (WorldMapFrame's OnMapChanged runs on every map change), and C_Timer.After or NewTimer callbacks that
# schedule themselves again. A RegisterEvent whose event is not a literal is RegisterEvent:* and is listed as such.
# Comments are blanked, newlines kept, so line numbers stay true
$luaJobRx = [regex]'\b(?:SetScript\s*\(\s*["'']OnUpdate["'']\s*,(?!\s*nil\b)(?<onupdate>)|HookScript\s*\(\s*["'']OnUpdate["''](?<onupdate>)|C_Timer\s*\.\s*NewTicker\s*\((?<ticker>)|TooltipDataProcessor\s*\.\s*AddTooltipPostCall\s*\((?<tooltip>)|HookScript\s*\(\s*["'']OnTooltipSet\w*["''](?<tooltip>)|(?<!function\s+[\w.:]*)Register(?:Unit)?Event\s*\(\s*(?:["''](?<event>[A-Z0-9_]+)["'']|(?<anyevent>[^"''\s)])))'
foreach ($rel in $ownLuaFiles) {
    if ($rel -like 'Tests/*') { continue }
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    if (-not ($text.Contains('OnUpdate') -or $text.Contains('NewTicker') -or $text.Contains('Tooltip') -or $text.Contains('Event'))) { continue }
    $text = [regex]::Replace($text, '--\[(=*)\[.*?\]\1\]', { param($m) $m.Value -replace '[^\n]', ' ' }, 'Singleline')
    $lineNo = 0
    foreach ($line in ($text -split "`n")) {
        $lineNo++
        foreach ($m in $luaJobRx.Matches(($line -replace '--.*$', ''))) {
            $kind = if ($m.Groups['event'].Success) { 'RegisterEvent:' + $m.Groups['event'].Value }
                elseif ($m.Groups['anyevent'].Success) { 'RegisterEvent:*' }
                elseif ($m.Groups['ticker'].Success) { 'NewTicker' }
                elseif ($m.Groups['tooltip'].Success) { 'TooltipPostCall' }
                else { 'OnUpdate' }
            Test-Job $rel $kind $lineNo
        }
    }
}
foreach ($rel in @($allFiles | Where-Object { $_ -like '*.xml' -and $_ -notlike 'Libs/*' -and $_ -notlike 'Tests/*' })) {
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    if (-not $text.Contains('<OnUpdate')) { continue }
    $text = [regex]::Replace($text, '<!--.*?-->', { param($m) $m.Value -replace '[^\n]', ' ' }, 'Singleline')
    $lineNo = 0
    foreach ($line in ($text -split "`n")) {
        $lineNo++
        if ($line -match '<OnUpdate\b') { Test-Job $rel 'OnUpdate' $lineNo }
    }
}
foreach ($entry in $jobEntries) {
    if (-not $entry.Used) { Add-Finding 'background-jobs' 'Error' $jobsRel $entry.Line "'$($entry.Path) $($entry.Kind)' matches no job in the code any more; remove the line" }
}
Write-Timing 'background-jobs'

# --- util-flags: every addon.Util.Is* the addon reads is one Krowi_Util defines ----------------------------------
# Krowi_Util dropped IsWrathClassic and IsCataClassic (its 6ee1198, 2025-11-22) and nothing noticed: reading an
# undefined flag gives nil, so every branch on it took its other side on the 38002 Wrath client
# (docs/work/2026-10-13-wrath-classic-flags). The names come from Libs/Krowi_Util: `lib.IsX =` and
# `function lib.IsX(`. Always tree-wide, because a removal there breaks files nobody touched; a warning and no check
# when the submodule has no Is* names (a checkout made without it).
$utilFlags = [hashtable]::new([StringComparer]::Ordinal)
foreach ($rel in $luaFiles) {
    if (-not $rel.StartsWith('Libs/Krowi_Util/')) { continue }
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    foreach ($m in [regex]::Matches($text, '\blib\s*[.:]\s*(Is\w+)\s*=|\bfunction\s+lib\s*[.:]\s*(Is\w+)')) {
        $utilFlags[$m.Groups[1].Value + $m.Groups[2].Value] = $true
    }
}
if ($utilFlags.Count -eq 0) {
    Add-Finding 'util-flags' 'Warning' 'Libs/Krowi_Util' 1 "skipped: no Is* names in Libs/Krowi_Util, so the defined flags are unknown; make the checkout with the kit's New-Worktree.ps1"
} else {
    foreach ($rel in $ownLuaFiles) {
        $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
        if (-not $text.Contains('Util.Is')) { continue }
        $lineNo = 0
        foreach ($line in ($text -split "`r?`n")) {
            $lineNo++
            foreach ($m in [regex]::Matches(($line -replace '--.*$', ''), '\baddon\.Util\.(Is\w+)')) {
                if (-not $utilFlags.ContainsKey($m.Groups[1].Value)) {
                    Add-Finding 'util-flags' 'Error' $rel $lineNo "reads addon.Util.$($m.Groups[1].Value), which Libs/Krowi_Util does not define, so it is always nil and the branch on it never runs"
                }
            }
        }
    }
}
Write-Timing 'util-flags'

# --- settings-direct: only Settings/ touches the settings' saved variables ---------------------------------------
# docs/work/2026-11-25-settings-store, requirement 9: code reads and writes settings through addon.Settings, so no
# AceDB profile (db.profile) and no KrowiAF_Settings, KrowiAF_Options, KrowiAF_Filters or KrowiAF_SearchOptions outside
# Settings/. Whole words, since frame names such as KrowiAF_SearchOptionsMenuButton contain one; comments are left out.
# Always tree-wide.
foreach ($rel in $ownLuaFiles) {
    if ($rel.StartsWith('Settings/') -or $rel -eq 'SavedVariables/Legacy.lua') { continue } # Legacy.lua: the old ones' owner, names only
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    if (-not ($text.Contains('db.profile') -or $text.Contains('KrowiAF_'))) { continue }
    $lineNo = 0
    foreach ($line in ($text -split "`r?`n")) {
        $lineNo++
        foreach ($m in [regex]::Matches(($line -replace '--.*$', ''), '\bdb\.profile\b|\bKrowiAF_(?:Settings|Options|Filters|SearchOptions)\b')) {
            Add-Finding 'settings-direct' 'Error' $rel $lineNo "reads '$($m.Value)': settings go through addon.Settings (Settings/Store.lua), only Settings/ touches their saved variables (docs/work/2026-11-25-settings-store)"
        }
    }
}
Write-Timing 'settings-direct'

# --- settings-keys: every key code names is declared, every declaration is used ----------------------------------
# docs/work/2026-11-25-settings-store: a typo in a key is a Lua error only when that line runs; this finds it at once.
# Declared: Declare("<key>" anywhere, a feature's Defaults ("[`"<key>`"] =" in Features/*/Options.lua), and each feature
# switch (Switch = "<key>", which the registry declares). Used: the literal
# first argument of addon.Settings' calls and of KAF_AddDefaultValueText, an On = "<key>" field, and the keys code
# builds from a prefix below. A swapped key is not found here: the settings suite's renames-by-option and
# rows-round-trip catch that. Always tree-wide.
# Keys code builds from a prefix: the pop-ups' fields and triggers (Features/EventReminders/AlertSystem.lua), the Pop
# Out's rows (Features/PopOut/Options.lua, Key), the remembered positions (Gui/MovableFrames.lua) and the
# event toggles' maps (EventOptions.lua, EventsKey; Menu/StopTracking.lua)
$settingsDynamic = @('eventReminders.popUps.', 'eventReminders.chatMessages.', 'popOut.', 'window.rememberPosition.',
    'eventReminders.calendarEvents', 'eventReminders.widgetEvents', 'eventReminders.worldEvents')
$settingsDeclared = [hashtable]::new([StringComparer]::Ordinal)
$settingsUsed = [hashtable]::new([StringComparer]::Ordinal)
$settingsUses = @()
foreach ($rel in $ownLuaFiles) {
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    if (-not ($text.Contains('Settings') -or $text.Contains('Switch') -or $text.Contains('KAF_AddDefaultValueText'))) { continue }
    $lineNo = 0
    foreach ($line in ($text -split "`r?`n")) {
        $lineNo++
        $code = $line -replace '--.*$', ''
        foreach ($m in [regex]::Matches($code, '\bDeclare\(\s*"([^"]+)"')) { $settingsDeclared[$m.Groups[1].Value] = "${rel}:$lineNo" }
        if ($rel -like 'Features/*/Options.lua') {
            foreach ($m in [regex]::Matches($code, '^\s*\["([a-z]\w*(?:\.\w+)+)"\]\s*=')) { $settingsDeclared[$m.Groups[1].Value] = "${rel}:$lineNo" }
        }
        foreach ($m in [regex]::Matches($code, '\bSwitch\s*=\s*"([a-z]\w*(?:\.\w+)+)"')) {
            $settingsDeclared[$m.Groups[1].Value] = "${rel}:$lineNo"
            $settingsUsed[$m.Groups[1].Value] = $true # the registry declares and reads it (Features.lua, IsOn)
        }
        if ($rel.StartsWith('Settings/')) { continue }
        foreach ($m in [regex]::Matches($code, '\b[Ss]ettings\.(?:Get|Set|Reset|GetEntry|SetEntry|HasEntry|RemoveEntries|Entries|EntryDefault|RegisterEntryDefault|GetObject|OnChange|Row|Declaration)\(\s*"([^"]+)"|KAF_AddDefaultValueText\(\s*"([^"]+)"|\bOn\s*=\s*"([a-z]\w*(?:\.\w+)+)"')) {
            $key = $m.Groups[1].Value + $m.Groups[2].Value + $m.Groups[3].Value
            $settingsUsed[$key] = $true
            $settingsUses += @{ Key = $key; Rel = $rel; Line = $lineNo }
        }
    }
}
foreach ($use in $settingsUses) {
    if ($use.Key.EndsWith('.')) { # a prefix code adds to: one of $settingsDynamic
        if ($settingsDynamic -notcontains $use.Key) {
            Add-Finding 'settings-keys' 'Error' $use.Rel $use.Line "builds setting keys from '$($use.Key)', which `$settingsDynamic does not list, so their declarations look unused"
        }
        continue
    }
    if (-not $settingsDeclared.ContainsKey($use.Key)) {
        Add-Finding 'settings-keys' 'Error' $use.Rel $use.Line "names the setting '$($use.Key)', which nothing declares (Settings/Declarations.lua, a feature's Defaults, a plugin's InjectOptions)"
    }
}
foreach ($key in $settingsDeclared.Keys) {
    if ($settingsUsed.ContainsKey($key)) { continue }
    $dynamic = $false
    foreach ($prefix in $settingsDynamic) { if ($key.StartsWith($prefix)) { $dynamic = $true; break } }
    if ($dynamic) { continue }
    $at = $settingsDeclared[$key] -split ':'
    Add-Finding 'settings-keys' 'Error' $at[0] ([int]$at[1]) "declares the setting '$key', which no code reads or writes by name; remove it, or add the prefix code builds it from to `$settingsDynamic"
}
Write-Timing 'settings-keys'

# --- saved-data: each owned saved variable goes through its owner, every key is declared ---------------------------
# docs/work/2026-12-07-saved-data-owners (first docs/work/2026-12-07-saveddata-owner): KrowiAF_SavedData,
# KrowiAF_Achievements, KrowiAF_DebugTable and KrowiAF_MapVerifier each have one owner file in SavedVariables/, the only
# code besides Settings/Migrations.lua (which works on the raw tables) that names the variable. The owner declares each
# key with its module (Keys = { Key = "<module path>" }); a feature declares its own (<owner>.DeclareKey("<key>",
# "<module path>")). Code reaches a key through the owner's Get, Table and Set, by addon.SavedVariables.<Owner> or a local
# alias of it.
# Found: a variable named outside its owner and Migrations.lua, with a key (the finding names the key) or bare (an alias or
# a creation, the finding names the variable); a key an owner call names that the owner does not declare; a declared key
# its module never names. The files that still name a variable directly are in Check-Repo.ignore by file and key, and
# leave it when their area moves to the owner. A key added through a bare reference is not found here; the owner's debug
# report at load names it. Tests/ is out of the lint (its keys count as named), comments are left out. Always tree-wide.
#
# saved-data-writes: no assignment, tinsert, tremove or wipe into a record an owner handed out, outside the key's module:
# what Get("<key>") returned, what an owner function returned (Upsert's record; not Table or Whole, the module's own handle), and a local taken from either by index
# or by a for loop over it. Local tracking within a file, by name; an alias passed through a function is not seen.
$ownedVariables = [ordered]@{
    KrowiAF_SavedData    = @{ Owner = 'SavedData';    File = 'SavedVariables/SavedData.lua' }
    KrowiAF_Achievements = @{ Owner = 'Achievements'; File = 'SavedVariables/Achievements.lua' }
    KrowiAF_DebugTable   = @{ Owner = 'DebugTable';   File = 'SavedVariables/DebugTable.lua' }
    KrowiAF_MapVerifier  = @{ Owner = 'MapVerifier';  File = 'SavedVariables/MapVerifier.lua' }
}
$ownerOfName = @{}
foreach ($v in $ownedVariables.Keys) { $ownerOfName[$ownedVariables[$v].Owner] = $v }
$ownedPattern = '\b(' + (($ownedVariables.Keys) -join '|') + ')\b(?:\s*\.\s*([A-Za-z_]\w*))?'
# owner -> key -> @{ Module; At } and the uses an owner call makes
$ownedDeclared = @{}
foreach ($v in $ownedVariables.Keys) { $ownedDeclared[$ownedVariables[$v].Owner] = [hashtable]::new([StringComparer]::Ordinal) }
$ownedUses = @()
$ownedTexts = @{}
foreach ($rel in $ownLuaFiles) {
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    $ownedTexts[$rel] = $text
}
# The owners' own declarations: the Keys block of each owner file, a local naming one module once (MapVerifier.lua)
foreach ($v in $ownedVariables.Keys) {
    $spec = $ownedVariables[$v]
    $text = $ownedTexts[$spec.File]
    if (-not $text) { continue }
    $locals = @{}
    foreach ($m in [regex]::Matches($text, '(?m)^local\s+(\w+)\s*=\s*"([^"]+)"')) { $locals[$m.Groups[1].Value] = $m.Groups[2].Value }
    $block = [regex]::Match($text, '(?ms)^\s*Keys\s*=\s*\{(.*?)^\s*\},')
    if (-not $block.Success) { continue }
    $blockStart = ($text.Substring(0, $block.Groups[1].Index) -split "`n").Count
    $lines = $block.Groups[1].Value -split "`r?`n"
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $code = $lines[$i] -replace '--.*$', ''
        foreach ($m in [regex]::Matches($code, '\b([A-Za-z_]\w*)\s*=\s*(?:"([^"]+)"|([A-Za-z_]\w*))')) {
            $module = if ($m.Groups[2].Success) { $m.Groups[2].Value } else { $locals[$m.Groups[3].Value] }
            $ownedDeclared[$spec.Owner][$m.Groups[1].Value] = @{ Module = $module; At = "$($spec.File):$($blockStart + $i)" }
        }
    }
}
foreach ($rel in $ownLuaFiles) {
    if ($rel.StartsWith('Tests/')) { continue }
    $text = $ownedTexts[$rel]
    if (-not ($text.Contains('KrowiAF_') -or $text.Contains('SavedVariables'))) { continue }
    $ownFile = $null
    foreach ($v in $ownedVariables.Keys) { if ($ownedVariables[$v].File -eq $rel) { $ownFile = $v } }
    # local aliases of an owner in this file: local x = addon.SavedVariables.<Owner>, or the owner file's own New
    $aliases = @{}
    foreach ($m in [regex]::Matches($text, 'local\s+(\w+)\s*=\s*addon\.SavedVariables\.(\w+)\b(?!\s*\()')) {
        if ($ownerOfName.ContainsKey($m.Groups[2].Value)) { $aliases[$m.Groups[1].Value] = $m.Groups[2].Value }
    }
    if ($ownFile) {
        foreach ($m in [regex]::Matches($text, 'local\s+(\w+)\s*=\s*addon\.SavedVariables\.New\(')) { $aliases[$m.Groups[1].Value] = $ownedVariables[$ownFile].Owner }
    }
    $ownerExpr = '(?:addon\.SavedVariables\.(\w+)|\b(' + $(if ($aliases.Count) { ($aliases.Keys) -join '|' } else { '__no_alias__' }) + '))'
    $lineNo = 0
    foreach ($line in ($text -split "`r?`n")) {
        $lineNo++
        $code = $line -replace '--.*$', ''
        foreach ($m in [regex]::Matches($code, $ownerExpr + '\.DeclareKey\(\s*"([^"]+)"\s*,\s*"([^"]+)"')) {
            $owner = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $aliases[$m.Groups[2].Value] }
            if ($ownedDeclared.ContainsKey($owner)) { $ownedDeclared[$owner][$m.Groups[3].Value] = @{ Module = $m.Groups[4].Value; At = "${rel}:$lineNo" } }
        }
        foreach ($m in [regex]::Matches($code, $ownerExpr + '\.(?:Get|Table|Set)\(\s*"([^"]+)"')) {
            $owner = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $aliases[$m.Groups[2].Value] }
            if ($ownedDeclared.ContainsKey($owner)) { $ownedUses += @{ Owner = $owner; Key = $m.Groups[3].Value; Rel = $rel; Line = $lineNo } }
        }
        if ($rel -eq 'Settings/Migrations.lua') { continue }
        foreach ($m in [regex]::Matches($code, $ownedPattern)) {
            $variable = $m.Groups[1].Value
            if ($variable -eq $ownFile) { continue }
            $owner = $ownedVariables[$variable]
            $key = $m.Groups[2].Value
            if ($key) {
                Add-Finding 'saved-data' 'Error' $rel $lineNo "names the $variable key '$key' directly: reach it through addon.SavedVariables.$($owner.Owner) ($($owner.File); docs/work/2026-12-07-saved-data-owners)"
            } else {
                Add-Finding 'saved-data' 'Error' $rel $lineNo "names '$variable' without a key (an alias or a creation): reach its keys through addon.SavedVariables.$($owner.Owner) ($($owner.File); docs/work/2026-12-07-saved-data-owners)"
            }
        }
    }
}
foreach ($use in $ownedUses) {
    if (-not $ownedDeclared[$use.Owner].ContainsKey($use.Key)) {
        Add-Finding 'saved-data' 'Error' $use.Rel $use.Line "names the $($ownerOfName[$use.Owner]) key '$($use.Key)', which its owner does not declare (Keys, or DeclareKey in the file that owns it)"
    }
}
# A declared key its module never names: the module file must name it (as a word, outside comments) besides the
# declaration; Tests/ modules are out of the lint
foreach ($owner in $ownedDeclared.Keys) {
    foreach ($key in $ownedDeclared[$owner].Keys) {
        $entry = $ownedDeclared[$owner][$key]
        if ($entry.Module.StartsWith('Tests/')) { continue }
        $moduleText = $ownedTexts[$entry.Module]
        $count = 0
        if ($moduleText) {
            $code = (($moduleText -split "`r?`n") | ForEach-Object { $_ -replace '--.*$', '' }) -join "`n"
            $count = [regex]::Matches($code, '\b' + [regex]::Escape($key) + '\b').Count
        }
        $declaredInModule = ($entry.At -split ':')[0] -eq $entry.Module
        if ($count -gt [int]$declaredInModule) { continue }
        $at = $entry.At -split ':'
        Add-Finding 'saved-data' 'Error' $at[0] ([int]$at[1]) "declares the $($ownerOfName[$owner]) key '$key' for $($entry.Module), which never names it; fix the module, or retire the key in its owner"
    }
}
Write-Timing 'saved-data'

# --- saved-data-writes: no write into a record an owner handed out, outside the key's module -----------------------
foreach ($rel in $ownLuaFiles) {
    if ($rel.StartsWith('Tests/') -or $rel.StartsWith('SavedVariables/')) { continue }
    $text = $ownedTexts[$rel]
    if (-not $text.Contains('SavedVariables')) { continue }
    $aliases = @{}
    foreach ($m in [regex]::Matches($text, 'local\s+(\w+)\s*=\s*addon\.SavedVariables\.(\w+)\b(?!\s*\()')) {
        if ($ownerOfName.ContainsKey($m.Groups[2].Value)) { $aliases[$m.Groups[1].Value] = $m.Groups[2].Value }
    }
    $ownerExpr = '(?:addon\.SavedVariables\.(\w+)|\b(' + $(if ($aliases.Count) { ($aliases.Keys) -join '|' } else { '__no_alias__' }) + '))'
    $handed = @{} # local name -> what it holds, for the message
    $lineNo = 0
    foreach ($line in ($text -split "`r?`n")) {
        $lineNo++
        $code = $line -replace '--.*$', ''
        # a record from an owner: local x = <owner>.Get("<key>")..., or local x = <owner>.<Function>(...) (not Table: the
        # module's own), unless this file is the key's module
        if ([regex]::IsMatch($code, $ownerExpr + '\.Data\(')) {
            Add-Finding 'saved-data' 'Error' $rel $lineNo "calls an owner's Data(), the raw table, which only SavedVariables/ and the test write check use: use Get, or an owner function"
        }
        $setHere = $null
        $m = [regex]::Match($code, '^\s*local\s+(\w+)\s*=\s*' + $ownerExpr + '\.(\w+)\(\s*(?:"([^"]+)")?')
        if ($m.Success -and @('Table', 'Data', 'Whole') -notcontains $m.Groups[4].Value) {
            $local, $fn, $key = $m.Groups[1].Value, $m.Groups[4].Value, $m.Groups[5].Value
            $owner = if ($m.Groups[2].Success) { $m.Groups[2].Value } else { $aliases[$m.Groups[3].Value] }
            $module = if ($key -and $ownedDeclared.ContainsKey($owner) -and $ownedDeclared[$owner].ContainsKey($key)) { $ownedDeclared[$owner][$key].Module } else { $null }
            if ($fn -eq 'Get' -and $module -eq $rel) { $handed.Remove($local) }
            elseif ($ownedDeclared.ContainsKey($owner)) { $handed[$local] = "$owner.$fn"; $setHere = $local }
        }
        # a local taken from a handed record by index, or a for loop's value over one
        if ($handed.Count) {
            $names = '(' + (($handed.Keys | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')'
            $d = [regex]::Match($code, '^\s*local\s+(\w+)\s*=\s*' + $names + '\s*(?:\[|\.)')
            if ($d.Success) { $handed[$d.Groups[1].Value] = $handed[$d.Groups[2].Value]; $setHere = $d.Groups[1].Value }
            $f = [regex]::Match($code, '^\s*for\s+\w+\s*,\s*(\w+)\s+in\s+(?:next\s*,\s*|pairs\(\s*|ipairs\(\s*)' + $names + '\b')
            if ($f.Success) { $handed[$f.Groups[1].Value] = $handed[$f.Groups[2].Value] }
            $w = [regex]::Match($code, '^\s*' + $names + '\s*(?:\[[^\]]*\]|\.\w+)+\s*=(?!=)')
            if (-not $w.Success) { $w = [regex]::Match($code, '\b(?:tinsert|tremove|table\.insert|table\.remove|wipe)\(\s*' + $names + '\b') }
            if ($w.Success) {
                $name = $w.Groups[1].Value
                Add-Finding 'saved-data-writes' 'Error' $rel $lineNo "writes into '$name', a record from $($handed[$name]): write it through an owner function (SavedVariables/; docs/work/2026-12-07-saved-data-owners)"
            }
        }
        # a local of the same name declared again with anything else is no longer a handed record
        $redeclared = [regex]::Match($code, '^\s*local\s+(\w+)\s*=')
        if ($redeclared.Success -and $redeclared.Groups[1].Value -ne $setHere) { $handed.Remove($redeclared.Groups[1].Value) }
        # straight into a Get: <owner>.Get("<key>")[...] = or .x =, or tinsert(<owner>.Get(...
        $g = [regex]::Match($code, $ownerExpr + '\.Get\(\s*"([^"]+)"\s*\)\s*(?:\[[^\]]*\]|\.\w+)+\s*=(?!=)')
        if (-not $g.Success) { $g = [regex]::Match($code, '\b(?:tinsert|tremove|table\.insert|table\.remove|wipe)\(\s*' + $ownerExpr + '\.Get\(\s*"([^"]+)"') }
        if ($g.Success) {
            $owner = if ($g.Groups[1].Success) { $g.Groups[1].Value } else { $aliases[$g.Groups[2].Value] }
            $key = $g.Groups[3].Value
            $module = if ($ownedDeclared.ContainsKey($owner) -and $ownedDeclared[$owner].ContainsKey($key)) { $ownedDeclared[$owner][$key].Module } else { $null }
            if ($module -ne $rel) {
                Add-Finding 'saved-data-writes' 'Error' $rel $lineNo "writes into '$key', a record from $owner.Get: write it through an owner function (SavedVariables/; docs/work/2026-12-07-saved-data-owners)"
            }
        }
    }
}
Write-Timing 'saved-data-writes'

# --- settings-choices: a dropdown's numbers go by name ----------------------------------------------------------------
# Krowi 2026-11-27, Blizzard's way: each number a dropdown saves is written once, in a names table (addon.Enum in
# Settings/Enum.lua, a feature's own Enum), and its default, its choices and the code that reads it use the
# names. Found here: a setting compared with a literal number (Get("<key>") == 2), and a literal number default that is
# no slider's (no Min) in a declaration or a feature's Defaults. A setting whose number is no choice of a fixed list is
# listed below. Always tree-wide.
# Numbers that are no fixed list's: the weekday (Blizzard's CALENDAR_WEEKDAY_NAMES, -1 the client's), the micro button's
# and tab priority's tab (an index into the tab list, built at run time), the search previews (a slider whose limits its
# row works out)
$settingsIndexes = @('calendar.firstWeekDay', 'window.microButtonTab', 'window.tabPriority.tab', 'searchBox.numberOfSearchPreviews')
foreach ($rel in $ownLuaFiles) {
    $text = [Text.Encoding]::UTF8.GetString($fileBytes[$rel])
    if (-not ($text.Contains('ettings.Get(') -or $text.Contains('Declare(') -or $rel -like 'Features/*/Options.lua')) { continue }
    $lineNo = 0
    foreach ($line in ($text -split "`r?`n")) {
        $lineNo++
        $code = $line -replace '--.*$', ''
        foreach ($m in [regex]::Matches($code, '\b[Ss]ettings\.Get\(\s*"([^"]+)"\s*\)\s*[~=]=\s*-?\d')) {
            if ($settingsIndexes -contains $m.Groups[1].Value) { continue }
            Add-Finding 'settings-choices' 'Error' $rel $lineNo "compares '$($m.Groups[1].Value)' with a bare number: name its choices (addon.Enum, Settings/Enum.lua, or the feature's Enum) and compare with the name"
        }
        $default = [regex]::Match($code, '\bDeclare\(\s*"([^"]+)"[^)]*\bDefault\s*=\s*-?\d')
        if (-not $default.Success -and $rel -like 'Features/*/Options.lua') {
            $default = [regex]::Match($code, '^\s*\["([a-z]\w*(?:\.\w+)+)"\]\s*=\s*(?:\{[^}]*\bDefault\s*=\s*)?-?\d')
        }
        if ($default.Success -and $code -notmatch '\bMin\s*=' -and $settingsIndexes -notcontains $default.Groups[1].Value) {
            Add-Finding 'settings-choices' 'Error' $rel $lineNo "gives '$($default.Groups[1].Value)' a bare number default that is no slider's: name its choices and default to the name, or list it in `$settingsIndexes if its number is no choice of a fixed list"
        }
    }
}
Write-Timing 'settings-choices'

# --- luarc: .luarc.json diagnostics.globals stays exact ------------------------------------------
# The language server resolves the WoW API and FrameXML (ketho.wow-api annotations) and every global
# an addon file assigns by itself, so the list holds only what it cannot see: global strings,
# Classic-only frames and API, third-party addon globals, frames the addon creates by name in Lua or
# XML. An entry nobody reads is stale, an entry an addon file assigns is redundant; both are errors
# so the list cannot rot the way the old 600-line settings.json block did.
$luarcRel = '.luarc.json'
$luarcPath = Join-Path $root $luarcRel
if ((Test-Path $luarcPath) -and $readGlobals.Count -gt 0) {
    $luarcText = [IO.File]::ReadAllText($luarcPath)
    $luarcLines = $luarcText -split "`r?`n"
    function Get-LuarcLine([string]$name) {
        for ($n = 0; $n -lt $luarcLines.Count; $n++) { if ($luarcLines[$n] -cmatch ('^\s*"' + [regex]::Escape($name) + '"')) { return $n + 1 } }
        return 1
    }
    $listed = @()
    try {
        $luarc = $luarcText | ConvertFrom-Json -AsHashtable
        foreach ($key in 'diagnostics.globals', 'Lua.diagnostics.globals') { if ($luarc.ContainsKey($key)) { $listed = @($luarc[$key]) } }
    }
    catch { Add-Finding 'luarc' 'Error' $luarcRel 1 "not valid JSON: $($_.Exception.Message)" }
    $seen = [hashtable]::new([StringComparer]::Ordinal)
    foreach ($name in $listed) {
        $n = Get-LuarcLine $name
        if ($seen.ContainsKey($name)) { Add-Finding 'luarc' 'Error' $luarcRel $n "'$name' is listed twice in diagnostics.globals"; continue }
        $seen[$name] = $true
        if (-not $readGlobals.ContainsKey($name)) {
            Add-Finding 'luarc' 'Error' $luarcRel $n "'$name' is in diagnostics.globals but no addon Lua file reads it; remove the stale entry"
        }
        elseif ($setGlobals.ContainsKey($name)) {
            Add-Finding 'luarc' 'Error' $luarcRel $n "'$name' is in diagnostics.globals but an addon Lua file assigns it, so the language server already knows it; remove the entry"
        }
    }
    $sorted = [string[]]$listed
    [Array]::Sort($sorted, [StringComparer]::Ordinal)
    for ($i = 0; $i -lt $listed.Count; $i++) {
        if ($listed[$i] -cne $sorted[$i]) {
            Add-Finding 'luarc' 'Error' $luarcRel (Get-LuarcLine $listed[$i]) "diagnostics.globals is not sorted (ordinal, upper case first); '$($sorted[$i])' belongs here"
            break
        }
    }
}
Write-Timing 'luarc'

# --- luals: the editor's own diagnostics, tree-wide ----------------------------------------------
# Runs the Lua language server the VS Code extension sumneko.lua installs, with the WoW annotations
# from ketho.wow-api, on the whole tree. Nothing is downloaded; without the extensions the rule is
# skipped. The config handed over is .luarc.json plus the annotation folders as workspace.library,
# which is what the editor sees (the extension injects that path through the user settings, and
# .vscode/settings.json decides whether the FrameXML annotations are on). About 30 s, so it is part
# of full runs only unless -Luals is given.
if (-not $ChangedOnly -or $Luals) {
    $extRoots = @(Get-ChildItem -Path $env:USERPROFILE -Directory -Filter '.vscode*' -Force -ErrorAction SilentlyContinue |
        ForEach-Object { Join-Path $_.FullName 'extensions' } | Where-Object { Test-Path $_ })
    $lsExe = $extRoots | ForEach-Object { Get-ChildItem -Path $_ -Directory -Filter 'sumneko.lua-*' } | Sort-Object Name -Descending |
        ForEach-Object { Join-Path $_.FullName 'server\bin\lua-language-server.exe' } | Where-Object { Test-Path $_ } | Select-Object -First 1
    $annotations = $extRoots | ForEach-Object { Get-ChildItem -Path $_ -Directory -Filter 'ketho.wow-api-*' } | Sort-Object Name -Descending |
        ForEach-Object { Join-Path $_.FullName 'Annotations' } | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($lsExe -and $annotations -and (Test-Path $luarcPath)) {
        $settingsPath = Join-Path $root '.vscode\settings.json'
        $settingsText = if (Test-Path $settingsPath) { [IO.File]::ReadAllText($settingsPath) } else { '' }
        $cfg = [IO.File]::ReadAllText($luarcPath) | ConvertFrom-Json -AsHashtable
        $cfg.Remove('$schema')
        $library = @((Join-Path $annotations 'Core').Replace('\', '/'))
        if ($settingsText -match '"wowAPI\.luals\.frameXML"\s*:\s*true') { $library += (Join-Path $annotations 'FrameXML').Replace('\', '/') }
        $cfg['workspace.library'] = $library
        $tmpCfg = Join-Path ([IO.Path]::GetTempPath()) "kaf-luals-$PID.json"
        $tmpOut = Join-Path ([IO.Path]::GetTempPath()) "kaf-luals-$PID.out.json"
        [IO.File]::WriteAllText($tmpCfg, ($cfg | ConvertTo-Json -Depth 5))
        Remove-Item $tmpOut -ErrorAction SilentlyContinue
        $ErrorActionPreference = 'Continue'
        $null = & $lsExe "--check=$root" "--configpath=$tmpCfg" '--checklevel=Warning' '--check_format=json' "--check_out_path=$tmpOut" 2>&1
        $ErrorActionPreference = 'Stop'
        if (Test-Path $tmpOut) {   # not written when the check is clean
            $result = [IO.File]::ReadAllText($tmpOut) | ConvertFrom-Json -AsHashtable
            foreach ($uri in $result.Keys) {
                $full = [Uri]::UnescapeDataString(($uri -replace '^file:///', '')).Replace('/', '\')
                if (-not $full.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) { continue }
                $rel = ConvertTo-RelativePath $full
                foreach ($d in $result[$uri]) {
                    $sev = if ($d.severity -eq 1 -or $changed.ContainsKey($rel)) { 'Error' } else { 'Warning' }
                    Add-Finding 'luals' $sev $rel ([int]$d.range.start.line + 1) "[$($d.code)] $($d.message)"
                }
            }
        }
        Remove-Item $tmpCfg, $tmpOut -ErrorAction SilentlyContinue
    }
    else { Write-Verbose 'luals: skipped, needs the VS Code extensions sumneko.lua and ketho.wow-api' }
}
Write-Timing 'luals'

# --- data-load: evaluate Api + DataAddons headlessly for each client -----------------------------
$loader = Join-Path $root '.claude\tools\headless\load-data.lua'
if ($lua -and (Test-Path $lua) -and (Test-Path $loader)) {
    $ErrorActionPreference = 'Continue'
    $out = & $lua $loader $root Both 2>&1 | ForEach-Object { "$_" }   # runs Retail and Classic, cross-checks references
    $ErrorActionPreference = 'Stop'
    foreach ($line in $out) {
        $m = [regex]::Match($line, '^(warning: )?(.*?):(\d+): (.*)$')   # a "warning: " prefix marks tracked debt the loader reports without failing
        if ($m.Success) {
            $severity = if ($m.Groups[1].Success) { 'Warning' } else { 'Error' }
            Add-Finding 'data-load' $severity $m.Groups[2].Value ([int]$m.Groups[3].Value) $m.Groups[4].Value
        }
    }
}
Write-Timing 'data-load'

# --- unit-tests: every headless suite behaves as its scenarios' Recorded fields say ---------------
$runner = Join-Path $root '.claude\tools\headless\run-tests.lua'
if ($lua -and (Test-Path $lua) -and (Test-Path $runner)) {
    $ErrorActionPreference = 'Continue'
    $out = & $lua $runner $root -check 2>&1 | ForEach-Object { "$_" }
    $ErrorActionPreference = 'Stop'
    foreach ($line in $out) {
        $m = [regex]::Match($line, '^(.*?):(\d+): (.*)$')
        if ($m.Success) { Add-Finding 'unit-tests' 'Error' $m.Groups[1].Value ([int]$m.Groups[2].Value) $m.Groups[3].Value }
    }
}
Write-Timing 'unit-tests'

# --- category-snapshot: the category tree still matches the recorded baseline ---------------------
# The data load reports success for a category node it silently drops - that is how nineteen
# subtrees vanished on 2026-09-20 with load-data at 0 problems. This rule compares the whole parsed
# tree, per client, against a committed baseline, so a structural change has to be looked at.
$snapshot = Join-Path $root '.claude\tools\headless\snapshot-categories.lua'
if ($lua -and (Test-Path $lua) -and (Test-Path $snapshot)) {
    $ErrorActionPreference = 'Continue'
    $out = & $lua $snapshot $root Both -check 2>&1 | ForEach-Object { "$_" }
    $ErrorActionPreference = 'Stop'
    foreach ($line in $out) {
        $m = [regex]::Match($line, '^(.*?):(\d+): (.*)$')
        if ($m.Success) { Add-Finding 'category-snapshot' 'Error' $m.Groups[1].Value ([int]$m.Groups[2].Value) $m.Groups[3].Value }
    }
}

Write-Timing 'category-snapshot'

# --- data-snapshot: achievement, zone and registry data still match the recorded baseline ---------
# The data load proves the data loads, not that it builds what it did before: a changed faction,
# anchor, reward type, patch or zone placement loads cleanly either way. This rule compares every
# data-derived achievement property, every zone placement and the registries they resolve against,
# per client, with committed baselines, so such a change is a reviewed diff (headless/snapshot-data.lua).
$dataSnapshot = Join-Path $root '.claude\tools\headless\snapshot-data.lua'
if ($lua -and (Test-Path $lua) -and (Test-Path $dataSnapshot)) {
    $ErrorActionPreference = 'Continue'
    $out = & $lua $dataSnapshot $root Both -check 2>&1 | ForEach-Object { "$_" }
    $ErrorActionPreference = 'Stop'
    foreach ($line in $out) {
        $m = [regex]::Match($line, '^(.*?):(\d+): (.*)$')
        if ($m.Success) { Add-Finding 'data-snapshot' 'Error' $m.Groups[1].Value ([int]$m.Groups[2].Value) $m.Groups[3].Value }
    }
}
Write-Timing 'data-snapshot'

# --- lookup-placeholders: designated DB lookup scripts must be left with empty placeholders -----
# The placeholder is the parameter's default in the script's param() block ([string[]] $Ids = @()), so passing
# -Ids needs no edit; an edited default must be reset. A multi-line @( on its own counts as filled.
$typePrefix = '^\s*(\[[\w.\[\]]+\]\s*)*'
foreach ($script in Get-ChildItem -Path (Join-Path $root '.claude\skills') -Recurse -Filter '_*.ps1') {
    $rel = ConvertTo-RelativePath $script.FullName
    $n = 0
    foreach ($line in Get-Content -LiteralPath $script.FullName) {
        $n++
        $filled = ($line -match ($typePrefix + '\$(ids|terms|names)\s*=\s*@\(') -and $line -notmatch '@\(\s*\)') -or
            $line -match ($typePrefix + '\$(table|name)\s*=\s*"[^"]')
        if ($filled) {
            $sev = if ($changed.ContainsKey($rel)) { 'Error' } else { 'Warning' }
            Add-Finding 'lookup-placeholders' $sev $rel $n 'lookup script committed with values in its placeholder; pass them as parameters (-Ids, -Terms, -Names) or reset the default to @() / "" after running (.claude/rules/data.md, Lookup scripts)'
        }
    }
}
Write-Timing 'lookup-placeholders'

# --- pinned-build: a typed build string goes stale with the next patch ---------------------------
# The lookups returned NOTFOUND for new ids because ten scripts each pinned a different build, some two
# patches old. The kit's Get-WowBuilds.ps1 resolves the current ones from the server.
foreach ($script in @(Get-ChildItem -Path (Join-Path $root '.claude\skills') -Recurse -Filter '*.ps1') + @(Get-ChildItem -Path (Join-Path $root 'raw') -Filter '*.ps1')) {
    $rel = ConvertTo-RelativePath $script.FullName
    $n = 0
    foreach ($line in Get-Content -LiteralPath $script.FullName) {
        $n++
        if ($line -match '^\s*\$build\s*=\s*["'']\d') {
            $sev = if ($changed.ContainsKey($rel)) { 'Error' } else { 'Warning' }
            Add-Finding 'pinned-build' $sev $rel $n 'hard-coded game build; dot-source .claude\tools\KitPath.ps1 and "$KitTools\Get-WowBuilds.ps1", then take (Get-WowBuilds)[$Client] (KAF_RETAIL_PRODUCT=wowxptr for the PTR)'
        }
    }
}
Write-Timing 'pinned-build'

# --- work-items: docs/work/<issue>-<slug>/ folders have the shape docs/sdlc-playbook.md gives them --
# The rule is in WorkItems.ps1, so its fixtures can run it (Test-WorkItems.ps1); a folder is a brief.md folder or,
# from before 2026-11-30, an intent.md one
. (Join-Path $PSScriptRoot 'WorkItems.ps1')
foreach ($f in @(Get-WorkItemFindings (Join-Path $root 'docs\work') 'docs/work')) {
    $sev = if (@($changed.Keys | Where-Object { $_ -like "docs/work/$($f.Folder)/*" }).Count) { 'Error' } else { 'Warning' }
    Add-Finding 'work-items' $sev $f.Path $f.Line $f.Message
}
Write-Timing 'work-items'

# --- instructions: CLAUDE.md and the path rules stay inside their budgets (docs/work/2026-11-09-lean-instructions) --
# CLAUDE.md loads into every call and every general-purpose subagent; a path rule loads once a file its paths match is
# read or edited, and a rule without valid paths: frontmatter loads into every call like CLAUDE.md
$instructionFiles = @()
if (Test-Path (Join-Path $root 'CLAUDE.md')) { $instructionFiles += @{ Full = (Join-Path $root 'CLAUDE.md'); MaxBytes = 16384; MaxLines = 200; IsRule = $false } }
$rulesDir = Join-Path $root '.claude\rules'
if (Test-Path $rulesDir) {
    foreach ($f in Get-ChildItem -Path $rulesDir -Recurse -File -Filter '*.md') { $instructionFiles += @{ Full = $f.FullName; MaxBytes = 8192; MaxLines = 0; IsRule = $true } }
}
foreach ($i in $instructionFiles) {
    $rel = ConvertTo-RelativePath $i.Full
    $sev = if ($changed.ContainsKey($rel)) { 'Error' } else { 'Warning' }
    $bytes = (Get-Item -LiteralPath $i.Full).Length
    $lines = @(Get-Content -LiteralPath $i.Full -Encoding UTF8)
    if ($bytes -gt $i.MaxBytes) {
        Add-Finding 'instructions' $sev $rel 1 "$bytes bytes, over the budget of $($i.MaxBytes); what one area of code needs goes into a path rule (.claude/rules/), a procedure into a skill, detail into docs (CLAUDE.md, Instructions)"
    }
    if ($i.MaxLines -and $lines.Count -gt $i.MaxLines) {
        Add-Finding 'instructions' $sev $rel $lines.Count "$($lines.Count) lines, over the budget of $($i.MaxLines) (CLAUDE.md, Instructions)"
    }
    if ($i.IsRule) {
        $close = -1
        if ($lines.Count -and $lines[0] -eq '---') { for ($n = 1; $n -lt $lines.Count; $n++) { if ($lines[$n] -eq '---') { $close = $n; break } } }
        $hasPaths = $close -ge 2 -and @($lines[1..($close - 1)] | Where-Object { $_ -match '^paths:' }).Count
        if (-not $hasPaths) {
            Add-Finding 'instructions' $sev $rel 1 "no '---' frontmatter with a paths: key; without it a rule loads into every call like CLAUDE.md"
        }
    }
}
Write-Timing 'instructions'

# --- mapverifier: raw/MapVerifier.csv must be valid and in canonical form (Sync-MapVerifier.ps1 -Verify) --
$mvSync = Join-Path $root '.claude\skills\sync-mapverifier\Sync-MapVerifier.ps1'
if ((Test-Path $mvSync) -and (-not $ChangedOnly -or $changed.ContainsKey('raw/MapVerifier.csv'))) {
    $ErrorActionPreference = 'Continue'
    $out = & $mvSync -Verify *>&1 | ForEach-Object { "$_" }
    $ErrorActionPreference = 'Stop'
    foreach ($line in $out) {
        $m = [regex]::Match($line, '^(?:\[ERROR\]|FAIL —)\s+(.*)$')
        if (-not $m.Success) { continue }
        $msg = $m.Groups[1].Value
        $n = 1
        $lm = [regex]::Match($msg, '^line (\d+):')
        if ($lm.Success) { $n = [int]$lm.Groups[1].Value }
        Add-Finding 'mapverifier' 'Error' 'raw/MapVerifier.csv' $n $msg
    }
}
Write-Timing 'mapverifier'

# --- Diff-based rules: semicolon, enus-autogen -------------------------------------------------
function Get-AddedLines([string]$rel) {
    # lines added vs HEAD as @{Line; Text}; every line for an untracked file
    $result = [System.Collections.Generic.List[object]]::new()
    if ($changed[$rel] -eq 'untracked') {
        $n = 0
        foreach ($line in ([Text.Encoding]::UTF8.GetString($fileBytes[$rel]) -split "`r?`n")) { $n++; $result.Add(@{ Line = $n; Text = $line }) }
        return $result
    }
    $newLine = 0
    foreach ($line in (git diff -U0 HEAD -- $rel 2>$null)) {
        if ($line -match '^@@ -\d+(?:,\d+)? \+(\d+)') { $newLine = [int]$Matches[1]; continue }
        if ($line.StartsWith('+++')) { continue }
        if ($line.StartsWith('+')) { $result.Add(@{ Line = $newLine; Text = $line.Substring(1) }); $newLine++ }
    }
    return $result
}
foreach ($rel in @($changed.Keys | Where-Object { $_ -like '*.lua' -and $_ -notlike 'Libs/*' -and (Test-AddonPath $_) -and $fileBytes.ContainsKey($_) })) {
    $added = Get-AddedLines $rel
    foreach ($a in $added) {
        if ($a.Text -match ';\s*(--.*)?$' -and $a.Text -notmatch '^\s*--') {
            Add-Finding 'semicolon' 'Error' $rel $a.Line 'trailing semicolon on an added line; new and edited code drops them (CLAUDE.md, Code style)'
        }
    }
    if ($rel -like 'Localization/*.lua' -and $rel -ne 'Localization/Shared.lua') {
        $marker = 0; $n = 0
        foreach ($line in ([Text.Encoding]::UTF8.GetString($fileBytes[$rel]) -split "`r?`n")) { $n++; if ($line -like '*AUTOGENTOKEN*') { $marker = $n; break } }
        foreach ($a in $added) {
            if ($marker -gt 0 -and $a.Line -lt $marker -and $a.Text -match '^\s*L\[') {
                Add-Finding 'enus-autogen' 'Error' $rel $a.Line 'string added above the AUTOGENTOKEN marker; new strings go directly below the "Exported at" line under it'
            }
        }
    }
}

Write-Timing 'diff rules'

# --- zone-decisions: raw/ZoneDataDecisions.md must agree with the ZoneData.lua files (offline checks) --
$zoneEval = Join-Path $root 'raw\Evaluate-ZoneDataDecisions.ps1'
$zoneTouched = $changed.Keys | Where-Object { $_ -eq 'raw/ZoneDataDecisions.md' -or $_ -like '*/ZoneData.lua' }
if (-not $kitMissing -and (Test-Path $zoneEval) -and (-not $ChangedOnly -or $zoneTouched)) {   # the evaluator dot-sources the kit's Get-WowBuilds
    $ErrorActionPreference = 'Continue'
    $out = & $zoneEval -SkipDb *>&1 | ForEach-Object { "$_" }   # *> : the evaluator reports through Write-Host (information stream)
    $ErrorActionPreference = 'Stop'
    foreach ($line in $out) {
        $m = [regex]::Match($line, '^\[(ERROR|WARN)\s*\]\s+(\S+)\s+(.*)$')
        if (-not $m.Success) { continue }
        $sev = if ($m.Groups[1].Value -eq 'ERROR') { 'Error' } else { 'Warning' }
        $n = 1
        $idm = [regex]::Match($m.Groups[3].Value, '\bID (\d+)\b')
        if ($idm.Success) {
            $hit = Select-String -LiteralPath (Join-Path $root 'raw\ZoneDataDecisions.md') -Pattern ('^\| ' + $idm.Groups[1].Value + ' \|') | Select-Object -First 1
            if ($hit) { $n = $hit.LineNumber }
        }
        Add-Finding 'zone-decisions' $sev 'raw/ZoneDataDecisions.md' $n "$($m.Groups[2].Value): $($m.Groups[3].Value)"
    }
}
Write-Timing 'zone-decisions'

# --- changelog ---------------------------------------------------------------------------------
$codeChanged = @($changed.Keys | Where-Object { (Test-AddonPath $_) -and $_ -notlike '*.md' -and $_ -notlike 'Libs/*' })
if ($codeChanged.Count -gt 0 -and -not $changed.ContainsKey('_Packaging/Changelog.md')) {
    Add-Finding 'changelog' 'Warning' '_Packaging/Changelog.md' 1 "addon files changed ($($codeChanged.Count)) but the changelog was not; every user-visible change needs a line under the next version"
}

# --- kit: without Krowi_ClaudeKit the rules that need its Lua did not run ------------------------------
if ($kitMissing) {
    Add-Finding 'kit' 'Warning' '.claude/tools/KitPath.ps1' 1 "$kitMissing Not run: lua-syntax, globals, removed-api, deprecated-api, luarc, data-load, unit-tests, category-snapshot, data-snapshot, zone-decisions."
}

# --- Report ------------------------------------------------------------------------------------
# Check-Repo.ignore: one "<rule or *> <path glob> [<name>]" per line, # comments; for deliberate exceptions
$ignore = @()
$ignoreFile = Join-Path $PSScriptRoot 'Check-Repo.ignore'
if (Test-Path $ignoreFile) {
    foreach ($line in Get-Content $ignoreFile) {
        $t = ($line -replace '#.*$', '').Trim()
        # an optional third field narrows the exception to findings about that name ('<name>' in the message), so one
        # deliberate read does not hide every other finding of the rule in the file
        if ($t -match '^(\S+)\s+(\S+)(?:\s+(\S+))?$') { $ignore += @{ Rule = $Matches[1]; Path = $Matches[2]; Name = $Matches[3] } }
    }
}
$alwaysOn = @('section-order', 'dup-id', 'client-copy', 'saved-variables', 'lua-syntax', 'globals', 'removed-api', 'deprecated-api', 'library-names', 'util-flags', 'background-jobs', 'luarc', 'data-load', 'unit-tests', 'category-snapshot', 'data-snapshot', 'zone-decisions', 'mapverifier', 'changelog', 'kit', 'feature-boundary', 'feature-texts', 'locale-missing', 'instructions', 'settings-direct', 'settings-keys', 'settings-choices', 'saved-data', 'saved-data-writes')
$report = $findings | Where-Object {
    $f = $_
    -not ($ignore | Where-Object { ($_.Rule -eq '*' -or $_.Rule -eq $f.Rule) -and $f.Path -like $_.Path -and (-not $_.Name -or $f.Message.Contains("'$($_.Name)'")) })
}
if ($ChangedOnly) {
    $report = $report | Where-Object { $changed.ContainsKey($_.Path) -or ($alwaysOn -contains $_.Rule) -or ($_.Rule -eq 'files-xml' -and $_.Message -like 'registered file does not exist*') }
}
$report = @($report | Sort-Object Path, Line, Rule)
foreach ($f in $report) { '{0}:{1}: [{2}] {3}: {4}' -f $f.Path, $f.Line, $f.Rule, $f.Severity, $f.Message }
$errors = @($report | Where-Object Severity -eq 'Error').Count
$warnings = @($report | Where-Object Severity -eq 'Warning').Count
"Check-Repo: $($ownLuaFiles.Count) Lua files, $($changed.Count) changed; $errors error(s), $warnings warning(s)"
exit $(if ($errors -gt 0) { 1 } else { 0 })