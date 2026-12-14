<#
.SYNOPSIS
    Switches interactively between Default, Dark, Light, HighContrast, and Custom themes.
.DESCRIPTION
    Uses Space or Right arrow to cycle through PSTUI built-in theme presets at runtime without
    recreating widgets or restarting the event loop.
    Expected Result: Immediate color palette update on key press.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/themes
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$state = @{
    Themes = @((Get-PSTUITheme Dark), (Get-PSTUITheme Light), (Get-PSTUITheme HighContrast), (Get-PSTUITheme Default))
    Index  = 0
}
$app = New-PSTUIApplication -Title 'PSTUI - Theme Switching' -Backend $Backend -MaxFrames $MaxFrames -Theme $state.Themes[0] -State $state -Update {
    param($st, $ev, $ap)
    if ($ev -is [PstuiKeyEvent]) {
        if ($ev.Character -eq 'q' -or $ev.Key -eq [PstuiKey]::Escape) { return 'Quit' }
        if ($ev.Key -eq [PstuiKey]::Space -or $ev.Key -eq [PstuiKey]::Right) {
            $st.Index = ($st.Index + 1) % $st.Themes.Length
            $ap.Theme = $st.Themes[$st.Index]
            if ($null -ne $ap.Terminal) { $ap.Terminal.Theme = $ap.Theme }
        }
    }
} -View {
    param($frame)
    $t = $frame.Theme
    $frame.Buffer.SetStyle($frame.Area, $t.Base)
    $panel = New-PSTUIPanel -Title "Active Preset: $($t.Name)" -Child (New-PSTUIParagraph -Text "Press Space / Right Arrow to cycle themes.`nPress q to exit." -Style $t.Base) -BorderStyle $t.BorderFocused -Style $t.Base
    $frame.RenderWidget($panel, $frame.Area)
}
Start-PSTUIApplication -Application $app
