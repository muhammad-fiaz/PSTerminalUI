<#
.SYNOPSIS
    Switches interactively between Default, Dark, Light, HighContrast, and Custom themes.
.DESCRIPTION
    Uses Space or Right arrow to cycle through PSTerminalUI built-in theme presets at runtime without
    recreating widgets or restarting the event loop.
    Expected Result: Immediate color palette update on key press.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/themes
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$state = @{
    Themes = @((Get-PSTerminalUITheme Dark), (Get-PSTerminalUITheme Light), (Get-PSTerminalUITheme HighContrast), (Get-PSTerminalUITheme Default))
    Index  = 0
}
$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Theme Switching' -Backend $Backend -MaxFrames $MaxFrames -Theme $state.Themes[0] -State $state -Update {
    param($st, $ev, $ap)
    if ($ev -is [PsterminalUiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($ev.Key -eq [PsterminalUiKey]::Space -or $ev.Key -eq [PsterminalUiKey]::Right) {
            $st.Index = ($st.Index + 1) % $st.Themes.Length
            $ap.Theme = $st.Themes[$st.Index]
            if ($null -ne $ap.Terminal) { $ap.Terminal.Theme = $ap.Theme }
        }
    }
} -View {
    param($frame)
    $t = $frame.Theme
    $frame.Buffer.SetStyle($frame.Area, $t.Base)
    $panel = New-PSTerminalUIPanel -Title "Active Preset: $($t.Name)" -Child (New-PSTerminalUIParagraph -Text "Press Space / Right Arrow to cycle themes.`nPress q to exit." -Style $t.Base) -BorderStyle $t.BorderFocused -Style $t.Base
    $frame.RenderWidget($panel, $frame.Area)
}
Start-PSTerminalUIApplication -Application $app
