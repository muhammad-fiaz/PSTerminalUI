<#
.SYNOPSIS
    Demonstrates border styles, selective border edges, shadows, and border intersection merging.
.DESCRIPTION
    Combines PstuiBorders flags (Top/Bottom/Left/Right), dashed borders, shadows, and
    MergeStrategy modes for adjacent panels.
    Expected Result: Showcase of specialized border edge combinations.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/styling
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'PSTUI - Custom Borders' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 2 -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Fill 1),
        (New-PSTUIConstraint -Fill 1)
    )
    $b1 = New-PSTUIBlock -Title 'Top+Bottom Only' -Borders Top, Bottom -BorderType Thick
    $b2 = New-PSTUIBlock -Title 'Dashed Border' -BorderType LightDoubleDashed
    $b3 = New-PSTUIBlock -Title 'Rounded + Shadow' -BorderType Rounded -Shadow

    $frame.RenderWidget($b1, $cols[0])
    $frame.RenderWidget($b2, $cols[1])
    $frame.RenderWidget($b3, $cols[2])
}
Start-PSTUIApplication -Application $app
