<#
.SYNOPSIS
    Rich multi-span text formatting, line alignment, and ANSI sequence parsing.
.DESCRIPTION
    Demonstrates building Span, Line, and Text objects with independent styles and alignments,
    as well as converting existing ANSI escape strings into structured PSTerminalUI rich text.
    Expected Result: A double-bordered box showing styled spans, CJK text, and parsed ANSI strings.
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

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Text and Styles' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($state, $event, $application)
    if ($event -is [PsterminalUiKeyEvent] -and ($event.Character -eq 'q' -or $event.Key -eq [PsterminalUiKey]::Escape)) {
        return 'Quit'
    }
} -View {
    param($frame, $state, $application)
    # Compose multiple differently styled spans onto a single centered line.
    $headerLine = New-PSTerminalUILine -Alignment Center -Spans @(
        (New-PSTerminalUISpan -Content 'PSTerminalUI ' -Style (New-PSTerminalUIStyle -Foreground '#38BDF8' -Bold)),
        (New-PSTerminalUISpan -Content 'Rich ' -Style (New-PSTerminalUIStyle -Foreground '#FBBF24' -Italic)),
        (New-PSTerminalUISpan -Content 'Typography' -Style (New-PSTerminalUIStyle -Foreground '#4ADE80' -Underlined))
    )

    $badgeLine = New-PSTerminalUILine -Alignment Left -Spans @(
        (New-PSTerminalUISpan -Content ' NOTICE ' -Style (New-PSTerminalUIStyle -Foreground White -Background Blue -Bold)),
        (New-PSTerminalUISpan -Content '  Each span carries independent foreground, background, and modifiers.')
    )

    # Convert standard SGR ANSI sequences produced by CLI tools into PSTerminalUI Text automatically.
    $esc = [char]27
    $ansiConverted = ConvertFrom-PSTerminalUIAnsi -Text "${esc}[32mANSI Green${esc}[0m + ${esc}[1;35mANSI Bold Magenta${esc}[0m"

    $allLines = [System.Collections.Generic.List[PsterminalUiLine]]::new()
    $allLines.Add($headerLine)
    $allLines.Add((New-PSTerminalUILine -Spans @()))
    $allLines.Add($badgeLine)
    foreach ($line in $ansiConverted.Lines) { $allLines.Add($line) }

    $richText = New-PSTerminalUIText -Content $allLines.ToArray()
    $block = New-PSTerminalUIBlock -Title ' Rich Text & Spans ' -BottomTitle ' Press q to exit ' -BorderType Double -Padding (New-PSTerminalUIPadding -Uniform 1)
    $frame.RenderWidget((New-PSTerminalUIParagraph -Text $richText -Wrap -Block $block), $frame.Area)
}

Start-PSTerminalUIApplication -Application $app
