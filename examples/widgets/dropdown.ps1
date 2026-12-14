<#
.SYNOPSIS
    Expandable Dropdown selector displaying an interactive overlay option list.
.DESCRIPTION
    Press Enter or Space to open the dropdown list, Up/Down to navigate, and Enter to confirm.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$dd = New-PSTerminalUIDropdown -Options @('Windows', 'Linux', 'macOS', 'FreeBSD') -Focused -Placeholder 'Choose OS...'
$app = New-PSTerminalUIApplication -Title 'Widget: Dropdown' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and $e.Character -eq 'q') { return 'Quit' }
    $null = $dd.HandleEvent($e, $s)
} -View {
    param($f)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 10), (New-PSTerminalUIConstraint -Length 1))
    $f.RenderWidget($dd, $rows[0])
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText "Current: $($dd.SelectedValue())" -RightText 'Enter: Toggle Menu | q: Exit'), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
