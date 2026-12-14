<#
.SYNOPSIS
    Single-choice RadioGroup widget supporting Vertical and Horizontal orientations.
.DESCRIPTION
    Navigate radio choices with arrow keys or spacebar and read .SelectedOption().
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$rg = New-PSTUIRadio -Options @('Development', 'Staging', 'Production') -Focused -Block (New-PSTUIBlock -Title ' Target Environment ')
$app = New-PSTUIApplication -Title 'Widget: RadioGroup' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $rg.HandleEvent($e, $s)
} -View {
    param($f)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 6), (New-PSTUIConstraint -Length 3))
    $f.RenderWidget($rg, $rows[0])
    $f.RenderWidget((New-PSTUIPanel -Title 'Selection' -Child (New-PSTUITextWidget -Text "Environment: $($rg.SelectedOption()) | q to quit")), $rows[1])
}
Start-PSTUIApplication -Application $app
