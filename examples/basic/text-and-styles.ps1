<#
.SYNOPSIS
    Rich multi-span text formatting, line alignment, and ANSI sequence parsing.
.DESCRIPTION
    Demonstrates building Span, Line, and Text objects with independent styles and alignments,
    as well as converting existing ANSI escape strings into structured PSTUI rich text.
    Expected Result: A double-bordered box showing styled spans, CJK text, and parsed ANSI strings.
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

$app = New-PSTUIApplication -Title 'PSTUI - Text and Styles' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PstuiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PstuiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    # Compose multiple differently styled spans onto a single centered line.
    $headerLine = New-PSTUILine -Alignment Center -Spans @(
        (New-PSTUISpan -Content 'PSTUI ' -Style (New-PSTUIStyle -Foreground '#38BDF8' -Bold)),
        (New-PSTUISpan -Content 'Rich ' -Style (New-PSTUIStyle -Foreground '#FBBF24' -Italic)),
        (New-PSTUISpan -Content 'Typography' -Style (New-PSTUIStyle -Foreground '#4ADE80' -Underlined))
    )

    $badgeLine = New-PSTUILine -Alignment Left -Spans @(
        (New-PSTUISpan -Content ' NOTICE ' -Style (New-PSTUIStyle -Foreground White -Background Blue -Bold)),
        (New-PSTUISpan -Content '  Each span carries independent foreground, background, and modifiers.')
    )

    # Convert standard SGR ANSI sequences produced by CLI tools into PSTUI Text automatically.
    $esc = [char]27
    $ansiConverted = ConvertFrom-PSTUIAnsi -Text "${esc}[32mANSI Green${esc}[0m + ${esc}[1;35mANSI Bold Magenta${esc}[0m"

    $allLines = [System.Collections.Generic.List[PstuiLine]]::new()
    $allLines.Add($headerLine)
    $allLines.Add((New-PSTUILine -Spans @()))
    $allLines.Add($badgeLine)
    foreach ($line in $ansiConverted.Lines) { $allLines.Add($line) }

    $richText = New-PSTUIText -Content $allLines.ToArray()
    $block = New-PSTUIBlock -Title ' Rich Text & Spans ' -BottomTitle ' Press q to exit ' -BorderType Double -Padding (New-PSTUIPadding -Uniform 1)
    $frame.RenderWidget((New-PSTUIParagraph -Text $richText -Wrap -Block $block), $frame.Area)
}

Start-PSTUIApplication -Application $app
