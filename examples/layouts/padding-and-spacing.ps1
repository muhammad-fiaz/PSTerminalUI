<#
.SYNOPSIS
    Compares outer Margin, Block inner Padding, and Layout Spacing gaps.
.DESCRIPTION
    Demonstrates the difference between outer margin around containers, padding inside borders,
    and inter-element spacing in constraint splits.
    Expected Result: Left/Right comparisons showing zero vs padded/spaced segments.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'PSTUI - Padding & Spacing' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $left = New-PSTUIBlock -Title 'Tight (Padding 0)' -BorderType Rounded
    $right = New-PSTUIBlock -Title 'Spacious (Padding 2)' -BorderType Rounded -Padding (New-PSTUIPadding -Left 2 -Right 2 -Top 1 -Bottom 1)

    $areas = Split-PSTUILayout -Direction Horizontal -Spacing 3 -Margin (New-PSTUIMargin -Horizontal 2 -Vertical 1) -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Fill 1)
    )
    $frame.RenderWidget($left, $areas[0])
    $frame.RenderWidget((New-PSTUITextWidget -Text 'No inner margin'), $left.Inner($areas[0]))
    $frame.RenderWidget($right, $areas[1])
    $frame.RenderWidget((New-PSTUITextWidget -Text 'Indented via PstuiPadding'), $right.Inner($areas[1]))
}
Start-PSTUIApplication -Application $app
