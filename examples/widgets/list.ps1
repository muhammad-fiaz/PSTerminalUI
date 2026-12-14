<#
.SYNOPSIS
    Scrollable List widget with custom highlight marker and automatic offset tracking.
.DESCRIPTION
    Demonstrates Up/Down/Home/End/PageUp/PageDown scrolling over long item lists.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$items = 1..20 | ForEach-Object { "Task Entry #$($_)" }
$list = New-PSTUIList -Items $items -Focused -HighlightSymbol '-> ' -Block (New-PSTUIBlock -Title ' Task List (Up/Down/PageUp/PageDown) ')
$list.State.Select(0)
$app = New-PSTUIApplication -Title 'Widget: List' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $list.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget($list, $f.Area)
}
Start-PSTUIApplication -Application $app
