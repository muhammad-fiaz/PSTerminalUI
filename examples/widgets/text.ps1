<#
.SYNOPSIS
    Demonstrates TextWidget alignment options inside fixed rows.
.DESCRIPTION
    Renders Left, Center, and Right aligned TextWidgets using New-PSTUITextWidget.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/basic
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$app = New-PSTUIApplication -Title 'Widget: TextWidget' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $rows = Split-PSTUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Length 1), (New-PSTUIConstraint -Length 1))
    $f.RenderWidget((New-PSTUITextWidget -Text 'Left-Aligned Text' -Alignment Left), $rows[0])
    $f.RenderWidget((New-PSTUITextWidget -Text 'Center-Aligned Text' -Alignment Center -Style (New-PSTUIStyle -Foreground Cyan -Bold)), $rows[1])
    $f.RenderWidget((New-PSTUITextWidget -Text 'Right-Aligned Text (q to exit)' -Alignment Right), $rows[2])
}
Start-PSTUIApplication -Application $app
