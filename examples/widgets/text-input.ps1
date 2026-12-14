<#
.SYNOPSIS
    Single-line TextInput widget with placeholder, validation, and cursor positioning.
.DESCRIPTION
    Supports typing, Home/End, Left/Right navigation, Backspace/Delete, Ctrl+U clear, and live validation.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$state = @{ Submitted = '(press Enter to submit)' }
$inputBox = New-PSTerminalUIInput -Id 'query' -Focused -Placeholder 'Type at least 3 chars...' -Block (New-PSTerminalUIBlock -Title ' Search Query ') -Validator {
    param($val)
    if ($val.Length -lt 3) { 'Must be at least 3 characters' } else { $null }
} -OnSubmit {
    param($val, $w, $ctx)
    $ctx.Submitted = "Submitted: '$val'"
}
$app = New-PSTerminalUIApplication -Title 'Widget: TextInput' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
    $null = $inputBox.HandleEvent($e, $s)
} -View {
    param($f, $s)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 3), (New-PSTerminalUIConstraint -Length 3))
    $f.RenderWidget($inputBox, $rows[0])
    $err = if ([string]::IsNullOrEmpty($inputBox.State.ValidationError)) { 'Valid' } else { $inputBox.State.ValidationError }
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Status' -Child (New-PSTerminalUITextWidget -Text "$($s.Submitted) | Validation: $err | Esc: Exit")), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
