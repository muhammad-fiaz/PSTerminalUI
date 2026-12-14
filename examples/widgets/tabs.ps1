<#
.SYNOPSIS
    Tabbed header switcher paired with conditional page views.
.DESCRIPTION
    Switch between Overview, Logs, and Settings tabs using Left/Right arrow keys.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$tabs = New-PSTerminalUITabs -Titles @('Overview', 'Logs', 'Settings') -Focused -Block (New-PSTerminalUIBlock -Title ' Navigation Tabs (Left/Right/q) ')
$app = New-PSTerminalUIApplication -Title 'Widget: Tabs' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $tabs.HandleEvent($e, $s)
} -View {
    param($f)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Fill 1))
    $f.RenderWidget($tabs, $rows[0])
    $bodyText = switch ($tabs.SelectedIndex) {
        0 { 'Overview Panel: All services nominal.' }
        1 { 'Logs Panel: [INFO] Worker heartbeat verified.' }
        default { 'Settings Panel: Refresh interval = 50ms.' }
    }
    $f.RenderWidget((New-PSTerminalUIPanel -Title $tabs.Titles[$tabs.SelectedIndex] -Child (New-PSTerminalUITextWidget -Text $bodyText)), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
