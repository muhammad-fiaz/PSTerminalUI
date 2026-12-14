<#
.SYNOPSIS
    Using Panel and Container widgets to frame, pad, and center child widgets.
.DESCRIPTION
    Demonstrates New-PSTUIPanel (a titled bordered container) inside New-PSTUIContainer configured
    with explicit MaxWidth/MaxHeight constraints and horizontal/vertical centering.
    Expected Result: A centered 42x7 rounded card placed smoothly inside the full viewport.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/layout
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

$app = New-PSTUIApplication -Title 'PSTUI - Panels & Containers' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PstuiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $content = New-PSTUIParagraph -Text "Centered Card Widget`nProtected by padding inside Panel.`nPress q or Esc to exit." -Alignment Center -Wrap
    $card = New-PSTUIPanel -Title ' Status Card ' -Child $content -BorderType Rounded -Padding (New-PSTUIPadding -Uniform 1) -BorderStyle (New-PSTUIStyle -Foreground LightCyan)

    # Container constrains the child size and aligns it in the center of the terminal screen.
    $centeredContainer = New-PSTUIContainer `
        -Child $card `
        -MaxWidth 44 `
        -MaxHeight 7 `
        -HorizontalAlignment Center `
        -VerticalAlignment Middle

    $frame.RenderWidget($centeredContainer, $frame.Area)
}

Start-PSTUIApplication -Application $app
