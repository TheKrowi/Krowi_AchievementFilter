# Rows of a game table by an exact id in one column, whole rows, from wow.tools.local /dbc/data/<table>/.
# Pass -Table journalinstance -Ids 759,758; -Column is the place of the column to match (0 is the first).
# Output: one row per line, the fields joined with |, objects for a caller with -PassThru.
# -Client Classic queries the Classic build (the kit's tools\Get-WowBuilds.ps1). wow.tools.local must already be running.
param(
    [Parameter(Mandatory)] [ValidateSet('journalinstance', 'uimap', 'uimapxmapart', 'uimapart', 'loadingscreens', 'map', 'holidays', 'lfgdungeons')] [string] $Table,
    [Parameter(Mandatory)] [int[]] $Ids,
    [int] $Column = 0,
    [ValidateSet('Retail', 'Classic')] [string] $Client = 'Retail',
    [switch] $PassThru
)
. "$PSScriptRoot\..\..\tools\KitPath.ps1"
. "$KitTools\Get-WowBuilds.ps1"
$baseUrl = "http://localhost:5000"
$build = (Get-WowBuilds -BaseUrl $baseUrl)[$Client]
for ($i = 0; $i -lt $Ids.Count; $i += 40) {
    $part = $Ids[$i..([Math]::Min($i + 39, $Ids.Count - 1))]
    $body = "draw=1&start=0&length=2000&columns[$Column][search][value]=^($($part -join '|'))$&columns[$Column][search][regex]=true"
    $resp = Invoke-WebRequest "$baseUrl/dbc/data/$Table/?build=$build&locale=enUS" -Method POST -Body $body -ContentType "application/x-www-form-urlencoded" -UseBasicParsing
    foreach ($row in ($resp.Content | ConvertFrom-Json).data) {
        if ($PassThru) { , $row } else { $row -join '|' }
    }
}