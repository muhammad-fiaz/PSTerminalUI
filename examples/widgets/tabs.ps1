<#
.SYNOPSIS
    Tabbed header switcher paired with conditional page views.
.DESCRIPTION
    Switch between Overview, Logs, and Settings tabs using Left/Right arrow keys.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$tabs = New-PSTUITabs -Titles @('Overview', 'Logs', 'Settings') -Focused -Block (New-PSTUIBlock -Title ' Navigation Tabs (Left/Right/q) ')
$app = New-PSTUIApplication -Title 'Widget: Tabs' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $tabs.HandleEvent($e, $s)
} -View {
    param($f)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 3), (New-PSTUIConstraint -Fill 1))
    $f.RenderWidget($tabs, $rows[0])
    $bodyText = switch ($tabs.SelectedIndex) {
        0 { 'Overview Panel: All services nominal.' }
        1 { 'Logs Panel: [INFO] Worker heartbeat verified.' }
        default { 'Settings Panel: Refresh interval = 50ms.' }
    }
    $f.RenderWidget((New-PSTUIPanel -Title $tabs.Titles[$tabs.SelectedIndex] -Child (New-PSTUITextWidget -Text $bodyText)), $rows[1])
}
Start-PSTUIApplication -Application $app
