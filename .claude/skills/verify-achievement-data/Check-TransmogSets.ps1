# Compare every TransmogSetData.lua with the game database: which sets count for which achievement.
# An achievement of this kind has a criteria of type 205 (collect any set of a transmog set group); its asset is the
# TransmogSetGroup id, and the group's TransmogSet rows are the achievement's sets. Nothing is matched by name.
# A set with flag 1 is never shown in the wardrobe (weapon arsenals, cloak racks, unused sets); no data file lists one, so
# they are left out of the comparison and only counted.
# Pass -Ids 61843,63472 to print the sets of those achievements only; without it every achievement is compared and
# only the differences are printed (-All prints the equal ones too).
# Pre-requisite: wow.tools.local must already be running (add-zone-data\_start_server.ps1).
# Output: one header line per achievement (achievement, set group, build), then missing sets (in the group, not in the
# file), extra sets (in the file, but hidden or not in the group) and, with -Ids, every set as
# id | name | description | class mask | parent set | flags | tracking quest | set group | patch | order | player condition.
# $env:KAF_RETAIL_PRODUCT = "wowxptr" points it at a patch still on the PTR, as in the other lookup scripts.
param(
    [string[]] $Ids = @(),
    [switch] $All
)
. "$PSScriptRoot\..\..\tools\KitPath.ps1"
. "$KitTools\Get-WowBuilds.ps1"
$baseUrl = "http://localhost:5000"
$build = (Get-WowBuilds -BaseUrl $baseUrl).Retail
$dataAddons = Join-Path $PSScriptRoot "..\..\..\DataAddons"

