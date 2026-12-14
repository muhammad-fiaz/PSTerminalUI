<#
.SYNOPSIS
    Scrollable Viewport paired with Scrollbar tracking long vertical content.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTerminalUI/widgets/navigation
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTerminalUI')) { Import-Module (Join-Path $repoRoot 'PSTerminalUI.psd1') -ErrorAction Stop }
$linesText = (1..40 | ForEach-Object { "Log Line #{0:D2}: Operation verified" -f $_ }) -join "`n"
$vp = New-PSTerminalUIViewport -Child (New-PSTerminalUITextWidget -Text $linesText) -ContentWidth 40 -ContentHeight 40 -Focused -Block (New-PSTerminalUIBlock -Title ' Scrollable Log Viewport (Up/Down/PgUp/PgDn/q) ')
$app = New-PSTerminalUIApplication -Title 'Widget: Viewport & Scrollbar' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PsterminalUiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PsterminalUiKey]::Escape)) { return 'Quit' }
    $null = $vp.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget($vp, $f.Area)
}
Start-PSTerminalUIApplication -Application $app
