<#
.SYNOPSIS
    Smooth 8-step Unicode fractional Gauge widget with contrasting centered label.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$state = @{ Ratio = 0.68 }
$app = New-PSTerminalUIApplication -Title 'Widget: Gauge' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f, $s)
    $pct = [Math]::Round($s.Ratio * 100)
    $g = New-PSTerminalUIGauge -Ratio $s.Ratio -UseUnicode -Label "$pct% Disk Capacity" -Block (New-PSTerminalUIBlock -Title ' Unicode Gauge ') -GaugeStyle (New-PSTerminalUIStyle -Foreground Cyan)
    $f.RenderWidget($g, (New-PSTerminalUIRect $f.Area.X $f.Area.Y $f.Area.Width ([Math]::Min(3, $f.Area.Height))))
}
Start-PSTerminalUIApplication -Application $app
