<#
.SYNOPSIS
    Demonstrates border styles, selective border edges, shadows, and border intersection merging.
.DESCRIPTION
    Combines PsterminalUiBorders flags (Top/Bottom/Left/Right), dashed borders, shadows, and
    MergeStrategy modes for adjacent panels.
    Expected Result: Showcase of specialized border edge combinations.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/styling
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Custom Borders' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 2 -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Fill 1),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $b1 = New-PSTerminalUIBlock -Title 'Top+Bottom Only' -Borders Top, Bottom -BorderType Thick
    $b2 = New-PSTerminalUIBlock -Title 'Dashed Border' -BorderType LightDoubleDashed
    $b3 = New-PSTerminalUIBlock -Title 'Rounded + Shadow' -BorderType Rounded -Shadow

    $frame.RenderWidget($b1, $cols[0])
    $frame.RenderWidget($b2, $cols[1])
    $frame.RenderWidget($b3, $cols[2])
}
Start-PSTerminalUIApplication -Application $app
