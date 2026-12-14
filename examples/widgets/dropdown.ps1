<#
.SYNOPSIS
    Expandable Dropdown selector displaying an interactive overlay option list.
.DESCRIPTION
    Press Enter or Space to open the dropdown list, Up/Down to navigate, and Enter to confirm.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$dd = New-PSTUIDropdown -Options @('Windows', 'Linux', 'macOS', 'FreeBSD') -Focused -Placeholder 'Choose OS...'
$app = New-PSTUIApplication -Title 'Widget: Dropdown' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and $e.Character -eq 'q') { return 'Quit' }
    $null = $dd.HandleEvent($e, $s)
} -View {
    param($f)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 10), (New-PSTUIConstraint -Length 1))
    $f.RenderWidget($dd, $rows[0])
    $f.RenderWidget((New-PSTUIStatus -LeftText "Current: $($dd.SelectedValue())" -RightText 'Enter: Toggle Menu | q: Exit'), $rows[1])
}
Start-PSTUIApplication -Application $app
