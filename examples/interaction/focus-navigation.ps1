<#
.SYNOPSIS
    Demonstrates Tab/Shift+Tab focus cycling across multiple interactive controls.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/guide/focus
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$controls = @(
    (New-PSTerminalUICheckbox -Id 'opt1' -Label 'Enable Caching'),
    (New-PSTerminalUICheckbox -Id 'opt2' -Label 'Enable Compression'),
    (New-PSTerminalUIButton -Id 'apply' -Label 'Apply Configuration')
)
$state = @{ Controls = $controls; Message = 'Use Tab / Shift+Tab to cycle controls' }
$controls[2].OnClick = { $state.Message = "Applied: Cache=$($controls[0].Checked), Gzip=$($controls[1].Checked)" }

$app = New-PSTerminalUIApplication -Title 'Interaction: Focus Navigation' -Backend $Backend -MaxFrames $MaxFrames -State $state -OnStart {
    param($s, $a)
    $a.Focus.SetFocusOrder(@('opt1', 'opt2', 'apply'))
} -Update {
    param($s, $e, $a)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    foreach ($c in $s.Controls) {
        $c.Focused = $a.Focus.IsFocused($c.Id)
        if ($c.Focused -and $c.HandleEvent($e, $s)) { $e.Handled = $true; break }
    }
} -View {
    param($f, $s, $a)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Length 1)
    )
    for ($i = 0; $i -lt $s.Controls.Length; $i++) {
        $s.Controls[$i].Focused = $a.Focus.IsFocused($s.Controls[$i].Id)
        $f.RenderWidget($s.Controls[$i], $rows[$i])
    }
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText "Focused: $($a.Focus.FocusedId)" -RightText $s.Message), $rows[3])
}
Start-PSTerminalUIApplication -Application $app
