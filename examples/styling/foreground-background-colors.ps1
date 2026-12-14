<#
.SYNOPSIS
    Foreground and background color pairing demonstration with capability detection awareness.
.DESCRIPTION
    Displays high-contrast foreground/background color combinations using named, hex, and indexed colors.
    Expected Result: Color-coded banner rows showing fg/bg pairing alongside detected depth.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/styling
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$app = New-PSTUIApplication -Title 'PSTUI - Foreground & Background' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $rows = @(
        (New-PSTUILine -Spans @((New-PSTUISpan -Content "Detected Color Depth: $($frame.Capabilities.ColorDepth)" -Style (New-PSTUIStyle -Bold)))),
        (New-PSTUILine -Spans @((New-PSTUISpan -Content ' INFO ' -Style (New-PSTUIStyle -Foreground White -Background Blue -Bold)), (New-PSTUISpan -Content ' Blue background pill'))),
        (New-PSTUILine -Spans @((New-PSTUISpan -Content ' WARN ' -Style (New-PSTUIStyle -Foreground Black -Background '#FBBF24' -Bold)), (New-PSTUISpan -Content ' RGB hex amber pill'))),
        (New-PSTUILine -Spans @((New-PSTUISpan -Content ' PASS ' -Style (New-PSTUIStyle -Foreground Black -Background (New-PSTUIColor -Index 46) -Bold)), (New-PSTUISpan -Content ' Indexed 256 green pill')))
    )
    $frame.RenderWidget((New-PSTUIParagraph -Text (New-PSTUIText -Content $rows) -Block (New-PSTUIBlock -Title 'Fg / Bg Combinations' -Padding (New-PSTUIPadding -Uniform 1))), $frame.Area)
}
Start-PSTUIApplication -Application $app
