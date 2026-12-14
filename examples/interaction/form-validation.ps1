<#
.SYNOPSIS
    Multi-field form with real-time validators, masked secret input, and error reporting.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }

$userInput = New-PSTerminalUIInput -Id 'user' -Placeholder 'alphanumeric user' -Block (New-PSTerminalUIBlock -Title 'Username') -Validator {
    param($v)
    if ($v -notmatch '^[a-zA-Z0-9_]{3,}$') { 'Min 3 alphanumeric chars' } else { $null }
}
$tokenInput = New-PSTerminalUIInput -Id 'token' -MaskChar '*' -Placeholder 'secret token' -Block (New-PSTerminalUIBlock -Title 'API Token') -Validator {
    param($v)
    if ($v.Length -lt 6) { 'Min 6 chars' } else { $null }
}
$btn = New-PSTerminalUIButton -Id 'save' -Label 'Validate & Save'
$state = @{ Controls = @($userInput, $tokenInput, $btn); Notice = 'Tab switches fields, Enter submits, Esc quits' }
$btn.OnClick = {
    if ([string]::IsNullOrEmpty($userInput.State.ValidationError) -and [string]::IsNullOrEmpty($tokenInput.State.ValidationError) -and $userInput.State.Text.Length -ge 3) {
        $state.Notice = "Saved profile for '$($userInput.State.Text)'"
    }
    else {
        $state.Notice = 'Fix validation errors before submitting.'
    }
}

$app = New-PSTerminalUIApplication -Title 'Interaction: Form Validation' -Backend $Backend -MaxFrames $MaxFrames -State $state -OnStart {
    param($s, $a)
    $a.Focus.SetFocusOrder(@('user', 'token', 'save'))
} -Update {
    param($s, $e, $a)
    if ($e -is [PsterminalUiKeyEvent] -and $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
    foreach ($c in $s.Controls) {
        $c.Focused = $a.Focus.IsFocused($c.Id)
        if ($c.Focused -and $c.HandleEvent($e, $s)) { $e.Handled = $true; break }
    }
} -View {
    param($f, $s, $a)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @(
        (New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Length 1)
    )
    for ($i = 0; $i -lt $s.Controls.Length; $i++) {
        $s.Controls[$i].Focused = $a.Focus.IsFocused($s.Controls[$i].Id)
        $f.RenderWidget($s.Controls[$i], $rows[$i])
    }
    $f.RenderWidget((New-PSTerminalUIStatus -LeftText $s.Notice -RightText 'Esc: Exit'), $rows[3])
}
Start-PSTerminalUIApplication -Application $app
