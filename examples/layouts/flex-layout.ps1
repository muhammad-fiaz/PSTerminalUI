<#
.SYNOPSIS
    Compares Flex justification modes (Start, Center, SpaceBetween, SpaceEvenly).
.DESCRIPTION
    Demonstrates positioning fixed-size segments using PstuiFlex modes across horizontal strips.
    Expected Result: Four rows showing how excess space distributes between child widgets.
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

$app = New-PSTUIApplication -Title 'PSTUI - Flex Modes' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PstuiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $modes = @([PstuiFlex]::Start, [PstuiFlex]::Center, [PstuiFlex]::SpaceBetween, [PstuiFlex]::SpaceEvenly)
    $rowRects = Split-PSTUILayout -Direction Vertical -Spacing 1 -Area $frame.Area -Constraints @(
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Length 3),
        (New-PSTUIConstraint -Length 3)
    )

    for ($i = 0; $i -lt $modes.Length; $i++) {
        $flexWidget = New-PSTUIFlex -Direction Horizontal -Flex $modes[$i] -Children @(
            (New-PSTUIButton -Label 'Alpha'),
            (New-PSTUIButton -Label 'Bravo'),
            (New-PSTUIButton -Label 'Charlie')
        ) -Constraints @(
            (New-PSTUIConstraint -Length 11),
            (New-PSTUIConstraint -Length 11),
            (New-PSTUIConstraint -Length 13)
        )
        $panel = New-PSTUIPanel -Title "Flex: $($modes[$i])" -Child $flexWidget
        $frame.RenderWidget($panel, $rowRects[$i])
    }
}

Start-PSTUIApplication -Application $app
