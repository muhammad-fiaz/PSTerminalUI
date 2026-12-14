<#
.SYNOPSIS
    Multi-line TextArea editor with line numbers and scrolling cursor support.
.DESCRIPTION
    Demonstrates multi-line text editing, Enter newline splitting, and Ctrl+S status readout.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$ta = New-PSTerminalUITextArea -Text "Welcome to PSTerminalUI TextArea`nEdit across lines cleanly." -ShowLineNumbers -Focused -Block (New-PSTerminalUIBlock -Title ' Editor (Esc to Exit) ' -BorderType Rounded)
$app = New-PSTerminalUIApplication -Title 'Widget: TextArea' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and $e.Key -eq [PsterminalUiKey]::Escape) { return 'Quit' }
    $null = $ta.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget($ta, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
