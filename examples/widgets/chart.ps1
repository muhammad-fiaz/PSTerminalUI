<#
.SYNOPSIS
    2D Cartesian Chart widget using Braille 2x4 subpixel plotting, labeled axes, and legends.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$chart = New-PSTerminalUIChart -Datasets @(
    @{ Name = 'CPU'; Points = @(@(0, 18), @(25, 42), @(50, 35), @(75, 79), @(100, 58)); GraphType = 'Line'; Marker = 'Braille'; Style = (New-PSTerminalUIStyle -Foreground Cyan) },
    @{ Name = 'Mem'; Points = @(@(0, 30), @(50, 36), @(100, 44)); GraphType = 'Line'; Marker = 'Braille'; Style = (New-PSTerminalUIStyle -Foreground Yellow) }
) -XBounds @(0, 100) -YBounds @(0, 100) -XLabels @('0s', '50s', '100s') -YLabels @('0%', '50%', '100%') -Block (New-PSTerminalUIBlock -Title ' Braille Series Chart ')
$app = New-PSTerminalUIApplication -Title 'Widget: Chart' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $f.RenderWidget($chart, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
