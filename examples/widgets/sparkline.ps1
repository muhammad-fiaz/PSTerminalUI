<#
.SYNOPSIS
    Vertical 9-level Sparkline time-series visualizer.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$data = @(4, 9, 12, 7, 15, 22, 18, 29, 34, 27, 41, 38, 49, 44, 52)
$app = New-PSTUIApplication -Title 'Widget: Sparkline' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $sp = New-PSTUISparkline -Data $data -Block (New-PSTUIBlock -Title ' Request Rate Sparkline (q to quit) ') -Style (New-PSTUIStyle -Foreground LightGreen)
    $f.RenderWidget($sp, $f.Area)
}
Start-PSTUIApplication -Application $app