function Decode-Html([string]$s) { $s -replace '&#39;', "'" -replace '&amp;', '&' -replace '&quot;', '"' }
function Read-Dbc([string]$table, [string]$filter = "") {
    $body = "draw=1&start=0&length=200000$filter"
    $json = (Invoke-WebRequest "$baseUrl/dbc/data/$table/?build=$build&locale=enUS" -Method POST -Body $body `
        -ContentType "application/x-www-form-urlencoded" -UseBasicParsing).Content | ConvertFrom-Json
    if ($json.error) { throw "$table on ${build}: $($json.error)" }
    foreach ($row in $json.data) { , $row }
}
function Read-ByValue([string]$table, [int]$column, $values) {
    # In batches, so that the pattern stays short
    $values = @($values | Select-Object -Unique)
    for ($i = 0; $i -lt $values.Count; $i += 200) {
        $pattern = '^(' + ($values[$i..([Math]::Min($i + 199, $values.Count - 1))] -join '|') + ')$'
        foreach ($row in (Read-Dbc $table "&columns[$column][search][value]=$pattern&columns[$column][search][regex]=true")) { , $row }
    }
}
function Add-Group([string]$tree, $groups) {
    if (-not $groupsOfTree.ContainsKey($tree)) { $groupsOfTree[$tree] = [Collections.Generic.SortedSet[int]]::new() }
    foreach ($group in @($groups)) { [void]$groupsOfTree[$tree].Add($group) }
}

# --- The database: criteria (0=ID 1=Type 2=Asset) -> criteriatree (0=ID 2=Parent 5=CriteriaID) -> achievement
# (1=Title_lang 3=ID 14=Criteria_tree) -------------------------------------------------------------------------------
$groupOfCriteria = @{}
foreach ($row in @(Read-ByValue 'criteria' 1 @(205))) { $groupOfCriteria["$($row[0])"] = [int]$row[2] }
$groupsOfTree = @{}   # tree id -> the set groups below it
$parents = @{}
foreach ($row in @(Read-ByValue 'criteriatree' 5 $groupOfCriteria.Keys)) {
    $group = $groupOfCriteria["$($row[5])"]
    Add-Group "$($row[0])" $group
    if ("$($row[2])" -ne '0') { Add-Group "$($row[2])" $group; $parents["$($row[2])"] = $true }
}
while ($parents.Count -gt 0) {
    $next = @{}
    foreach ($row in @(Read-ByValue 'criteriatree' 0 $parents.Keys)) {
        if ("$($row[2])" -eq '0') { continue }
        Add-Group "$($row[2])" @($groupsOfTree["$($row[0])"])
        $next["$($row[2])"] = $true
    }
    $parents = $next
}
$achievements = @{}
foreach ($row in @(Read-ByValue 'achievement' 14 $groupsOfTree.Keys)) {
    $achievements[[int]$row[3]] = @{ Title = Decode-Html $row[1]; Groups = @($groupsOfTree["$($row[14])"]) }
}

# transmogset: 0=Name_lang 1=ID 2=ClassMask 3=TrackingQuestID 4=Flags 5=TransmogSetGroupID 6=ItemNameDescriptionID
# 7=ParentTransmogSetID 10=PatchIntroduced 11=UiOrder 12=PlayerConditionID
$sets = @{}
$setsOfGroup = @{}
foreach ($row in @(Read-Dbc 'transmogset')) {
    $sets[[int]$row[1]] = $row
    $setsOfGroup[[int]$row[5]] += @([int]$row[1])
}
$groupNames = @{}   # transmogsetgroup: 0=ID 1=Name_lang
foreach ($row in @(Read-Dbc 'transmogsetgroup')) { $groupNames[[int]$row[0]] = Decode-Html $row[1] }
$descriptions = @{}   # itemnamedescription: 0=ID 1=Description_lang
foreach ($row in @(Read-Dbc 'itemnamedescription')) { $descriptions["$($row[0])"] = Decode-Html $row[1] }
function Test-Hidden([int]$id) { (([int]$sets[$id][4]) -band 1) -ne 0 }
function Format-Set([int]$id) {
    $row = $sets[$id]
    if (-not $row) { return "$id | not in the database" }
    "$id | $(Decode-Html $row[0]) | $($descriptions["$($row[6])"]) | $($row[2]) | $($row[7]) | $($row[4]) | $($row[3]) | $($row[5]) $($groupNames[[int]$row[5]]) | $($row[10]) | $($row[11]) | $($row[12])"
}

# --- The data files ---------------------------------------------------------------------------------------------------
$inFiles = @{}
$problems = 0
foreach ($file in Get-ChildItem $dataAddons -Recurse -Filter "TransmogSetData.lua" | Where-Object { $_.Directory.Name -match '^\d\d_' }) {
    $filesXml = [IO.File]::ReadAllText((Join-Path $file.Directory.FullName 'Files.xml')) -replace '(?s)<!--.*?-->', ''
    if ($filesXml -notmatch '"TransmogSetData\.lua"') { Write-Host "!! $($file.Directory.Name)\TransmogSetData.lua is not in its Files.xml, so the game never loads it"; $problems++; continue }
    $text = [IO.File]::ReadAllText($file.FullName) -replace '--[^\r\n]*', ''
    foreach ($match in [regex]::Matches($text, '\{\s*(\d+)\s*,\s*\{([\d,\s]*)\}\s*,?\s*\}')) {
        if ($inFiles[[int]$match.Groups[1].Value]) { Write-Host "!! $($match.Groups[1].Value) has more than one entry, again in $($file.Directory.Name)"; $problems++ }
        $inFiles[[int]$match.Groups[1].Value] = @{
            File = $file.Directory.Name
            Sets = @([regex]::Matches($match.Groups[2].Value, '\d+') | ForEach-Object { [int]$_.Value })
        }
    }
}

# --- The comparison ---------------------------------------------------------------------------------------------------
$equal = 0; $different = 0; $absent = 0
$wanted = if ($Ids.Count -gt 0) { @($Ids | ForEach-Object { [int]$_ }) } else { @(@($achievements.Keys) + @($inFiles.Keys) | Sort-Object -Unique) }
foreach ($id in $wanted) {
    $achievement = $achievements[$id]
    $entry = $inFiles[$id]
    if (-not $achievement) {
        Write-Host "== $id has no set group criteria on $build$(if ($entry) { " but is in $($entry.File)" }) =="
        $different++
        continue
    }
    $inGroup = @($achievement.Groups | ForEach-Object { $setsOfGroup[$_] } | Where-Object { $_ })
    $expected = @($inGroup | Where-Object { -not (Test-Hidden $_) })
    $hidden = $inGroup.Count - $expected.Count
    $listed = if ($entry) { @($entry.Sets) } else { @() }
    $missing = @($expected | Where-Object { $listed -notcontains $_ })
    $extra = @($listed | Where-Object { $expected -notcontains $_ })
    $repeated = @($listed | Group-Object | Where-Object Count -gt 1 | ForEach-Object Name)
    $same = $entry -and $missing.Count -eq 0 -and $extra.Count -eq 0 -and $repeated.Count -eq 0
    if (-not $entry) { $absent++ } elseif ($same) { $equal++ } else { $different++ }
    if ($same -and -not $All -and $Ids.Count -eq 0) { continue }
    $groupText = ($achievement.Groups | ForEach-Object { "$_ $($groupNames[$_])" }) -join ', '
    $fileText = if ($entry) { "$($entry.File): $($listed.Count) of $($expected.Count) sets" } else { "in no file, $($expected.Count) sets" }
    if ($hidden -gt 0) { $fileText += ", $hidden hidden" }
    Write-Host "== $id $($achievement.Title) [group $groupText; $fileText$(if ($same) { ', equal' })] =="
    if ($Ids.Count -gt 0) { foreach ($set in $inGroup) { Write-Host "  $(if (Test-Hidden $set) { 'hidden ' })$(Format-Set $set)" } }
    elseif ($entry) { foreach ($set in $missing) { Write-Host "  missing $(Format-Set $set)" } }
    foreach ($set in $extra) { Write-Host "  extra   $(Format-Set $set)" }
    if ($repeated.Count -gt 0) { Write-Host "  listed twice: $($repeated -join ', ')" }
}
Write-Host "Build ${build}: $($achievements.Count) achievements with a set group; $equal equal, $different different, $absent in no file, $problems file problem(s)"