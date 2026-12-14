<#
.SYNOPSIS
    Defines and applies a custom reusable semantic Theme across widgets.
.DESCRIPTION
    Creates an 'Ocean' theme extending the Dark preset and applies semantic theme tokens
    (Base, Border, Title, Primary, Accent) to widgets via $frame.Theme.
    Expected Result: Dark navy ocean-themed dashboard panel and accented labels.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/themes
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$theme = New-PSTUITheme -Name 'Ocean' -BasePreset Dark -Tokens @{
    Base          = (New-PSTUIStyle -Foreground '#E0F2FE' -Background '#082F49')
    BorderFocused = (New-PSTUIStyle -Foreground '#22D3EE' -Bold)
    Title         = (New-PSTUIStyle -Foreground '#7DD3FC' -Bold)
    Primary       = (New-PSTUIStyle -Foreground '#38BDF8' -Bold)
    Accent        = (New-PSTUIStyle -Foreground '#FDE047' -Bold)
} -Register

$app = New-PSTUIApplication -Title 'PSTUI - Custom Themes' -Backend $Backend -MaxFrames $MaxFrames -Theme $theme -Update {
    param($st, $ev)
    if ($ev -is [PstuiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $t = $frame.Theme
    $frame.Buffer.SetStyle($frame.Area, $t.Base)
    $block = New-PSTUIBlock -Title " Theme: $($t.Name) " -BorderType Rounded -BorderStyle $t.BorderFocused -TitleStyle $t.Title -Style $t.Base
    $lines = @(
        (New-PSTUILine -Spans @((New-PSTUISpan -Content 'Primary Semantic Token' -Style $t.Primary))),
        (New-PSTUILine -Spans @((New-PSTUISpan -Content 'Accent Highlight Token' -Style $t.Accent)))
    )
    $frame.RenderWidget((New-PSTUIParagraph -Text (New-PSTUIText -Content $lines) -Block $block -Style $t.Base), $frame.Area)
}
Start-PSTUIApplication -Application $app
