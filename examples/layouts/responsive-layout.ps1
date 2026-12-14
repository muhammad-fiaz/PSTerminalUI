<#
.SYNOPSIS
    Responsive layout switching seamlessly across Compact, Medium, and Wide terminal sizes.
.DESCRIPTION
    Inspects $frame.Area.Width dynamically on every frame and switches between single-column,
    two-row, and three-column horizontal layouts cleanly.
    Expected Result: Layout automatically adapts when the terminal is resized.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/responsive-layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'PSTUI - Responsive Layout' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $w = $frame.Area.Width
    $mode = if ($w -ge 90) { 'Wide' } elseif ($w -ge 50) { 'Medium' } else { 'Compact' }

    $cardA = New-PSTUIPanel -Title 'Compute' -Child (New-PSTUITextWidget -Text 'OK')
    $cardB = New-PSTUIPanel -Title 'Storage' -Child (New-PSTUITextWidget -Text '64%')
    $cardC = New-PSTUIPanel -Title 'Network' -Child (New-PSTUITextWidget -Text '420 MB/s')

    if ($mode -eq 'Wide') {
        $main = New-PSTUIRow -Children @($cardA, $cardB, $cardC) -Spacing 1 -Constraints @(
            (New-PSTUIConstraint -Numerator 1 -Denominator 3),
            (New-PSTUIConstraint -Numerator 1 -Denominator 3),
            (New-PSTUIConstraint -Fill 1)
        )
    }
    elseif ($mode -eq 'Medium') {
        $top = New-PSTUIRow -Children @($cardA, $cardB) -Spacing 1
        $main = New-PSTUIColumn -Children @($top, $cardC)
    }
    else {
        $main = New-PSTUIColumn -Children @($cardA, $cardB, $cardC)
    }

    $root = New-PSTUIColumn -Children @(
        $main,
        (New-PSTUIStatus -LeftText "Mode: $mode ($($w)x$($frame.Area.Height))" -RightText 'Resize window | q: Exit' -Level Info)
    ) -Constraints @((New-PSTUIConstraint -Fill 1), (New-PSTUIConstraint -Length 1))
    $frame.RenderWidget($root, $frame.Area)
}
Start-PSTUIApplication -Application $app
