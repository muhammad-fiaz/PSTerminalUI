<#
.SYNOPSIS
    Interactive Checkbox widget toggling state via Space, Enter, or mouse click.
.DESCRIPTION
    Renders a focusable checkbox and updates status readout immediately upon toggle.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$cb = New-PSTUICheckbox -Label 'Enable Diagnostic Telemetry' -Focused -Checked
$app = New-PSTUIApplication -Title 'Widget: Checkbox' -Backend $Backend -MaxFrames $MaxFrames -EnableMouse -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $cb.HandleEvent($e, $s)
} -View {
    param($f)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Length 3))
    $f.RenderWidget($cb, $rows[0])
    $f.RenderWidget((New-PSTUIPanel -Title 'State' -Child (New-PSTUITextWidget -Text "Checked=$($cb.Checked) | Space toggles | q exits")), $rows[1])
}
Start-PSTUIApplication -Application $app
