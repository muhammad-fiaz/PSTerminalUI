<#
.SYNOPSIS
    Hierarchical Breadcrumb navigation trail with highlighted current segment.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/display
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$bc = New-PSTerminalUIBreadcrumb -Segments @('Workspace', 'Cluster', 'Nodes', 'Metrics') -Separator ' > '
$app = New-PSTerminalUIApplication -Title 'Widget: Breadcrumb' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Navigation Path' -Child $bc), (New-PSTerminalUIRect $f.Area.X $f.Area.Y $f.Area.Width ([Math]::Min(3, $f.Area.Height))))
}
Start-PSTerminalUIApplication -Application $app
