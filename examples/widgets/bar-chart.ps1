<#
.SYNOPSIS
    Categorical BarChart widget with labels and custom bar widths.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$bars = @(
    @{ Label = 'Win'; Value = 72 },
    @{ Label = 'Lin'; Value = 94 },
    @{ Label = 'Mac'; Value = 58 },
    @{ Label = 'Web'; Value = 41 }
)
$bc = New-PSTerminalUIBarChart -Bars $bars -BarWidth 5 -BarGap 2 -Block (New-PSTerminalUIBlock -Title ' Platform Benchmarks (Simulated) ') -BarStyle (New-PSTerminalUIStyle -Foreground Cyan)
$app = New-PSTerminalUIApplication -Title 'Widget: BarChart' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $f.RenderWidget($bc, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
