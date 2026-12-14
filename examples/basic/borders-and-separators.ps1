<#
.SYNOPSIS
    Compares PSTUI Block border types alongside Horizontal and Vertical Separators.
.DESCRIPTION
    Renders Rounded, Double, Thick, Plain, and ASCII borders side-by-side in a structured column
    separated by labeled horizontal dividers.
    Expected Result: Showcase of border glyph sets and separator lines.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/basic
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

$app = New-PSTUIApplication -Title 'PSTUI - Borders & Separators' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PstuiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $topRow = New-PSTUIRow -Spacing 1 -Children @(
        (New-PSTUIBlock -Title 'Rounded' -BorderType Rounded),
        (New-PSTUIBlock -Title 'Double' -BorderType Double),
        (New-PSTUIBlock -Title 'Thick' -BorderType Thick),
        (New-PSTUIBlock -Title 'Ascii' -BorderType Ascii)
    )

    $divider = New-PSTUISeparator -Orientation Horizontal -Label 'Section Divider' -LabelAlignment Center -Style (New-PSTUIStyle -Foreground Cyan)
    $bottomRow = New-PSTUIBlock -Title 'Top Left' -BottomTitle 'Bottom Right' -BorderType Plain -TitleAlignment Left

    $root = New-PSTUIColumn -Children @($topRow, $divider, $bottomRow) -Constraints @(
        (New-PSTUIConstraint -Length 5),
        (New-PSTUIConstraint -Length 1),
        (New-PSTUIConstraint -Fill 1)
    )
    $frame.RenderWidget($root, $frame.Area)
}

Start-PSTUIApplication -Application $app
