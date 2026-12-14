<#
.SYNOPSIS
    Interactive Checkbox widget toggling state via Space, Enter, or mouse click.
.DESCRIPTION
    Renders a focusable checkbox and updates status readout immediately upon toggle.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$cb = New-PSTerminalUICheckbox -Label 'Enable Diagnostic Telemetry' -Focused -Checked
$app = New-PSTerminalUIApplication -Title 'Widget: Checkbox' -Backend $Backend -MaxFrames $MaxFrames -EnableMouse -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $cb.HandleEvent($e, $s)
} -View {
    param($f)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Length 3))
    $f.RenderWidget($cb, $rows[0])
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'State' -Child (New-PSTerminalUITextWidget -Text "Checked=$($cb.Checked) | Space toggles | q exits")), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
