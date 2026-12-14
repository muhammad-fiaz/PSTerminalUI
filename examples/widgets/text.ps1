<#
.SYNOPSIS
    Demonstrates TextWidget alignment options inside fixed rows.
.DESCRIPTION
    Renders Left, Center, and Right aligned TextWidgets using New-PSTerminalUITextWidget.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/basic
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$app = New-PSTerminalUIApplication -Title 'Widget: TextWidget' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
} -View {
    param($f)
    $rows = Split-PSTerminalUILayout -Direction Vertical -Area $f.Area -Constraints @((New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Length 1), (New-PSTerminalUIConstraint -Length 1))
    $f.RenderWidget((New-PSTerminalUITextWidget -Text 'Left-Aligned Text' -Alignment Left), $rows[0])
    $f.RenderWidget((New-PSTerminalUITextWidget -Text 'Center-Aligned Text' -Alignment Center -Style (New-PSTerminalUIStyle -Foreground Cyan -Bold)), $rows[1])
    $f.RenderWidget((New-PSTerminalUITextWidget -Text 'Right-Aligned Text (q to exit)' -Alignment Right), $rows[2])
}
Start-PSTerminalUIApplication -Application $app
