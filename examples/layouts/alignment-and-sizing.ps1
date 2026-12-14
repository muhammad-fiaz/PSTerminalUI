<#
.SYNOPSIS
    Demonstrates Min, Max, Length, Ratio, and Fill constraint interactions alongside text alignment.
.DESCRIPTION
    Illustrates how Min guarantees minimum space before Fill distributes leftovers, and how
    Container aligns bounded children horizontally and vertically.
    Expected Result: Stacked constraint bars showing exact resolved dimensions.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Alignment & Sizing' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Min 16),
        (New-PSTerminalUIConstraint -Max 24),
        (New-PSTerminalUIConstraint -Numerator 1 -Denominator 3)
    )
    $frame.RenderWidget((New-PSTerminalUIPanel -Title "Min(16)=$($cols[0].Width)" -Child (New-PSTerminalUITextWidget -Text 'Left' -Alignment Left)), $cols[0])
    $frame.RenderWidget((New-PSTerminalUIPanel -Title "Max(24)=$($cols[1].Width)" -Child (New-PSTerminalUITextWidget -Text 'Center' -Alignment Center)), $cols[1])
    $frame.RenderWidget((New-PSTerminalUIPanel -Title "Ratio(1/3)=$($cols[2].Width)" -Child (New-PSTerminalUITextWidget -Text 'Right' -Alignment Right)), $cols[2])
}
Start-PSTerminalUIApplication -Application $app
