<#
.SYNOPSIS
    Status bar and Badge pill widgets conveying severity levels clearly.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$app = New-PSTUIApplication -Title 'Widget: Status & Badge' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $rows = Split-PSTUILayout -Direction Vertical -Spacing 1 -Area $f.Area -Constraints @(
        (New-PSTUIConstraint -Length 1),
        (New-PSTUIConstraint -Length 1),
        (New-PSTUIConstraint -Length 1)
    )
    $f.RenderWidget((New-PSTUIBadge -Text 'v0.1.0 RELEASE'), $rows[0])
    $f.RenderWidget((New-PSTUIStatus -LeftText 'Cluster Healthy' -CenterText 'Region: us-east' -RightText 'Latency: 12ms' -Level Success), $rows[1])
    $f.RenderWidget((New-PSTUIStatus -LeftText 'Warning Threshold Near' -RightText 'q: Exit' -Level Warning), $rows[2])
}
Start-PSTUIApplication -Application $app
