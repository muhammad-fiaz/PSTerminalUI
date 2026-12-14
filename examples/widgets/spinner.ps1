<#
.SYNOPSIS
    Animated Spinner activity indicator advancing across Dots, Arc, and Line sequences.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$spDots = New-PSTerminalUISpinner -Label 'Syncing modules (Dots)' -SpinnerStyle Dots
$spArc = New-PSTerminalUISpinner -Label 'Compiling index (Arc)' -SpinnerStyle Arc
$app = New-PSTerminalUIApplication -Title 'Widget: Spinner' -Backend $Backend -MaxFrames $MaxFrames -TickRateMs 100 -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    if ($e -is [PsterminalUiTickEvent]) { $spDots.Advance(); $spArc.Advance() }
} -View {
    param($f)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Length 1))
    $f.RenderWidget($spDots, $rows[0])
    $f.RenderWidget($spArc, $rows[1])
}
Start-PSTerminalUIApplication -Application $app
