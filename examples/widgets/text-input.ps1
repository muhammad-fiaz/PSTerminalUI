<#
.SYNOPSIS
    Single-line TextInput widget with placeholder, validation, and cursor positioning.
.DESCRIPTION
    Supports typing, Home/End, Left/Right navigation, Backspace/Delete, Ctrl+U clear, and live validation.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$state = @{ Submitted = '(press Enter to submit)' }
$inputBox = New-PSTUIInput -Id 'query' -Focused -Placeholder 'Type at least 3 chars...' -Block (New-PSTUIBlock -Title ' Search Query ') -Validator {
    param($val)
    if ($val.Length -lt 3) { 'Must be at least 3 characters' } else { $null }
} -OnSubmit {
    param($val, $w, $ctx)
    $ctx.Submitted = "Submitted: '$val'"
}
$app = New-PSTUIApplication -Title 'Widget: TextInput' -Backend $Backend -MaxFrames $MaxFrames -State $state -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and $e.Key -eq [PstuiKey]::Escape) { return 'Quit' }
    $null = $inputBox.HandleEvent($e, $s)
} -View {
    param($f, $s)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 3), (New-PSTUIConstraint -Length 3))
    $f.RenderWidget($inputBox, $rows[0])
    $err = if ([string]::IsNullOrEmpty($inputBox.State.ValidationError)) { 'Valid' } else { $inputBox.State.ValidationError }
    $f.RenderWidget((New-PSTUIPanel -Title 'Status' -Child (New-PSTUITextWidget -Text "$($s.Submitted) | Validation: $err | Esc: Exit")), $rows[1])
}
Start-PSTUIApplication -Application $app
