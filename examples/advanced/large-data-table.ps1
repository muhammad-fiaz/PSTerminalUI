<#
.SYNOPSIS
    Demonstrates scrolling and differential rendering performance over a 500-row Table.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/performance
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$rows = 1..500 | ForEach-Object { ,@("item-$("{0:D3}" -f $_)", $(if (($_ % 7) -eq 0) { 'Warn' } else { 'OK' }), "$((($_ * 17) % 97) + 1) ms") }
$tbl = New-PSTerminalUITable -Header @('Record', 'Health', 'Latency') -Rows $rows -Widths @(
    (New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Length 10), (New-PSTerminalUIConstraint -Length 12)
) -Focused -HighlightSymbol '> ' -Block (New-PSTerminalUIBlock -Title ' 500-Row Table (Up/Down/End/Home/q) ')
$tbl.State.Select(0)

$app = New-PSTerminalUIApplication -Title 'Advanced: Large Table' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $tbl.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget($tbl, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
