<#
.SYNOPSIS
    Composes nested Row and Column layouts recursively inside panels.
.DESCRIPTION
    Shows how Row containers hold Column containers (and vice-versa) cleanly without
    calculating coordinates manually.
    Expected Result: Left navigation pane alongside top/bottom right stacked workspace panes.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'PSTUI - Nested Layouts' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $leftCol = New-PSTUIPanel -Title 'Sidebar' -Child (New-PSTUITextWidget -Text "Explorer`nSearch`nMetrics")
    $rightTop = New-PSTUIPanel -Title 'Editor' -Child (New-PSTUIParagraph -Text 'Top workspace panel inside right Column.' -Wrap)
    $rightBottom = New-PSTUIPanel -Title 'Terminal Output' -Child (New-PSTUIParagraph -Text 'Bottom panel inside right Column.' -Wrap)

    $rightCol = New-PSTUIColumn -Children @($rightTop, $rightBottom) -Constraints @(
        (New-PSTUIConstraint -Percentage 65),
        (New-PSTUIConstraint -Fill 1)
    )
    $rootRow = New-PSTUIRow -Children @($leftCol, $rightCol) -Constraints @(
        (New-PSTUIConstraint -Length 22),
        (New-PSTUIConstraint -Fill 1)
    ) -Spacing 1
    $frame.RenderWidget($rootRow, $frame.Area)
}
Start-PSTUIApplication -Application $app
