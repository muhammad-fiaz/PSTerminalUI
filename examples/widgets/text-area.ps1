<#
.SYNOPSIS
    Multi-line TextArea editor with line numbers and scrolling cursor support.
.DESCRIPTION
    Demonstrates multi-line text editing, Enter newline splitting, and Ctrl+S status readout.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/interactive
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$ta = New-PSTUITextArea -Text "Welcome to PSTUI TextArea`nEdit across lines cleanly." -ShowLineNumbers -Focused -Block (New-PSTUIBlock -Title ' Editor (Esc to Exit) ' -BorderType Rounded)
$app = New-PSTUIApplication -Title 'Widget: TextArea' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and $e.Key -eq [PstuiKey]::Escape) { return 'Quit' }
    $null = $ta.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget($ta, $f.Area)
}
Start-PSTUIApplication -Application $app
