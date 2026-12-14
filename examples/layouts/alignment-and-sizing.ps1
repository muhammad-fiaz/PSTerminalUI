<#
.SYNOPSIS
    Demonstrates Min, Max, Length, Ratio, and Fill constraint interactions alongside text alignment.
.DESCRIPTION
    Illustrates how Min guarantees minimum space before Fill distributes leftovers, and how
    Container aligns bounded children horizontally and vertically.
    Expected Result: Stacked constraint bars showing exact resolved dimensions.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'PSTUI - Alignment & Sizing' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Min 16),
        (New-PSTUIConstraint -Max 24),
        (New-PSTUIConstraint -Numerator 1 -Denominator 3)
    )
    $frame.RenderWidget((New-PSTUIPanel -Title "Min(16)=$($cols[0].Width)" -Child (New-PSTUITextWidget -Text 'Left' -Alignment Left)), $cols[0])
    $frame.RenderWidget((New-PSTUIPanel -Title "Max(24)=$($cols[1].Width)" -Child (New-PSTUITextWidget -Text 'Center' -Alignment Center)), $cols[1])
    $frame.RenderWidget((New-PSTUIPanel -Title "Ratio(1/3)=$($cols[2].Width)" -Child (New-PSTUITextWidget -Text 'Right' -Alignment Right)), $cols[2])
}
Start-PSTUIApplication -Application $app
