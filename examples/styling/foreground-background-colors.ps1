<#
.SYNOPSIS
    Foreground and background color pairing demonstration with capability detection awareness.
.DESCRIPTION
    Displays high-contrast foreground/background color combinations using named, hex, and indexed colors.
    Expected Result: Color-coded banner rows showing fg/bg pairing alongside detected depth.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/styling
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Foreground & Background' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $rows = @(
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content "Detected Color Depth: $($frame.Capabilities.ColorDepth)" -Style (New-PSTerminalUIStyle -Bold)))),
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content ' INFO ' -Style (New-PSTerminalUIStyle -Foreground White -Background Blue -Bold)), (New-PSTerminalUISpan -Content ' Blue background pill'))),
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content ' WARN ' -Style (New-PSTerminalUIStyle -Foreground Black -Background '#FBBF24' -Bold)), (New-PSTerminalUISpan -Content ' RGB hex amber pill'))),
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content ' PASS ' -Style (New-PSTerminalUIStyle -Foreground Black -Background (New-PSTerminalUIColor -Index 46) -Bold)), (New-PSTerminalUISpan -Content ' Indexed 256 green pill')))
    )
    $frame.RenderWidget((New-PSTerminalUIParagraph -Text (New-PSTerminalUIText -Content $rows) -Block (New-PSTerminalUIBlock -Title 'Fg / Bg Combinations' -Padding (New-PSTerminalUIPadding -Uniform 1))), $frame.Area)
}
Start-PSTerminalUIApplication -Application $app
