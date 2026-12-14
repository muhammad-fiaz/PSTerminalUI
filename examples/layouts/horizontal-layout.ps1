<#
.SYNOPSIS
    Divides screen space horizontally across weighted columns using Layout and Row constraints.
.DESCRIPTION
    Demonstrates mixing fixed-width Length, Percentage, and remaining Fill constraints along
    the horizontal axis with clean inter-pane spacing.
    Expected Result: Three side-by-side panes (fixed nav, 35% preview, flexible details).
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/layouts
#>
[CmdletBinding()]
param(
    [Parameter()]
    [object]$Backend,

    [Parameter()]
    [int]$MaxFrames = 0
)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module -Name 'PSTUI')) {
    Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop
}

$app = New-PSTUIApplication -Title 'PSTUI - Horizontal Layout' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PstuiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $layout = New-PSTUILayout -Direction Horizontal -Spacing 1 -Margin (New-PSTUIMargin -Uniform 1) -Constraints @(
        (New-PSTUIConstraint -Length 18),
        (New-PSTUIConstraint -Percentage 35),
        (New-PSTUIConstraint -Fill 1)
    )
    $panes = Split-PSTUILayout -Layout $layout -Area $frame.Area

    $frame.RenderWidget((New-PSTUIPanel -Title 'Fixed (18 col)' -Child (New-PSTUITextWidget -Text "Navigation`nWidth: $($panes[0].Width)")), $panes[0])
    $frame.RenderWidget((New-PSTUIPanel -Title '35% Width' -Child (New-PSTUITextWidget -Text "Middle Pane`nWidth: $($panes[1].Width)")), $panes[1])
    $frame.RenderWidget((New-PSTUIPanel -Title 'Fill Remaining' -Child (New-PSTUITextWidget -Text "Detail Content`nWidth: $($panes[2].Width)`nPress q to exit")), $panes[2])
}

Start-PSTUIApplication -Application $app
