<#
.SYNOPSIS
    Hierarchical Breadcrumb navigation trail with highlighted current segment.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$bc = New-PSTUIBreadcrumb -Segments @('Workspace', 'Cluster', 'Nodes', 'Metrics') -Separator ' > '
$app = New-PSTUIApplication -Title 'Widget: Breadcrumb' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $f.RenderWidget((New-PSTUIPanel -Title 'Navigation Path' -Child $bc), (New-PSTUIRect $f.Area.X $f.Area.Y $f.Area.Width ([Math]::Min(3, $f.Area.Height))))
}
Start-PSTUIApplication -Application $app
