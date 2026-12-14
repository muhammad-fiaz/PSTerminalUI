<#
.SYNOPSIS
    Scrollable List widget with custom highlight marker and automatic offset tracking.
.DESCRIPTION
    Demonstrates Up/Down/Home/End/PageUp/PageDown scrolling over long item lists.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$items = 1..20 | ForEach-Object { "Task Entry #$($_)" }
$list = New-PSTerminalUIList -Items $items -Focused -HighlightSymbol '-> ' -Block (New-PSTerminalUIBlock -Title ' Task List (Up/Down/PageUp/PageDown) ')
$list.State.Select(0)
$app = New-PSTerminalUIApplication -Title 'Widget: List' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $list.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget($list, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
