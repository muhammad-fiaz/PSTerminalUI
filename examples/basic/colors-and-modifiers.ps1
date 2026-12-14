<#
.SYNOPSIS
    Color palettes (Named 16, Indexed 256, 24-bit Hex/RGB) and text modifiers.
.DESCRIPTION
    Shows how New-PSTerminalUIColor creates terminal colors across capability tiers and how
    New-PSTerminalUIStyle applies Bold, Dim, Italic, Underlined, Reversed, and CrossedOut modifiers.
    Expected Result: Swatches for named, indexed, hex colors and modifier examples.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/styling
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

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Colors & Modifiers' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    $lines = @(
        (New-PSTerminalUILine -Spans @(
            (New-PSTerminalUISpan -Content 'Named Color (Cyan): ' -Style (New-PSTerminalUIStyle -Bold)),
            (New-PSTerminalUISpan -Content 'Sample' -Style (New-PSTerminalUIStyle -Foreground (New-PSTerminalUIColor -Name Cyan)))
        )),
        (New-PSTerminalUILine -Spans @(
            (New-PSTerminalUISpan -Content 'Indexed 256 (196):  ' -Style (New-PSTerminalUIStyle -Bold)),
            (New-PSTerminalUISpan -Content 'Alert Red' -Style (New-PSTerminalUIStyle -Foreground (New-PSTerminalUIColor -Index 196)))
        )),
        (New-PSTerminalUILine -Spans @(
            (New-PSTerminalUISpan -Content '24-bit Hex (#22D3EE): ' -Style (New-PSTerminalUIStyle -Bold)),
            (New-PSTerminalUISpan -Content 'TrueColor Pill' -Style (New-PSTerminalUIStyle -Foreground '#0F172A' -Background '#22D3EE' -Bold))
        )),
        (New-PSTerminalUILine -Spans @(
            (New-PSTerminalUISpan -Content 'Modifiers: '),
            (New-PSTerminalUISpan -Content 'Bold ' -Style (New-PSTerminalUIStyle -Bold)),
            (New-PSTerminalUISpan -Content 'Dim ' -Style (New-PSTerminalUIStyle -Dim)),
            (New-PSTerminalUISpan -Content 'Italic ' -Style (New-PSTerminalUIStyle -Italic)),
            (New-PSTerminalUISpan -Content 'Underlined ' -Style (New-PSTerminalUIStyle -Underlined)),
            (New-PSTerminalUISpan -Content 'Reversed ' -Style (New-PSTerminalUIStyle -Reversed)),
            (New-PSTerminalUISpan -Content 'CrossedOut' -Style (New-PSTerminalUIStyle -CrossedOut))
        ))
    )

    $block = New-PSTerminalUIBlock -Title ' Colors & Modifiers ' -BottomTitle ' q: Exit ' -BorderType Rounded -Padding (New-PSTerminalUIPadding -Uniform 1)
    $frame.RenderWidget((New-PSTerminalUIParagraph -Text (New-PSTerminalUIText -Content $lines) -Wrap -Block $block), $frame.Area)
}

Start-PSTerminalUIApplication -Application $app
