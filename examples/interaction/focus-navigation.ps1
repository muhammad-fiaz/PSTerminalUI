<#
.SYNOPSIS
    Demonstrates Tab/Shift+Tab focus cycling across multiple interactive controls.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/guide/focus
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$controls = @(
    (New-PSTUICheckbox -Id 'opt1' -Label 'Enable Caching'),
    (New-PSTUICheckbox -Id 'opt2' -Label 'Enable Compression'),
    (New-PSTUIButton -Id 'apply' -Label 'Apply Configuration')
)
$state = @{ Controls = $controls; Message = 'Use Tab / Shift+Tab to cycle controls' }
$controls[2].OnClick = { $state.Message = "Applied: Cache=$($controls[0].Checked), Gzip=$($controls[1].Checked)" }

$app = New-PSTUIApplication -Title 'Interaction: Focus Navigation' -Backend $Backend -MaxFrames $MaxFrames -State $state -OnStart {
    param($s, $a)
    $a.Focus.SetFocusOrder(@('opt1', 'opt2', 'apply'))
} -Update {
    param($s, $e, $a)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    foreach ($c in $s.Controls) {
        $c.Focused = $a.Focus.IsFocused($c.Id)
        if ($c.Focused -and $c.HandleEvent($e, $s)) { $e.Handled = $true; break }
    }
} -View {
    param($f, $s, $a)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @(
        (New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Length 3), (New-PSTUIConstraint -Length 1)
    )
    for ($i = 0; $i -lt $s.Controls.Length; $i++) {
        $s.Controls[$i].Focused = $a.Focus.IsFocused($s.Controls[$i].Id)
        $f.RenderWidget($s.Controls[$i], $rows[$i])
    }
    $f.RenderWidget((New-PSTUIStatus -LeftText "Focused: $($a.Focus.FocusedId)" -RightText $s.Message), $rows[3])
}
Start-PSTUIApplication -Application $app
