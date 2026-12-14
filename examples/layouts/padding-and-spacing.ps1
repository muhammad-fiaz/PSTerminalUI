<#
.SYNOPSIS
    Compares outer Margin, Block inner Padding, and Layout Spacing gaps.
.DESCRIPTION
    Demonstrates the difference between outer margin around containers, padding inside borders,
    and inter-element spacing in constraint splits.
    Expected Result: Left/Right comparisons showing zero vs padded/spaced segments.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Padding & Spacing' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $left = New-PSTerminalUIBlock -Title 'Tight (Padding 0)' -BorderType Rounded
    $right = New-PSTerminalUIBlock -Title 'Spacious (Padding 2)' -BorderType Rounded -Padding (New-PSTerminalUIPadding -Left 2 -Right 2 -Top 1 -Bottom 1)

    $areas = Split-PSTerminalUILayout -Direction Horizontal -Spacing 3 -Margin (New-PSTerminalUIMargin -Horizontal 2 -Vertical 1) -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $frame.RenderWidget($left, $areas[0])
    $frame.RenderWidget((New-PSTerminalUITextWidget -Text 'No inner margin'), $left.Inner($areas[0]))
    $frame.RenderWidget($right, $areas[1])
    $frame.RenderWidget((New-PSTerminalUITextWidget -Text 'Indented via PsterminalUiPadding'), $right.Inner($areas[1]))
}
Start-PSTerminalUIApplication -Application $app
