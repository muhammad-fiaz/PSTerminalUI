<#
.SYNOPSIS
    Single-choice RadioGroup widget supporting Vertical and Horizontal orientations.
.DESCRIPTION
    Navigate radio choices with arrow keys or spacebar and read .SelectedOption().
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$rg = New-PSTerminalUIRadio -Options @('Development', 'Staging', 'Production') -Focused -Block (New-PSTerminalUIBlock -Title ' Target Environment ')
$app = New-PSTerminalUIApplication -Title 'Widget: RadioGroup' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $rg.HandleEvent($e, $s)
} -View {
    param($f)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 6), (New-PSTerminalUIConstraint -Length 3))
    $f.RenderWidget($rg, $rows[0])
    $f.RenderWidget((New-PSTerminalUIPanel -Title 'Selection' -Child (New-PSTerminalUITextWidget -Text "Environment: $($rg.SelectedOption()) | q to quit")), $rows[1])
}
Start-PSTerminalUIApplication -Application $app
