<#
.SYNOPSIS
    Inline Select cycler widget using Left/Right/Space/Enter.
.DESCRIPTION
    Displays compact `< Choice >` selection cycling cleanly within single-row UIs.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$sel = New-PSTUISelect -Options @('Region: US-East', 'Region: EU-Central', 'Region: AP-South') -Focused
$app = New-PSTUIApplication -Title 'Widget: Select' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $sel.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget((New-PSTUIPanel -Title 'Select Option (Left/Right/q)' -Child $sel), $f.Area)
}
Start-PSTUIApplication -Application $app
