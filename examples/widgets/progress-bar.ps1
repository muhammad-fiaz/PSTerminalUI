<#
.SYNOPSIS
    Horizontal ProgressBar widget advancing across tick frames.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$state = @{ Progress = 45.0 }
$app = New-PSTUIApplication -Title 'Widget: ProgressBar' -Backend $Backend -MaxFrames $MaxFrames -State $state -TickRateMs 80 -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    if ($e -is [PstuiTickEvent]) { $s.Progress = ($s.Progress + 5.0) % 105.0 }
} -View {
    param($f, $s)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Length 1))
    $f.RenderWidget((New-PSTUIProgressBar -Percent $s.Progress -Label 'Downloading' -BarStyle (New-PSTUIStyle -Foreground Green)), $rows[0])
    $f.RenderWidget((New-PSTUIStatus -LeftText 'Animated Tick Progress' -RightText 'q: Exit'), $rows[1])
}
Start-PSTUIApplication -Application $app
