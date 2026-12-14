<#
.SYNOPSIS
    Scrollable Viewport paired with Scrollbar tracking long vertical content.
.NOTES
    Documentation: https://muhammad-fiaz.github.io/PSTUI/widgets/navigation
#>
[CmdletBinding()]
param([object]$Backend, [int]$MaxFrames = 0)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not (Get-Module 'PSTUI')) { Import-Module (Join-Path $repoRoot 'PSTUI.psd1') -ErrorAction Stop }
$linesText = (1..40 | ForEach-Object { "Log Line #{0:D2}: Operation verified" -f $_ }) -join "`n"
$vp = New-PSTUIViewport -Child (New-PSTUITextWidget -Text $linesText) -ContentWidth 40 -ContentHeight 40 -Focused -Block (New-PSTUIBlock -Title ' Scrollable Log Viewport (Up/Down/PgUp/PgDn/q) ')
$app = New-PSTUIApplication -Title 'Widget: Viewport & Scrollbar' -Backend $Backend -MaxFrames $MaxFrames -Update {
    param($s, $e)
    if ($e -is [PstuiKeyEvent] -and ($e.Character -eq 'q' -or $e.Key -eq [PstuiKey]::Escape)) { return 'Quit' }
    $null = $vp.HandleEvent($e, $s)
} -View {
    param($f)
    $f.RenderWidget($vp, $f.Area)
}
Start-PSTUIApplication -Application $app
