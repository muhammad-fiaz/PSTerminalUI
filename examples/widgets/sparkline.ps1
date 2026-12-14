<#
.SYNOPSIS
    Vertical 9-level Sparkline time-series visualizer.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$data = @(4, 9, 12, 7, 15, 22, 18, 29, 34, 27, 41, 38, 49, 44, 52)
$app = New-PSTerminalUIApplication -Title 'Widget: Sparkline' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $sp = New-PSTerminalUISparkline -Data $data -Block (New-PSTerminalUIBlock -Title ' Request Rate Sparkline (q to quit) ') -Style (New-PSTerminalUIStyle -Foreground LightGreen)
    $f.RenderWidget($sp, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
