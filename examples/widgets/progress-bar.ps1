<#
.SYNOPSIS
    Horizontal ProgressBar widget advancing across tick frames.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$state = @{ Progress = 45.0 }
$app = New-PSTerminalUIApplication -Title 'Widget: ProgressBar' -Backend $Backend -MaxFrames $MaxFrames -State $state -TickRateMs 80 -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    if ($e -is [PsterminalUiTickEvent]) { $s.Progress = ($s.Progress + 5.0) % 105.0 }
} -View {
    param($f, $s)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Length 1))
    $f.RenderWidget((New-PSTerminalUIProgressBar -Percent $s.Progress -Label 'Downloading' -BarStyle (New-PSTerminalUIStyle -Foreground Green)), $rows[0])
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText 'Animated Tick Progress' -RightText 'q: Exit'), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
