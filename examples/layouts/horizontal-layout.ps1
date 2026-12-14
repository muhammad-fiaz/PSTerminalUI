<#
.SYNOPSIS
    Divides screen space horizontally across weighted columns using Layout and Row constraints.
.DESCRIPTION
    Demonstrates mixing fixed-width Length, Percentage, and remaining Fill constraints along
    the horizontal axis with clean inter-pane spacing.
    Expected Result: Three side-by-side panes (fixed nav, 35% preview, flexible details).
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/layouts
#>
[CmdletBinding()]
param(
    [Parameter()]
    [object]$Backend,

    [Parameter()]
    [int]$MaxFrames = 0
)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module -Name 'PSTerminalUI')) {
    Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop
}

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Horizontal Layout' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $layout = New-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Margin (New-PSTerminalUIMargin -Uniform 1) -Constraints @(
        (New-PSTerminalUIConstraint -Length 18),
        (New-PSTerminalUIConstraint -Percentage 35),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $panes = Split-PSTerminalUILayout -Layout $layout -Area $frame.Area

    $frame.RenderWidget((New-PSTerminalUIPanel -Title 'Fixed (18 col)' -Child (New-PSTerminalUITextWidget -Text "Navigation`nWidth: $($panes[0].Width)")), $panes[0])
    $frame.RenderWidget((New-PSTerminalUIPanel -Title '35% Width' -Child (New-PSTerminalUITextWidget -Text "Middle Pane`nWidth: $($panes[1].Width)")), $panes[1])
    $frame.RenderWidget((New-PSTerminalUIPanel -Title 'Fill Remaining' -Child (New-PSTerminalUITextWidget -Text "Detail Content`nWidth: $($panes[2].Width)`nPress q to exit")), $panes[2])
}

Start-PSTerminalUIApplication -Application $app
