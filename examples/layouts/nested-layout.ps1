<#
.SYNOPSIS
    Composes nested Row and Column layouts recursively inside panels.
.DESCRIPTION
    Shows how Row containers hold Column containers (and vice-versa) cleanly without
    calculating coordinates manually.
    Expected Result: Left navigation pane alongside top/bottom right stacked workspace panes.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Nested Layouts' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $leftCol = New-PSTerminalUIPanel -Title 'Sidebar' -Child (New-PSTerminalUITextWidget -Text "Explorer`nSearch`nMetrics")
    $rightTop = New-PSTerminalUIPanel -Title 'Editor' -Child (New-PSTerminalUIParagraph -Text 'Top workspace panel inside right Column.' -Wrap)
    $rightBottom = New-PSTerminalUIPanel -Title 'Terminal Output' -Child (New-PSTerminalUIParagraph -Text 'Bottom panel inside right Column.' -Wrap)

    $rightCol = New-PSTerminalUIColumn -Children @($rightTop, $rightBottom) -Constraints @(
        (New-PSTerminalUIConstraint -Percentage 65),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $rootRow = New-PSTerminalUIRow -Children @($leftCol, $rightCol) -Constraints @(
        (New-PSTerminalUIConstraint -Length 22),
        (New-PSTerminalUIConstraint -Fill 1)
    ) -Spacing 1
    $frame.RenderWidget($rootRow, $frame.Area)
}
Start-PSTerminalUIApplication -Application $app
