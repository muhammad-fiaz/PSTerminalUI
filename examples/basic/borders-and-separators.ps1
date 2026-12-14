<#
.SYNOPSIS
    Compares PSTerminalUI Block border types alongside Horizontal and Vertical Separators.
.DESCRIPTION
    Renders Rounded, Double, Thick, Plain, and ASCII borders side-by-side in a structured column
    separated by labeled horizontal dividers.
    Expected Result: Showcase of border glyph sets and separator lines.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/basic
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

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Borders & Separators' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $topRow = New-PSTerminalUIRow -Spacing 1 -Children @(
        (New-PSTerminalUIBlock -Title 'Rounded' -BorderType Rounded),
        (New-PSTerminalUIBlock -Title 'Double' -BorderType Double),
        (New-PSTerminalUIBlock -Title 'Thick' -BorderType Thick),
        (New-PSTerminalUIBlock -Title 'Ascii' -BorderType Ascii)
    )

    $divider = New-PSTerminalUISeparator -Orientation Horizontal -Label 'Section Divider' -LabelAlignment Center -Style (New-PSTerminalUIStyle -Foreground Cyan)
    $bottomRow = New-PSTerminalUIBlock -Title 'Top Left' -BottomTitle 'Bottom Right' -BorderType Plain -TitleAlignment Left

    $root = New-PSTerminalUIColumn -Children @($topRow, $divider, $bottomRow) -Constraints @(
        (New-PSTerminalUIConstraint -Length 5),
        (New-PSTerminalUIConstraint -Length 1),
        (New-PSTerminalUIConstraint -Fill 1)
    )
    $frame.RenderWidget($root, $frame.Area)
}

Start-PSTerminalUIApplication -Application $app
