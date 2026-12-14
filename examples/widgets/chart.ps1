<#
.SYNOPSIS
    2D Cartesian Chart widget using Braille 2x4 subpixel plotting, labeled axes, and legends.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$chart = New-PSTUIChart -Datasets @(
    @{ Name = 'CPU'; Points = @(@(0, 18), @(25, 42), @(50, 35), @(75, 79), @(100, 58)); GraphType = 'Line'; Marker = 'Braille'; Style = (New-PSTUIStyle -Foreground Cyan) },
    @{ Name = 'Mem'; Points = @(@(0, 30), @(50, 36), @(100, 44)); GraphType = 'Line'; Marker = 'Braille'; Style = (New-PSTUIStyle -Foreground Yellow) }
) -XBounds @(0, 100) -YBounds @(0, 100) -XLabels @('0s', '50s', '100s') -YLabels @('0%', '50%', '100%') -Block (New-PSTUIBlock -Title ' Braille Series Chart ')
$app = New-PSTUIApplication -Title 'Widget: Chart' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $f.RenderWidget($chart, $f.Area)
}
Start-PSTUIApplication -Application $app
