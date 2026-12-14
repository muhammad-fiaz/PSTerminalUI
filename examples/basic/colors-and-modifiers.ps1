<#
.SYNOPSIS
    Color palettes (Named 16, Indexed 256, 24-bit Hex/RGB) and text modifiers.
.DESCRIPTION
    Shows how New-PSTUIColor creates terminal colors across capability tiers and how
    New-PSTUIStyle applies Bold, Dim, Italic, Underlined, Reversed, and CrossedOut modifiers.
    Expected Result: Swatches for named, indexed, hex colors and modifier examples.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/styling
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

$app = New-PSTUIApplication -Title 'PSTUI - Colors & Modifiers' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PstuiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $lines = @(
        (New-PSTUILine -Spans @(
            (New-PSTUISpan -Content 'Named Color (Cyan): ' -Style (New-PSTUIStyle -Bold)),
            (New-PSTUISpan -Content 'Sample' -Style (New-PSTUIStyle -Foreground (New-PSTUIColor -Name Cyan)))
        )),
        (New-PSTUILine -Spans @(
            (New-PSTUISpan -Content 'Indexed 256 (196):  ' -Style (New-PSTUIStyle -Bold)),
            (New-PSTUISpan -Content 'Alert Red' -Style (New-PSTUIStyle -Foreground (New-PSTUIColor -Index 196)))
        )),
        (New-PSTUILine -Spans @(
            (New-PSTUISpan -Content '24-bit Hex (#22D3EE): ' -Style (New-PSTUIStyle -Bold)),
            (New-PSTUISpan -Content 'TrueColor Pill' -Style (New-PSTUIStyle -Foreground '#0F172A' -Background '#22D3EE' -Bold))
        )),
        (New-PSTUILine -Spans @(
            (New-PSTUISpan -Content 'Modifiers: '),
            (New-PSTUISpan -Content 'Bold ' -Style (New-PSTUIStyle -Bold)),
            (New-PSTUISpan -Content 'Dim ' -Style (New-PSTUIStyle -Dim)),
            (New-PSTUISpan -Content 'Italic ' -Style (New-PSTUIStyle -Italic)),
            (New-PSTUISpan -Content 'Underlined ' -Style (New-PSTUIStyle -Underlined)),
            (New-PSTUISpan -Content 'Reversed ' -Style (New-PSTUIStyle -Reversed)),
            (New-PSTUISpan -Content 'CrossedOut' -Style (New-PSTUIStyle -CrossedOut))
        ))
    )

    $block = New-PSTUIBlock -Title ' Colors & Modifiers ' -BottomTitle ' q: Exit ' -BorderType Rounded -Padding (New-PSTUIPadding -Uniform 1)
    $frame.RenderWidget((New-PSTUIParagraph -Text (New-PSTUIText -Content $lines) -Wrap -Block $block), $frame.Area)
}

Start-PSTUIApplication -Application $app
