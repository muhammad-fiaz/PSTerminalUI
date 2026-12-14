<#
.SYNOPSIS
    Animated Spinner activity indicator advancing across Dots, Arc, and Line sequences.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$spDots = New-PSTUISpinner -Label 'Syncing modules (Dots)' -SpinnerStyle Dots
$spArc = New-PSTUISpinner -Label 'Compiling index (Arc)' -SpinnerStyle Arc
$app = New-PSTUIApplication -Title 'Widget: Spinner' -Backend $Backend -MaxFrames $MaxFrames -TickRateMs 100 -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    if ($e -is [PstuiTickEvent]) { $spDots.Advance(); $spArc.Advance() }
} -View {
    param($f)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Length 1))
    $f.RenderWidget($spDots, $rows[0])
    $f.RenderWidget($spArc, $rows[1])
}
Start-PSTUIApplication -Application $app
