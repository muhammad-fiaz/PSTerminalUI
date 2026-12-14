<#
.SYNOPSIS
    Smooth 8-step Unicode fractional Gauge widget with contrasting centered label.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$state = @{ Ratio = 0.68 }
$app = New-PSTUIApplication -Title 'Widget: Gauge' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f, $s)
    $pct = [Math]::Round($s.Ratio * 100)
    $g = New-PSTUIGauge -Ratio $s.Ratio -UseUnicode -Label "$pct% Disk Capacity" -Block (New-PSTUIBlock -Title ' Unicode Gauge ') -GaugeStyle (New-PSTUIStyle -Foreground Cyan)
    $f.RenderWidget($g, (New-PSTUIRect $f.Area.X $f.Area.Y $f.Area.Width ([Math]::Min(3, $f.Area.Height))))
}
Start-PSTUIApplication -Application $app
