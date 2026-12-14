<#
.SYNOPSIS
    Status bar and Badge pill widgets conveying severity levels clearly.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$app = New-PSTerminalUIApplication -Title 'Widget: Status & Badge' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Spacing 1 -Area $f.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 1),
        (New-PSTerminalUIConstraint -Length 1),
        (New-PSTerminalUIConstraint -Length 1)
    )
    $f.RenderWidget((New-PSTerminalUIBadge -Text 'v0.1.0 RELEASE'), $rows[0])
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText 'Cluster Healthy' -CenterText 'Region: us-east' -RightText 'Latency: 12ms' -Level Success), $rows[1])
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText 'Warning Threshold Near' -RightText 'q: Exit' -Level Warning), $rows[2])
}
Start-PSTerminalUIApplication -Application $app
