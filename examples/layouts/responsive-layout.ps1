<#
.SYNOPSIS
    Responsive layout switching seamlessly across Compact, Medium, and Wide terminal sizes.
.DESCRIPTION
    Inspects $frame.Area.Width dynamically on every frame and switches between single-column,
    two-row, and three-column horizontal layouts cleanly.
    Expected Result: Layout automatically adapts when the terminal is resized.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/responsive-layouts
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Responsive Layout' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $w = $frame.Area.Width
    $mode = if ($w -ge 90) { 'Wide' } elseif ($w -ge 50) { 'Medium' } else { 'Compact' }

    $cardA = New-PSTerminalUIPanel -Title 'Compute' -Child (New-PSTerminalUITextWidget -Text 'OK')
    $cardB = New-PSTerminalUIPanel -Title 'Storage' -Child (New-PSTerminalUITextWidget -Text '64%')
    $cardC = New-PSTerminalUIPanel -Title 'Network' -Child (New-PSTerminalUITextWidget -Text '420 MB/s')

    if ($mode -eq 'Wide') {
        $main = New-PSTerminalUIRow -Children @($cardA, $cardB, $cardC) -Spacing 1 -Constraints @(
            (New-PSTerminalUIConstraint -Numerator 1 -Denominator 3),
            (New-PSTerminalUIConstraint -Numerator 1 -Denominator 3),
            (New-PSTerminalUIConstraint -Fill 1)
        )
    }
    elseif ($mode -eq 'Medium') {
        $top = New-PSTerminalUIRow -Children @($cardA, $cardB) -Spacing 1
        $main = New-PSTerminalUIColumn -Children @($top, $cardC)
    }
    else {
        $main = New-PSTerminalUIColumn -Children @($cardA, $cardB, $cardC)
    }

    $root = New-PSTerminalUIColumn -Children @(
        $main,
        (New-PSTerminalUIStatus -LeftText "Mode: $mode ($($w)x$($frame.Area.Height))" -RightText 'Resize window | q: Exit' -Level Info)
    ) -Constraints @((New-PSTerminalUIConstraint -Fill 1), (New-PSTerminalUIConstraint -Length 1))
    $frame.RenderWidget($root, $frame.Area)
}
Start-PSTerminalUIApplication -Application $app
