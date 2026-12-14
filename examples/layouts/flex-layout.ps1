<#
.SYNOPSIS
    Compares Flex justification modes (Start, Center, SpaceBetween, SpaceEvenly).
.DESCRIPTION
    Demonstrates positioning fixed-size segments using PsterminalUiFlex modes across horizontal strips.
    Expected Result: Four rows showing how excess space distributes between child widgets.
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

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Flex Modes' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $modes = @([PsterminalUiFlex]::Start, [PsterminalUiFlex]::Center, [PsterminalUiFlex]::SpaceBetween, [PsterminalUiFlex]::SpaceEvenly)
    $rowRects = Split-PSTerminalUILayout -Direction Vertical -Spacing 1 -Area $frame.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Length 3),
        (New-PSTerminalUIConstraint -Length 3)
    )

    for ($i = 0; $i -lt $modes.Length; $i++) {
        $flexWidget = New-PSTerminalUIFlex -Direction Horizontal -Flex $modes[$i] -Children @(
            (New-PSTerminalUIButton -Label 'Alpha'),
            (New-PSTerminalUIButton -Label 'Bravo'),
            (New-PSTerminalUIButton -Label 'Charlie')
        ) -Constraints @(
            (New-PSTerminalUIConstraint -Length 11),
            (New-PSTerminalUIConstraint -Length 11),
            (New-PSTerminalUIConstraint -Length 13)
        )
        $panel = New-PSTerminalUIPanel -Title "Flex: $($modes[$i])" -Child $flexWidget
        $frame.RenderWidget($panel, $rowRects[$i])
    }
}

Start-PSTerminalUIApplication -Application $app
