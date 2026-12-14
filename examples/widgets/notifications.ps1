<#
.SYNOPSIS
    Application Notification toast stack and anchor Tooltip rendering.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/overlay
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$app = New-PSTerminalUIApplication -Title 'Widget: Notifications & Tooltip' -Backend $Backend -MaxFrames $MaxFrames -OnStart {
    param($s, $a)
    $a.Notify('Saved', 'Settings written cleanly', [PsterminalUiStatusLevel]::Success, 5.0)
} -Update {
    param($s, $e, $a)
    if ($e -is [PsterminalUiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
        if ($e.Character -eq 'n') { $a.Notify('Ping', 'New notification triggered', [PsterminalUiStatusLevel]::Info, 4.0) }
    }
} -View {
    param($f)
    $anchor = New-PSTerminalUIRect 4 4 14 1
    $btn = New-PSTerminalUIButton -Label 'Hover Target' -Focused
    $tip = New-PSTerminalUITooltip -Text 'Press n for toast, q to exit' -Anchor $anchor -Placement Bottom
    $f.RenderWidget($btn, $anchor)
    $f.RenderWidget($tip, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
