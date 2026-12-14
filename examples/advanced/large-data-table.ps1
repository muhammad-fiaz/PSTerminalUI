<#
.SYNOPSIS
    Demonstrates scrolling and differential rendering performance over a 500-row Table.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/performance
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$rows = 1..500 | ForEach-Object { ,@("item-$("{0:D3}" -f $_)", $(if (($_ % 7) -eq 0) { 'Warn' } else { 'OK' }), "$((($_ * 17) % 97) + 1) ms") }
$tbl = New-PSTUITable -Header @('Record', 'Health', 'Latency') -Rows $rows -Widths @(
    (New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Length 10), (New-PSTUIConstraint -Length 12)
) -Focused -HighlightSymbol '> ' -Block (New-PSTUIBlock -Title ' 500-Row Table (Up/Down/End/Home/q) ')
$tbl.State.Select(0)

$app = New-PSTUIApplication -Title 'Advanced: Large Table' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $tbl.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget($tbl, $f.Area)
}
Start-PSTUIApplication -Application $app
