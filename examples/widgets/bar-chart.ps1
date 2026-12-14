<#
.SYNOPSIS
    Categorical BarChart widget with labels and custom bar widths.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$bars = @(
    @{ Label = 'Win'; Value = 72 },
    @{ Label = 'Lin'; Value = 94 },
    @{ Label = 'Mac'; Value = 58 },
    @{ Label = 'Web'; Value = 41 }
)
$bc = New-PSTUIBarChart -Bars $bars -BarWidth 5 -BarGap 2 -Block (New-PSTUIBlock -Title ' Platform Benchmarks (Simulated) ') -BarStyle (New-PSTUIStyle -Foreground Cyan)
$app = New-PSTUIApplication -Title 'Widget: BarChart' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $f.RenderWidget($bc, $f.Area)
}
Start-PSTUIApplication -Application $app
