<#
.SYNOPSIS
    Scrollable Table widget with header, footer, proportional column widths, and row selection.
.DESCRIPTION
    Renders structured multi-column tabular data responding cleanly to Up/Down navigation.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$tbl = New-PSTerminalUITable -Header @('Service', 'State', 'Uptime') -Footer @('Total: 3', 'Healthy', 'Press q') -Rows @(
    @('api-gateway', 'Running', '14d 2h'),
    @('auth-worker', 'Running', '14d 2h'),
    @('log-shipper', 'Idle', '3d 9h')
) -Widths @(
    (New-PSTerminalUIConstraint -Fill 2),
    (New-PSTerminalUIConstraint -Length 12),
    (New-PSTerminalUIConstraint -Length 12)
) -Focused -HighlightSymbol '▶ ' -Block (New-PSTerminalUIBlock -Title ' Services Table ')
$tbl.State.Select(0)
$app = New-PSTerminalUIApplication -Title 'Widget: Table' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $tbl.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget($tbl, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
