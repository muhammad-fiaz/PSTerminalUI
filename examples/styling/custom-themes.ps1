<#
.SYNOPSIS
    Defines and applies a custom reusable semantic Theme across widgets.
.DESCRIPTION
    Creates an 'Ocean' theme extending the Dark preset and applies semantic theme tokens
    (Base, Border, Title, Primary, Accent) to widgets via $frame.Theme.
    Expected Result: Dark navy ocean-themed dashboard panel and accented labels.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/themes
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$theme = New-PSTerminalUITheme -Name 'Ocean' -BasePreset Dark -Tokens @{
    Base          = (New-PSTerminalUIStyle -Foreground '#E0F2FE' -Background '#082F49')
    BorderFocused = (New-PSTerminalUIStyle -Foreground '#22D3EE' -Bold)
    Title         = (New-PSTerminalUIStyle -Foreground '#7DD3FC' -Bold)
    Primary       = (New-PSTerminalUIStyle -Foreground '#38BDF8' -Bold)
    Accent        = (New-PSTerminalUIStyle -Foreground '#FDE047' -Bold)
} -Register

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Custom Themes' -Backend $Backend -MaxFrames $MaxFrames -Theme $theme -Update {
    param($st, $ev)
    if ($ev -is [PsterminalUiKeyEvent] -and ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($frame)
    $t = $frame.Theme
    $frame.Buffer.SetStyle($frame.Area, $t.Base)
    $block = New-PSTerminalUIBlock -Title " Theme: $($t.Name) " -BorderType Rounded -BorderStyle $t.BorderFocused -TitleStyle $t.Title -Style $t.Base
    $lines = @(
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content 'Primary Semantic Token' -Style $t.Primary))),
        (New-PSTerminalUILine -Spans @((New-PSTerminalUISpan -Content 'Accent Highlight Token' -Style $t.Accent)))
    )
    $frame.RenderWidget((New-PSTerminalUIParagraph -Text (New-PSTerminalUIText -Content $lines) -Block $block -Style $t.Base), $frame.Area)
}
Start-PSTerminalUIApplication -Application $app
