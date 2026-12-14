<#
.SYNOPSIS
    Application Notification toast stack and anchor Tooltip rendering.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/overlay
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$app = New-PSTUIApplication -Title 'Widget: Notifications & Tooltip' -Backend $Backend -MaxFrames $MaxFrames -OnStart {
    param($s, $a)
    $a.Notify('Saved', 'Settings written cleanly', [PstuiStatusLevel]::Success, 5.0)
} -Update {
    param($s, $e, $a)
    if ($e -is [PstuiKeyEvent]) {
        if ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape) { return 'Quit' }
        if ($e.Character -eq 'n') { $a.Notify('Ping', 'New notification triggered', [PstuiStatusLevel]::Info, 4.0) }
    }
} -View {
    param($f)
    $anchor = New-PSTUIRect 4 4 14 1
    $btn = New-PSTUIButton -Label 'Hover Target' -Focused
    $tip = New-PSTUITooltip -Text 'Press n for toast, q to exit' -Anchor $anchor -Placement Bottom
    $f.RenderWidget($btn, $anchor)
    $f.RenderWidget($tip, $f.Area)
}
Start-PSTUIApplication -Application $app
