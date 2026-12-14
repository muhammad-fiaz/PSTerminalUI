<#
.SYNOPSIS
    Interactive Form Builder & Project Scaffolder generating live configuration JSON preview.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }

$pkgName = New-PSTUIInput -Id 'pkg' -Text 'MyTerminalApp' -Block (New-PSTUIBlock -Title 'App Name')
$minPs = New-PSTUISelect -Id 'ps' -Options @('7.4', '7.5', '7.7')
$altScr = New-PSTUICheckbox -Id 'alt' -Label 'Use Alternate Screen' -Checked
$mouseOpt = New-PSTUICheckbox -Id 'mouse' -Label 'Enable SGR Mouse' -Checked
$state = @{ Controls = @($pkgName, $minPs, $altScr, $mouseOpt) }

$app = New-PSTUIApplication -Title 'PSTUI - Form Builder' -Backend $Backend -MaxFrames $MaxFrames -State $state -OnStart {
    param($s, $a)
    $a.Focus.SetFocusOrder(@('pkg', 'ps', 'alt', 'mouse'))
} -Update {
    param($s, $e, $a)
    if ($e -is [PstuiKeyEvent] -and $e.Key -eq [PstuiKey]::Escape) { return 'Quit' }
    foreach ($c in $s.Controls) {
        $c.Focused = $a.Focus.IsFocused($c.Id)
        if ($c.Focused -and $c.HandleEvent($e, $s)) { $e.Handled = $true; break }
    }
} -View {
    param($f, $s, $a)
    $cols = Split-PSTUILayout -Direction Horizontal -Spacing 1 -Area $f.Area -Constraints @((New-PSTUIConstraint -Percentage 52), (New-PSTUIConstraint -Fill 1))
    $formRows = Split-PSTUILayout -Direction Vertical -Area $cols[0] -Constraints @(
        (New-PSTUIConstraint -Length 3), (New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Fill 1)
    )
    for ($i = 0; $i -lt $s.Controls.Length; $i++) {
        $s.Controls[$i].Focused = $a.Focus.IsFocused($s.Controls[$i].Id)
        $f.RenderWidget($s.Controls[$i], $formRows[$i])
    }
    $f.RenderWidget((New-PSTUIStatus -LeftText "Focus: $($a.Focus.FocusedId)" -RightText 'Tab: Next | Esc: Exit'), $formRows[4])

    $json = [ordered]@{
        name            = $pkgName.State.Text
        powerShellMin   = $minPs.SelectedValue()
        alternateScreen = $altScr.Checked
        enableMouse     = $mouseOpt.Checked
    } | ConvertTo-Json
    $f.RenderWidget((New-PSTUIPanel -Title 'Generated App Config' -Child (New-PSTUIParagraph -Text $json -Wrap)), $cols[1])
}
Start-PSTUIApplication -Application $app
