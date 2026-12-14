<#
.SYNOPSIS
    Inline Select cycler widget using Left/Right/Space/Enter.
.DESCRIPTION
    Displays compact `< Choice >` selection cycling cleanly within single-row UIs.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$sel = New-PSTerminalUISelect -Options @('Region: US-East', 'Region: EU-Central', 'Region: AP-South') -Focused
$app = New-PSTerminalUIApplication -Title 'Widget: Select' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $sel.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Select Option (Left/Right/q)' -Child $sel), $f.Area)
}
Start-PSTerminalUIApplication -Application $app
