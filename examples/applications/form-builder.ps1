<#
.SYNOPSIS
    Interactive Form Builder & Project Scaffolder generating live configuration JSON preview.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/examples/
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$pkgName = New-PSTerminalUIInput -Id 'pkg' -Text 'MyTerminalApp' -Block (New-PSTerminalUIBlock -Title 'App Name')
$minPs = New-PSTerminalUISelect -Id 'ps' -Options @('7.4', '7.5', '7.7')
$altScr = New-PSTerminalUICheckbox -Id 'alt' -Label 'Use Alternate Screen' -Checked
$mouseOpt = New-PSTerminalUICheckbox -Id 'mouse' -Label 'Enable SGR Mouse' -Checked
$state = @{ Controls = @($pkgName, $minPs, $altScr, $mouseOpt) }

$app = New-PSTerminalUIApplication -Title 'PSTerminalUI - Form Builder' -Backend $Backend -MaxFrames $MaxFrames -State $state -OnStart {
    param($s, $a)
    $a.Focus.SetFocusOrder(@('pkg', 'ps', 'alt', 'mouse'))
} -Update {
    param($s, $e, $a)
    if ($e -is [PsterminalUiKeyEvent] -and $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
    foreach ($c in $s.Controls) {
        $c.Focused = $a.Focus.IsFocused($c.Id)
        if ($c.Focused -and $c.HandleEvent($e, $s)) { $e.Handled = $true; break }
    }
} -View {
    param($f, $s, $a)
    $cols = Split-PSTerminalUILayout -Direction Horizontal -Spacing 1 -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Percentage 52), (New-PSTerminalUIConstraint -Fill 1))
    $formRows = Split-PSTerminalUILayout -Direction Vertical -Area $cols[0] -Constraints @(
        (New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Fill 1)
    )
    for ($i = 0; $i -lt $s.Controls.Length; $i++) {
        $s.Controls[$i].Focused = $a.Focus.IsFocused($s.Controls[$i].Id)
        $f.RenderWidget($s.Controls[$i], $formRows[$i])
    }
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText "Focus: $($a.Focus.FocusedId)" -RightText 'Tab: Next | Esc: Exit'), $formRows[4])

    $json = [ordered]@{
        name            = $pkgName.State.Text
        powerShellMin   = $minPs.SelectedValue()
        alternateScreen = $altScr.Checked
        enableMouse     = $mouseOpt.Checked
    } | ConvertTo-Json
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Generated App Config' -Child (New-PSTerminalUIParagraph -Text $json -Wrap)), $cols[1])
}
Start-PSTerminalUIApplication -Application $app
